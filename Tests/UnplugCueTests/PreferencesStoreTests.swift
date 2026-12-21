import XCTest
@testable import UnplugCue

final class PreferencesStoreTests: XCTestCase {
    private let root = FileManager.default.temporaryDirectory.appendingPathComponent("UnplugCueMigrationTests-\(UUID().uuidString)")
    private var store: PreferencesStore {
        PreferencesStore(directory: root.appendingPathComponent("UnplugCue"), legacyDirectory: root.appendingPathComponent("Legacy"))
    }

    override func tearDownWithError() throws {
        if FileManager.default.fileExists(atPath: root.path) { try FileManager.default.removeItem(at: root) }
    }

    private func legacy(_ filename: String, contents: String) throws {
        let directory = try XCTUnwrap(store.legacyDirectory)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        try Data(contents.utf8).write(to: directory.appendingPathComponent(filename))
    }

    func testFreshInstallDoesNotCreateFilesUntilSettingsAreSaved() throws {
        XCTAssertEqual(try store.load(), ReminderPreferences())
        XCTAssertFalse(FileManager.default.fileExists(atPath: root.path))
    }

    func testMigratesPerDriveSettingsAndBothEarlierTargetsOnce() throws {
        try legacy("preferences.json", contents: "{\"ssd\":false,\"hdd\":true}")
        try legacy("target.json", contents: "{\"volumeUUID\":\"ABC\"}")
        try legacy("target-8t.json", contents: "{\"volumeUUID\":\"DEF\"}")
        let preferences = try store.load()
        XCTAssertEqual(preferences.reminderDelays, ["ssd": false, "hdd": true])
        XCTAssertEqual(preferences.inheritedDelayedVolumeUUIDs, ["abc", "def"])
        XCTAssertTrue(FileManager.default.fileExists(atPath: store.fileURL.path))
        XCTAssertTrue(FileManager.default.fileExists(atPath: try XCTUnwrap(store.legacyDirectory).appendingPathComponent("target.json").path))
        try legacy("preferences.json", contents: "{\"ssd\":true}")
        XCTAssertEqual(try store.load(), preferences, "New settings must take precedence over an older installation")
    }

    func testMigrationDeduplicatesUUIDsAndPersistsChanges() throws {
        try legacy("target.json", contents: "{\"volumeUUID\":\"ABC\"}")
        try legacy("target-8t.json", contents: "{\"volumeUUID\":\"abc\"}")
        var preferences = try store.load()
        XCTAssertEqual(preferences.inheritedDelayedVolumeUUIDs, ["abc"])
        preferences.reminderDelays["drive"] = false
        try store.save(preferences)
        XCTAssertEqual(try store.load(), preferences)
        let json = try String(contentsOf: store.fileURL, encoding: .utf8)
        XCTAssertFalse(json.contains("LaCie"))
    }

    func testCorruptLegacyDataDoesNotWritePartialMigration() throws {
        try legacy("preferences.json", contents: "{\"ssd\":false}")
        try legacy("target.json", contents: "broken")
        XCTAssertThrowsError(try store.load())
        XCTAssertFalse(FileManager.default.fileExists(atPath: store.fileURL.path))
        XCTAssertEqual(try String(contentsOf: try XCTUnwrap(store.legacyDirectory).appendingPathComponent("target.json"), encoding: .utf8), "broken")
    }

    func testCorruptNewDataIsNotReplacedByLegacyData() throws {
        try legacy("preferences.json", contents: "{\"drive\":true}")
        try FileManager.default.createDirectory(at: store.directory, withIntermediateDirectories: true)
        try Data("broken".utf8).write(to: store.fileURL)
        XCTAssertThrowsError(try store.load())
        XCTAssertEqual(try String(contentsOf: store.fileURL, encoding: .utf8), "broken")
    }

    func testFutureSchemaIsNotOverwritten() throws {
        var preferences = ReminderPreferences()
        preferences.schemaVersion = 99
        try store.save(preferences)
        let original = try Data(contentsOf: store.fileURL)
        XCTAssertThrowsError(try store.load())
        XCTAssertEqual(try Data(contentsOf: store.fileURL), original)
    }

    func testFailedMigrationWriteLeavesOriginalPreferencesIntact() throws {
        try legacy("preferences.json", contents: "{\"drive\":false}")
        try Data("blocked directory".utf8).write(to: store.directory)
        XCTAssertThrowsError(try store.load())
        let original = try XCTUnwrap(store.legacyDirectory).appendingPathComponent("preferences.json")
        XCTAssertEqual(try String(contentsOf: original, encoding: .utf8), "{\"drive\":false}")
    }

    @MainActor func testEarlierTargetDelaySurvivesWithoutAnExplicitPerDriveChoice() throws {
        try legacy("target.json", contents: "{\"volumeUUID\":\"VOL\"}")
        let disk = ExternalDisk(id: "test", wholeDisk: "disk20", model: "Test", size: 100,
            solidState: true, connection: "USB", identityTokens: ["test"],
            volumes: [DiskVolume(device: "disk20s1", uuid: "vol", name: "Test", mountPoint: nil)], safetyIssue: nil)
        let model = AppModel(service: FakeDiskService(disk: disk), monitoring: false, notificationsEnabled: false, preferencesStore: store)
        XCTAssertTrue(model.waitsBeforeReminder(for: disk))
        XCTAssertEqual(try store.load().inheritedDelayedVolumeUUIDs, ["vol"])
    }

