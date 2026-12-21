// Copyright (c) 2026 randymu
// Licensed under the UnplugCue Free Use and Non-Sale License 1.0.
import Foundation

struct DiskVolume: Identifiable, Equatable, Codable, Sendable {
    let device: String
    let uuid: String?
    let name: String
    let mountPoint: String?
    var id: String { device }
}

struct PhysicalMediaIdentity: Equatable, Codable, Sendable {
    let device: String
    let parent: String?
    let registryID: UInt64?
    let size: Int64
    let model: String?
    let uuids: [String]
}

struct ExternalDisk: Identifiable, Equatable, Codable, Sendable {
    let id: String
    let wholeDisk: String
    let model: String
    let size: Int64
    let solidState: Bool?
    let connection: String
    let identityTokens: [String]
    let volumes: [DiskVolume]
    let safetyIssue: String?
    var mediaRegistryID: UInt64? = nil
    var physicalFingerprint: [PhysicalMediaIdentity]? = nil

    var name: String {
        let names = volumes.map(\.name).filter { !$0.isEmpty }
        return names.isEmpty ? model : names.joined(separator: " · ")
    }
    var mountPoints: [String] { Array(Set(volumes.compactMap(\.mountPoint))).sorted() }
    var isMounted: Bool { !mountPoints.isEmpty }
    var mediaType: String {
        switch solidState {
        case true?: "SSD"
        case false?: L10n.text("HDD")
        case nil: L10n.text("Unknown type")
        }
    }

    func matches(_ other: ExternalDisk) -> Bool {
        id == other.id && size == other.size && model == other.model
            && identityTokens == other.identityTokens && mediaRegistryID == other.mediaRegistryID
    }
}

// Parse diskutil topology separately so identity and internal-disk protection can be tested without disks.
enum DiskInventory {
    static func physicalFingerprint(entry: [String: Any], infos: [String: [String: Any]]) -> [PhysicalMediaIdentity]? {
        var result: [PhysicalMediaIdentity] = []
        for id in identifiers(in: entry).sorted() {
            guard let info = infos[id] else { return nil }
            let uuids = ["DiskUUID", "MediaUUID", "VolumeUUID", "APFSVolumeUUID", "APFSContainerUUID"]
                .compactMap { info[$0] as? String }.filter { !$0.isEmpty }.map { $0.lowercased() }.sorted()
            result.append(PhysicalMediaIdentity(device: id, parent: parent(info),
                registryID: (info["MediaRegistryID"] as? NSNumber)?.uint64Value,
                size: (info["TotalSize"] as? NSNumber)?.int64Value ?? 0,
                model: string(info, "MediaName", "DeviceModel"), uuids: uuids))
        }
        return result.isEmpty ? nil : result
    }

    static func identifiers(in value: Any) -> Set<String> {
        var result: Set<String> = []
        func collect(_ value: Any) {
            if let dict = value as? [String: Any] {
                if let id = dict["DeviceIdentifier"] as? String { result.insert(id) }
                if let snapshot = dict["SnapshotBSD"] as? String { result.insert(snapshot) }
                dict.values.forEach(collect)
            } else if let values = value as? [Any] { values.forEach(collect) }
        }
        collect(value)
        return result
    }

    static func string(_ info: [String: Any], _ keys: String...) -> String? {
        keys.compactMap { info[$0] as? String }.first { !$0.isEmpty }
    }

    static func parent(_ info: [String: Any]) -> String? {
        string(info, "ParentWholeDisk", "PartOfWhole")
    }

