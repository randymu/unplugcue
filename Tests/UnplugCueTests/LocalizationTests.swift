import XCTest
@testable import UnplugCue

final class LocalizationTests: XCTestCase {
    func testResolvesSupportedSystemLanguageOrder() {
        XCTAssertEqual(AppLanguage.resolve(["zh-CN", "en-US"]), .simplifiedChinese)
        XCTAssertEqual(AppLanguage.resolve(["en-GB", "zh-Hans"]), .english)
        XCTAssertEqual(AppLanguage.resolve(["zh-Hant-TW"]), .simplifiedChinese)
        XCTAssertEqual(AppLanguage.resolve(["fr-FR", "zh_Hans_CN"]), .simplifiedChinese)
        XCTAssertEqual(AppLanguage.resolve(["ja-JP"]), .english)
        XCTAssertEqual(AppLanguage.resolve([]), .english)
    }

    func testBothTablesHaveMatchingKeysAndFormatArguments() throws {
        func table(_ language: AppLanguage) throws -> [String: String] {
            let url = try XCTUnwrap(L10n.resources.url(forResource: "Localizable", withExtension: "strings", subdirectory: nil, localization: language.rawValue))
            return try XCTUnwrap(PropertyListSerialization.propertyList(from: Data(contentsOf: url), format: nil) as? [String: String])
        }
        let english = try table(.english)
        let chinese = try table(.simplifiedChinese)
        XCTAssertGreaterThanOrEqual(english.count, 100)
        XCTAssertEqual(Set(english.keys), Set(chinese.keys))
        for key in english.keys {
            let sourceCount = key.components(separatedBy: "%@").count - 1
            for language in AppLanguage.allCases {
                let value = L10n.text(key, language: language)
                XCTAssertFalse(value.isEmpty, key)
                XCTAssertEqual(value, language == .english ? english[key] : chinese[key], key)
                XCTAssertEqual(value.components(separatedBy: "%@").count - 1, sourceCount, key)
                if language == .english { XCTAssertNil(value.range(of: "[\\p{Han}]", options: .regularExpression), key) }
            }
        }
    }

    func testUserProvidedNamesAndPathsArePreservedInTranslations() {
        let name = "照片 %@ 100% / Backup"
        XCTAssertEqual(L10n.text("Safely unmount “%@”?", language: .english, arguments: [name]), "Safely unmount “\(name)”?" )
        XCTAssertEqual(L10n.text("Safely unmount “%@”?", language: .simplifiedChinese, arguments: [name]), "安全卸载「\(name)」？")
        XCTAssertEqual(L10n.text("%@\nThe follow-up check failed: %@", language: .english, arguments: ["busy", "/Volumes/工作"]), "busy\nThe follow-up check failed: /Volumes/工作")
    }
}
