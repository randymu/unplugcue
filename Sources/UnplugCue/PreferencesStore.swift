// Copyright (c) 2026 randymu
// Licensed under the UnplugCue Free Use and Non-Sale License 1.0.
import Foundation

// These are read-only compatibility identifiers, never names for newly written data.
enum LegacyCompatibility {
    static let bundleIdentifier = "com.randymu.LaCieSafeOff"
    static let supportFolder = "LaCieSafeOff"
}

enum AppAppearancePreference: String, Codable, CaseIterable, Sendable {
    case system
    case light
    case dark
}

enum AppIconStyle: String, Codable, CaseIterable, Sendable {
    case warmOrange
    case slateOrange
    case nightGlow
    case darkAmber
}

struct ReminderPreferences: Codable, Equatable {
    static let defaultDelaySeconds = 60
    static let minDelaySeconds = 5
    static let maxDelaySeconds = 600

    var schemaVersion = 1
    var reminderDelays: [String: Bool] = [:]
    var inheritedDelayedVolumeUUIDs: [String] = []
    var reminderDelaySeconds: Int = Self.defaultDelaySeconds
    var appAppearance: AppAppearancePreference = .system
    var iconFollowsSystem: Bool = true
    var lightSystemIconStyle: AppIconStyle = .warmOrange
    var darkSystemIconStyle: AppIconStyle = .slateOrange
    var fixedIconStyle: AppIconStyle = .slateOrange

    init(
        schemaVersion: Int = 1,
        reminderDelays: [String: Bool] = [:],
        inheritedDelayedVolumeUUIDs: [String] = [],
        reminderDelaySeconds: Int = Self.defaultDelaySeconds,
        appAppearance: AppAppearancePreference = .system,
        iconFollowsSystem: Bool = true,
        lightSystemIconStyle: AppIconStyle = .warmOrange,
        darkSystemIconStyle: AppIconStyle = .slateOrange,
        fixedIconStyle: AppIconStyle = .slateOrange
    ) {
        self.schemaVersion = schemaVersion
        self.reminderDelays = reminderDelays
        self.inheritedDelayedVolumeUUIDs = inheritedDelayedVolumeUUIDs
        self.reminderDelaySeconds = Self.clampedDelaySeconds(reminderDelaySeconds)
        self.appAppearance = appAppearance
        self.iconFollowsSystem = iconFollowsSystem
        self.lightSystemIconStyle = lightSystemIconStyle
        self.darkSystemIconStyle = darkSystemIconStyle
        self.fixedIconStyle = fixedIconStyle
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        schemaVersion = try container.decodeIfPresent(Int.self, forKey: .schemaVersion) ?? 1
        reminderDelays = try container.decodeIfPresent([String: Bool].self, forKey: .reminderDelays) ?? [:]
        inheritedDelayedVolumeUUIDs = try container.decodeIfPresent([String].self, forKey: .inheritedDelayedVolumeUUIDs) ?? []
        let rawDelay = try container.decodeIfPresent(Int.self, forKey: .reminderDelaySeconds) ?? Self.defaultDelaySeconds
        reminderDelaySeconds = Self.clampedDelaySeconds(rawDelay)
        appAppearance = try container.decodeIfPresent(AppAppearancePreference.self, forKey: .appAppearance) ?? .system
        iconFollowsSystem = try container.decodeIfPresent(Bool.self, forKey: .iconFollowsSystem) ?? true
        lightSystemIconStyle = try container.decodeIfPresent(AppIconStyle.self, forKey: .lightSystemIconStyle) ?? .warmOrange
        darkSystemIconStyle = try container.decodeIfPresent(AppIconStyle.self, forKey: .darkSystemIconStyle) ?? .slateOrange
        fixedIconStyle = try container.decodeIfPresent(AppIconStyle.self, forKey: .fixedIconStyle) ?? .slateOrange
    }

    static func clampedDelaySeconds(_ seconds: Int) -> Int {
        min(maxDelaySeconds, max(minDelaySeconds, seconds))
    }
}

struct PreferencesStore {
    let directory: URL
    let legacyDirectory: URL?

    static var live: Self {
        let support = FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent("Library/Application Support", isDirectory: true)
        return Self(directory: support.appendingPathComponent("UnplugCue", isDirectory: true),
                    legacyDirectory: support.appendingPathComponent(LegacyCompatibility.supportFolder, isDirectory: true))
    }

    var fileURL: URL { directory.appendingPathComponent("preferences.json") }

    func load() throws -> ReminderPreferences {
        let files = FileManager.default
        if files.fileExists(atPath: fileURL.path) {
            let preferences = try JSONDecoder().decode(ReminderPreferences.self, from: Data(contentsOf: fileURL))
            guard preferences.schemaVersion == 1 else { throw PreferencesError.unsupportedVersion }
            return preferences
        }
        var preferences = ReminderPreferences()
        guard let legacyDirectory else { return preferences }
        var foundLegacyData = false
        let oldPreferences = legacyDirectory.appendingPathComponent("preferences.json")
        if files.fileExists(atPath: oldPreferences.path) {
            preferences.reminderDelays = try JSONDecoder().decode([String: Bool].self, from: Data(contentsOf: oldPreferences))
            foundLegacyData = true
        }
        struct VolumePreference: Decodable { let volumeUUID: String }
        for filename in ["target.json", "target-8t.json"] {
            let url = legacyDirectory.appendingPathComponent(filename)
            guard files.fileExists(atPath: url.path) else { continue }
            let target = try JSONDecoder().decode(VolumePreference.self, from: Data(contentsOf: url))
            preferences.inheritedDelayedVolumeUUIDs.append(target.volumeUUID.lowercased())
            foundLegacyData = true
        }
        preferences.inheritedDelayedVolumeUUIDs = Array(Set(preferences.inheritedDelayedVolumeUUIDs)).sorted()
        // Write atomically before using the migrated state. Keep the originals for rollback.
        if foundLegacyData { try save(preferences) }
        return preferences
    }

    func save(_ preferences: ReminderPreferences) throws {
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true,
                                                attributes: [.posixPermissions: 0o700])
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        try encoder.encode(preferences).write(to: fileURL, options: .atomic)
        try FileManager.default.setAttributes([.posixPermissions: 0o600], ofItemAtPath: fileURL.path)
    }
}

enum PreferencesError: LocalizedError {
    case unsupportedVersion
    var errorDescription: String? {
        L10n.text("This settings file was created by a newer version. It has not been changed.")
    }
}