    static func build(list: [String: Any], physicalIDs: Set<String>, apfs: [String: Any],
                      infos: [String: [String: Any]]) -> [ExternalDisk] {
        let entries = list["AllDisksAndPartitions"] as? [[String: Any]] ?? []
        let containers = apfs["Containers"] as? [[String: Any]] ?? []
        var output: [ExternalDisk] = []
        for entry in entries {
            guard let device = entry["DeviceIdentifier"] as? String,
                  physicalIDs.contains(device), let info = infos[device],
                  info["Internal"] as? Bool == false,
                  (info["Whole"] as? Bool ?? info["WholeDisk"] as? Bool) == true,
                  string(info, "VirtualOrPhysical") != "Virtual",
                  string(info, "BusProtocol") != "Disk Image" else { continue }

            var devices = identifiers(in: entry)
            let physicalDevices = devices
            var tokens: Set<String> = []
            var issue: String?
            var mappedAPFSStores: Set<String> = []
            for container in containers {
                let stores = container["PhysicalStores"] as? [[String: Any]]
                    ?? container["APFSPhysicalStores"] as? [[String: Any]] ?? []
                let parents = stores.compactMap { store -> String? in
                    guard let id = store["DeviceIdentifier"] as? String, let storeInfo = infos[id] else { return nil }
                    return parent(storeInfo)
                }
                guard parents.contains(device) else { continue }
                mappedAPFSStores.formUnion(stores.compactMap { $0["DeviceIdentifier"] as? String })
                devices.formUnion(identifiers(in: container))
                if let reference = container["ContainerReference"] as? String { devices.insert(reference) }
                if let uuid = string(container, "APFSContainerUUID", "ContainerUUID") {
                    tokens.insert(uuid.lowercased())
                }
                if stores.count != 1 || parents.count != stores.count {
                    issue = L10n.text("This APFS container spans multiple physical stores or has incomplete topology. Whole-drive unmounting is unsupported.")
                }
                if container["Volumes"] as? [[String: Any]] == nil {
                    issue = L10n.text("The APFS volume list is missing. The mount state of every volume cannot be verified.")
                }
            }

            // diskutil list can expose snapshots/volumes omitted by a partial apfs-list response.
            for related in entries where !identifiers(in: related).isDisjoint(with: devices) {
                devices.formUnion(identifiers(in: related))
            }

            for id in physicalDevices {
                guard let child = infos[id] else { continue }
                if string(child, "Content") == "Apple_APFS", !mappedAPFSStores.contains(id) {
                    issue = L10n.text("APFS container information is incomplete. Unmounting and unplug reminders are unavailable until all volumes can be verified.")
                }
                if string(child, "Content")?.hasPrefix("Apple_RAID") == true {
                    issue = L10n.text("Apple software RAID is unsupported. Use macOS Disk Utility instead.")
                }
            }

            // Include all visible children, not just the first mounted volume.
            for (id, child) in infos where parent(child).map(devices.contains) == true { devices.insert(id) }
            var volumes: [DiskVolume] = []
            for id in devices.sorted() {
                guard let child = infos[id] else {
                    issue = L10n.text("Some partition information could not be read. Check again before unmounting the whole drive.")
                    continue
                }
                for key in ["DiskUUID", "MediaUUID", "VolumeUUID", "APFSVolumeUUID", "APFSContainerUUID"] {
                    if let uuid = child[key] as? String, !uuid.isEmpty { tokens.insert(uuid.lowercased()) }
                }
                let mount = string(child, "MountPoint")
                if let mount, mount == "/" || mount == "/System/Volumes" || mount.hasPrefix("/System/Volumes/") {
                    issue = L10n.text("This drive contains a volume used by the running system and cannot be unmounted here.")
                }
                let name = string(child, "VolumeName")
                let content = string(child, "Content")
                if name != nil || mount != nil || string(child, "VolumeUUID", "APFSVolumeUUID") != nil {
                    if mount != nil || (content != "EFI" && name != "EFI") {
                        volumes.append(DiskVolume(device: id, uuid: string(child, "VolumeUUID", "APFSVolumeUUID"),
                                                  name: name ?? id, mountPoint: mount))
                    }
                }
            }
            let sortedTokens = tokens.sorted()
            let identity = string(info, "DiskUUID", "MediaUUID")?.lowercased() ?? sortedTokens.first
            if identity == nil { issue = L10n.text("No stable disk or partition UUID is available. Operations are disabled to avoid unmounting the wrong drive.") }
            output.append(ExternalDisk(
                id: identity ?? "unidentified-\(device)", wholeDisk: device,
                model: string(info, "MediaName", "DeviceModel", "IORegistryEntryName") ?? L10n.text("External drive"),
                size: (info["TotalSize"] as? NSNumber ?? info["Size"] as? NSNumber ?? info["IOKitSize"] as? NSNumber)?.int64Value ?? 0,
                solidState: info["SolidState"] as? Bool, connection: string(info, "BusProtocol") ?? L10n.text("External connection"),
                identityTokens: sortedTokens, volumes: volumes, safetyIssue: issue,
                mediaRegistryID: (info["MediaRegistryID"] as? NSNumber)?.uint64Value,
                physicalFingerprint: physicalFingerprint(entry: entry, infos: infos)
            ))
        }
        // Cloned UUIDs are not sufficient to select one of two simultaneously connected disks.
        let counts = Dictionary(grouping: output, by: \.id).mapValues(\.count)
        return output.map { disk in
            guard counts[disk.id, default: 0] > 1 else { return disk }
            return ExternalDisk(id: "duplicate-\(disk.wholeDisk)", wholeDisk: disk.wholeDisk, model: disk.model,
                                size: disk.size, solidState: disk.solidState, connection: disk.connection,
                                identityTokens: disk.identityTokens, volumes: disk.volumes,
                                safetyIssue: L10n.text("Duplicate disk UUIDs detected. Disconnect one of these drives and check again."),
                                mediaRegistryID: disk.mediaRegistryID, physicalFingerprint: disk.physicalFingerprint)
        }.sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
    }
}
