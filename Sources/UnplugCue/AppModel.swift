// Copyright (c) 2026 randymu
// Licensed under the UnplugCue Free Use and Non-Sale License 1.0.
import AppKit
import Foundation
import SwiftUI
import UniformTypeIdentifiers
@preconcurrency import UserNotifications

@MainActor
final class AppModel: ObservableObject {
    enum State: Equatable {
        case ready
        case checking
        case busy([DiskOccupant], String?, String?)
        case unmounting
        case countdown(Int)
        case safeToDisconnect
        case notConnected
        case alreadyUnmounted
        case failed(String)
    }

    @Published private(set) var disks: [ExternalDisk] = []
    @Published private(set) var states: [String: State] = [:]
    @Published private(set) var isRefreshing = false
    @Published private(set) var isPerformingOperation = false
    @Published private(set) var discoveryError: String?
    @Published private(set) var settingsError: String?
    @Published private(set) var systemIsDark: Bool
    @Published private var preferences = ReminderPreferences()
    private let preferencesStore: PreferencesStore
    private var settingsAvailable = true

    private let service: any DiskServicing
    private let notificationsEnabled: Bool
    private let syncsApplicationChrome: Bool
    private var countdownTasks: [String: Task<Void, Never>] = [:]
    private var watcher: DiskWatcher?
    private var appearanceObserver: NSObjectProtocol?
    private var refreshTask: Task<Void, Never>?
    private var safetyMonitorTask: Task<Void, Never>?
    init(service: any DiskServicing = DiskService(), monitoring: Bool = true, notificationsEnabled: Bool = true,
         preferencesStore: PreferencesStore = .live, syncsApplicationChrome: Bool? = nil) {
        self.service = service
        self.notificationsEnabled = notificationsEnabled
        self.preferencesStore = preferencesStore
        let shouldSyncChrome = syncsApplicationChrome ?? monitoring
        self.syncsApplicationChrome = shouldSyncChrome
        self.systemIsDark = SystemAppearanceReader.currentSystemIsDark()
        do { preferences = try preferencesStore.load() }
        catch {
            settingsAvailable = false
            settingsError = L10n.text("Could not load or migrate reminder settings. Existing files were kept unchanged: %@", error.localizedDescription)
        }
        if shouldSyncChrome {
            appearanceObserver = DistributedNotificationCenter.default().addObserver(
                forName: SystemAppearanceReader.interfaceThemeChangedNotification,
                object: nil,
                queue: .main
            ) { [weak self] _ in
                Task { @MainActor [weak self] in
                    self?.handleSystemAppearanceChanged()
                }
            }
            syncApplicationChrome()
        }
        guard monitoring, !ProcessInfo.processInfo.arguments.contains("--diagnostics") else { return }
        watcher = DiskWatcher { [weak self] in self?.scheduleRefresh() }
        Task { await refreshAll() }
        safetyMonitorTask = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(15))
                guard !Task.isCancelled, let self else { return }
                if self.states.values.contains(.safeToDisconnect) { await self.refreshAll() }
            }
        }
    }

    var reminderDelaySeconds: Int { preferences.reminderDelaySeconds }
    var appAppearance: AppAppearancePreference { preferences.appAppearance }
    var iconFollowsSystem: Bool { preferences.iconFollowsSystem }
    var lightSystemIconStyle: AppIconStyle { preferences.lightSystemIconStyle }
    var darkSystemIconStyle: AppIconStyle { preferences.darkSystemIconStyle }
    var fixedIconStyle: AppIconStyle { preferences.fixedIconStyle }

    var resolvedColorScheme: ColorScheme {
        AppearanceLogic.resolvedColorScheme(appAppearance: preferences.appAppearance, systemIsDark: systemIsDark)
    }

    var preferredColorScheme: ColorScheme? {
        switch preferences.appAppearance {
        case .system: nil
        case .light: .light
        case .dark: .dark
        }
    }

    var resolvedIconStyle: AppIconStyle {
        AppearanceLogic.resolvedIconStyle(
            iconFollowsSystem: preferences.iconFollowsSystem,
            systemIsDark: systemIsDark,
            lightSlot: preferences.lightSystemIconStyle,
            darkSlot: preferences.darkSystemIconStyle,
            fixed: preferences.fixedIconStyle
        )
    }

    var dockIconImage: NSImage {
        AppIconRenderer.dockImage(for: resolvedIconStyle)
    }

    func handleSystemAppearanceChanged() {
        systemIsDark = SystemAppearanceReader.currentSystemIsDark()
        syncApplicationChrome()
    }

    func syncApplicationChrome() {
        guard syncsApplicationChrome, let app = NSApp else { return }
        switch preferences.appAppearance {
        case .system:
            if app.appearance != nil { app.appearance = nil }
        case .light:
            if app.appearance?.name != .aqua { app.appearance = NSAppearance(named: .aqua) }
        case .dark:
            if app.appearance?.name != .darkAqua { app.appearance = NSAppearance(named: .darkAqua) }
        }
        app.applicationIconImage = AppIconRenderer.dockImage(for: resolvedIconStyle)
    }

    private func updatePreferences(_ mutate: (inout ReminderPreferences) -> Void) {
        guard settingsAvailable else { return }
        var updated = preferences
        mutate(&updated)
        updated.reminderDelaySeconds = ReminderPreferences.clampedDelaySeconds(updated.reminderDelaySeconds)
        do {
            try preferencesStore.save(updated)
            preferences = updated
            settingsError = nil
            syncApplicationChrome()
        } catch {
            settingsError = L10n.text("Could not save reminder settings: %@", error.localizedDescription)
        }
    }

    func state(for disk: ExternalDisk) -> State { states[disk.id] ?? .ready }

    func waitsBeforeReminder(for disk: ExternalDisk) -> Bool {
        if let preference = preferences.reminderDelays[disk.id] { return preference }
        let hadLegacyPreference = disk.volumes.contains { volume in
            guard let uuid = volume.uuid else { return false }
            return preferences.inheritedDelayedVolumeUUIDs.contains(uuid.lowercased())
        }
        return hadLegacyPreference || disk.solidState != true
    }

    func setWaitsBeforeReminder(_ enabled: Bool, for disk: ExternalDisk) {
        updatePreferences { $0.reminderDelays[disk.id] = enabled }
    }

    func setReminderDelaySeconds(_ seconds: Int) {
        updatePreferences { $0.reminderDelaySeconds = ReminderPreferences.clampedDelaySeconds(seconds) }
    }

    func setAppAppearance(_ appearance: AppAppearancePreference) {
        updatePreferences { $0.appAppearance = appearance }
    }

    func setIconFollowsSystem(_ follows: Bool) {
        updatePreferences { $0.iconFollowsSystem = follows }
    }

    func setIconStyle(_ style: AppIconStyle, darkSlot: Bool?) {
        updatePreferences { prefs in
            if prefs.iconFollowsSystem {
                if darkSlot == true { prefs.darkSystemIconStyle = style }
                else { prefs.lightSystemIconStyle = style }
            } else {
                prefs.fixedIconStyle = style
            }
        }
    }

    func resetDisplayAndTimerSettings() {
        updatePreferences { prefs in
            prefs.reminderDelaySeconds = ReminderPreferences.defaultDelaySeconds
            prefs.appAppearance = .system
            prefs.iconFollowsSystem = true
            prefs.lightSystemIconStyle = .warmOrange
            prefs.darkSystemIconStyle = .slateOrange
            prefs.fixedIconStyle = .slateOrange
        }
    }

    var canEditReminderSettings: Bool { settingsAvailable }

    var menuBarSymbol: String {
        if states.values.contains(where: { if case .countdown = $0 { true } else { false } }) { return "timer" }
        if states.values.contains(where: {
            if case .busy(_, _, let failure) = $0 { return failure != nil }
            if case .failed = $0 { return true }
            return false
        }) { return "exclamationmark.triangle" }
        return "externaldrive.badge.checkmark"
    }

    func exportDiagnostics() {
        let panel = NSSavePanel()
        panel.nameFieldStringValue = "UnplugCue-diagnostics.plist"
        panel.allowedContentTypes = [UTType(filenameExtension: "plist") ?? .data]
        panel.message = L10n.text("Reads device information without unmounting drives. The file includes drive names and UUIDs and is saved only to the location you choose.")
        guard panel.runModal() == .OK, let url = panel.url else { return }
        Task {
            do { try await DiskService().diagnosticData().write(to: url, options: .atomic) }
            catch { discoveryError = L10n.text("Could not export diagnostics: %@", String(describing: error.localizedDescription)) }
        }
    }

    private func scheduleRefresh() {
        refreshTask?.cancel()
        refreshTask = Task { [weak self] in
            try? await Task.sleep(for: .milliseconds(700))
            guard !Task.isCancelled else { return }
            await self?.refreshAll()
        }
    }

    func refreshAll() async {
        guard !isRefreshing, !isPerformingOperation else { return }
        isRefreshing = true
        defer { isRefreshing = false }
        do {
            let found = try await service.discover()
            let present = Set(found.map(\.id))
            for disk in found {
                let priorDisk = disks.first { $0.id == disk.id }
                if let issue = disk.safetyIssue {
                    invalidateSafety(for: disk.id, message: issue)
                } else if let priorDisk, !priorDisk.matches(disk) {
                    countdownTasks[disk.id]?.cancel()
                    clearReadyNotification(for: disk.id)
                    states[disk.id] = .failed(L10n.text("The device identity or partitions have changed. Verify the device and check again."))
                } else if !disk.isMounted {
                    switch states[disk.id] {
                    case .countdown?, .safeToDisconnect?: break
                    default: states[disk.id] = .alreadyUnmounted
                    }
                } else {
                    switch states[disk.id] {
                    case .busy?, .failed?: break
                    default:
                        countdownTasks[disk.id]?.cancel()
                        clearReadyNotification(for: disk.id)
                        states[disk.id] = .ready
                    }
                }
            }
            let missing = disks.filter { !present.contains($0.id) }
            for disk in missing {
                countdownTasks[disk.id]?.cancel()
                clearReadyNotification(for: disk.id)
                states[disk.id] = .notConnected
            }
            disks = found + missing
            discoveryError = nil
        } catch {
            discoveryError = error.localizedDescription
            for id in Array(states.keys) {
                switch states[id] {
                case .countdown?, .safeToDisconnect?, .alreadyUnmounted?:
                    invalidateSafety(for: id, message: L10n.text("The current unmount state could not be verified. Check again: %@", String(describing: error.localizedDescription)))
                default: break
                }
            }
        }
    }

    func checkOccupants(_ expected: ExternalDisk) async {
        guard !isPerformingOperation, !isRefreshing else { return }
        isPerformingOperation = true
        states[expected.id] = .checking
        defer { isPerformingOperation = false; scheduleRefresh() }
        do {
            guard let current = try await service.locate(expected) else {
                states[expected.id] = .notConnected
                return
            }
            replace(current)
            guard current.isMounted else { states[expected.id] = .alreadyUnmounted; return }
            let result = await service.occupyingProcesses(on: current)
            states[expected.id] = .busy(result.occupants, result.warning, nil)
        } catch { states[expected.id] = .failed(error.localizedDescription) }
    }

    func beginSafeUnmount(_ expected: ExternalDisk) async {
        guard !isPerformingOperation, !isRefreshing else { return }
        switch state(for: expected) {
        case .ready, .busy, .failed: break
        default: return
        }
        isPerformingOperation = true
        states[expected.id] = .checking
        defer { isPerformingOperation = false; scheduleRefresh() }
        do {
            guard let current = try await service.locate(expected) else {
                states[expected.id] = .notConnected
                return
            }
            replace(current)
            guard current.isMounted else { states[expected.id] = .alreadyUnmounted; return }
            // Open files are advisory; only macOS decides whether a normal unmount is allowed.
            _ = await service.occupyingProcesses(on: current)
            states[expected.id] = .unmounting
            do {
                guard try await service.unmountWholeDisk(current) else {
                    states[expected.id] = .alreadyUnmounted
                    return
                }
                guard await verifyStillUnmounted(current) else { return }
                if waitsBeforeReminder(for: current) { startCountdown(for: current) }
                else { states[expected.id] = .safeToDisconnect; notifyReady(for: current, delayed: false) }
            } catch {
                let failure = error.localizedDescription
                do {
                    guard let latest = try await service.locate(current) else {
                        states[expected.id] = .notConnected
                        return
                    }
                    replace(latest)
                    let result = await service.occupyingProcesses(on: latest)
                    states[expected.id] = .busy(result.occupants, result.warning, failure)
                } catch { states[expected.id] = .failed(L10n.text("%@\nThe follow-up check failed: %@", String(describing: failure), String(describing: error.localizedDescription))) }
            }
        } catch { states[expected.id] = .failed(error.localizedDescription) }
    }

    private func replace(_ disk: ExternalDisk) {
        if let index = disks.firstIndex(where: { $0.id == disk.id }) { disks[index] = disk }
    }

    private func invalidateSafety(for id: String, message: String) {
        countdownTasks[id]?.cancel()
        countdownTasks[id] = nil
        clearReadyNotification(for: id)
        states[id] = .failed(message)
    }

    private func clearReadyNotification(for id: String) {
        guard notificationsEnabled else { return }
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: ["unplugcue-\(id)"])
        center.removeDeliveredNotifications(withIdentifiers: ["unplugcue-\(id)"])
    }

    private func startCountdown(for disk: ExternalDisk) {
        countdownTasks[disk.id]?.cancel()
        let delaySeconds = preferences.reminderDelaySeconds
        states[disk.id] = .countdown(delaySeconds)
        countdownTasks[disk.id] = Task { [weak self] in
            guard let self else { return }
            let deadline = ContinuousClock.now.advanced(by: .seconds(delaySeconds))
            var ticks = 0
            while ContinuousClock.now < deadline {
                guard !Task.isCancelled else { return }
                let remaining = ContinuousClock.now.duration(to: deadline).components.seconds
                states[disk.id] = .countdown(max(1, Int(remaining) + 1))
                try? await Task.sleep(for: .seconds(1))
                ticks += 1
                guard !Task.isCancelled else { return }
                if ticks % 10 == 0, !(await verifyStillUnmounted(disk)) { return }
            }
            guard !Task.isCancelled, await verifyStillUnmounted(disk), !Task.isCancelled else { return }
            states[disk.id] = .safeToDisconnect
            notifyReady(for: disk, delayed: true)
        }
    }

    private func verifyStillUnmounted(_ disk: ExternalDisk) async -> Bool {
        do {
            let current = try await service.locate(disk)
            guard !Task.isCancelled else { return false }
            guard let current else {
                clearReadyNotification(for: disk.id)
                states[disk.id] = .notConnected
                return false
            }
            replace(current)
            guard !current.isMounted else {
                clearReadyNotification(for: disk.id)
                states[disk.id] = .ready
                return false
            }
            return true
        } catch {
            if !Task.isCancelled { invalidateSafety(for: disk.id, message: L10n.text("Reminder stopped because the unmount state could not be verified: %@", String(describing: error.localizedDescription))) }
            return false
        }
    }

    private func notifyReady(for disk: ExternalDisk, delayed: Bool) {
        guard notificationsEnabled else { return }
        NSSound(named: "Glass")?.play()
        let content = UNMutableNotificationContent()
        content.title = L10n.text("%@ has been safely unmounted", String(describing: disk.name))
        content.body = delayed ? L10n.text("You can turn off the drive enclosure or unplug its cable.") : L10n.text("You can unplug the cable.")
        content.sound = .default
        let center = UNUserNotificationCenter.current()
        center.requestAuthorization(options: [.alert, .sound]) { [weak self] granted, _ in
            guard granted else { return }
            Task { @MainActor in
                guard let self, self.states[disk.id] == .safeToDisconnect,
                      await self.verifyStillUnmounted(disk), self.states[disk.id] == .safeToDisconnect else { return }
                try? await center.add(UNNotificationRequest(identifier: "unplugcue-\(disk.id)", content: content, trigger: nil))
            }
        }
    }
}