    @MainActor func testModelKeepsCustomDelayAndAllowsFutureEdits() throws {
        try legacy("preferences.json", contents: "{\"test\":false}")
        try legacy("target.json", contents: "{\"volumeUUID\":\"VOL\"}")
        let disk = ExternalDisk(id: "test", wholeDisk: "disk20", model: "Test", size: 100,
            solidState: true, connection: "USB", identityTokens: ["test"],
            volumes: [DiskVolume(device: "disk20s1", uuid: "VOL", name: "Test", mountPoint: "/Volumes/Test")], safetyIssue: nil)
        let model = AppModel(service: FakeDiskService(disk: disk), monitoring: false, notificationsEnabled: false, preferencesStore: store)
        XCTAssertFalse(model.waitsBeforeReminder(for: disk), "Explicit preference must override the inherited target")
        model.setWaitsBeforeReminder(true, for: disk)
        XCTAssertTrue(model.waitsBeforeReminder(for: disk))
        XCTAssertEqual(try store.load().reminderDelays["test"], true)
        XCTAssertNil(model.settingsError)
    }

    @MainActor func testModelDoesNotOverwriteUnreadableSettings() throws {
        try FileManager.default.createDirectory(at: store.directory, withIntermediateDirectories: true)
        try Data("broken".utf8).write(to: store.fileURL)
        let disk = ExternalDisk(id: "test", wholeDisk: "disk20", model: "Test", size: 100,
            solidState: true, connection: "USB", identityTokens: [], volumes: [], safetyIssue: nil)
        let model = AppModel(service: FakeDiskService(disk: disk), monitoring: false, notificationsEnabled: false, preferencesStore: store)
        XCTAssertNotNil(model.settingsError)
        XCTAssertFalse(model.canEditReminderSettings)
        model.setWaitsBeforeReminder(true, for: disk)
        XCTAssertEqual(try String(contentsOf: store.fileURL, encoding: .utf8), "broken")
    }

    func testDecodesLegacyV1WithoutDisplayAndTimerKeysUsingDefaults() throws {
        try FileManager.default.createDirectory(at: store.directory, withIntermediateDirectories: true)
        let minimalV1 = "{\"schemaVersion\":1,\"reminderDelays\":{\"disk\":false},\"inheritedDelayedVolumeUUIDs\":[\"abc\"]}"
        try Data(minimalV1.utf8).write(to: store.fileURL)
        let loaded = try store.load()
        XCTAssertEqual(loaded.reminderDelays, ["disk": false])
        XCTAssertEqual(loaded.reminderDelaySeconds, 60)
        XCTAssertEqual(loaded.appAppearance, .system)
        XCTAssertTrue(loaded.iconFollowsSystem)
        XCTAssertEqual(loaded.lightSystemIconStyle, .warmOrange)
        XCTAssertEqual(loaded.darkSystemIconStyle, .slateOrange)
        XCTAssertEqual(loaded.fixedIconStyle, .slateOrange)
    }

    func testClampsAndPersistsCustomDelayAppearanceAndIcons() throws {
        var prefs = ReminderPreferences(
            reminderDelaySeconds: 9999,
            appAppearance: .dark,
            iconFollowsSystem: false,
            lightSystemIconStyle: .darkAmber,
            darkSystemIconStyle: .nightGlow,
            fixedIconStyle: .nightGlow
        )
        XCTAssertEqual(prefs.reminderDelaySeconds, 600)
        prefs.reminderDelaySeconds = ReminderPreferences.clampedDelaySeconds(1)
        XCTAssertEqual(prefs.reminderDelaySeconds, 5)
        try store.save(prefs)
        XCTAssertEqual(try store.load(), prefs)
    }

    func testDecoupledAppearanceAndIconLogicAcrossAll12Cases() {
        for systemIsDark in [false, true] {
            for appUI in AppAppearancePreference.allCases {
                for followSystem in [true, false] {
                    let resolvedUI = AppearanceLogic.resolvedColorScheme(appAppearance: appUI, systemIsDark: systemIsDark)
                    let expectedUI: Bool = switch appUI {
                    case .system: systemIsDark
                    case .light: false
                    case .dark: true
                    }
                    XCTAssertEqual(resolvedUI == .dark, expectedUI)

                    let resolvedIcon = AppearanceLogic.resolvedIconStyle(
                        iconFollowsSystem: followSystem,
                        systemIsDark: systemIsDark,
                        lightSlot: .warmOrange,
                        darkSlot: .nightGlow,
                        fixed: .darkAmber
                    )
                    let expectedIcon: AppIconStyle = followSystem
                        ? (systemIsDark ? .nightGlow : .warmOrange)
                        : .darkAmber
                    XCTAssertEqual(resolvedIcon, expectedIcon)
                }
            }
        }
    }
}
