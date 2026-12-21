// Copyright (c) 2026 randymu
// Licensed under the UnplugCue Free Use and Non-Sale License 1.0.
import Foundation

enum AppLanguage: String, CaseIterable {
    case english = "en"
    case simplifiedChinese = "zh-Hans"

    static func resolve(_ preferences: [String]) -> Self {
        for identifier in preferences {
            let code = identifier.replacingOccurrences(of: "_", with: "-").lowercased()
            if code == "zh" || code.hasPrefix("zh-") { return .simplifiedChinese }
            if code == "en" || code.hasPrefix("en-") { return .english }
        }
        return .english
    }
}

enum L10n {
    // Read once per launch, including a language selected for this app in macOS settings.
    static let language = AppLanguage.resolve(Locale.preferredLanguages)

    static var resources: Bundle {
        if Bundle.main.url(forResource: "Localizable", withExtension: "strings", subdirectory: nil, localization: "en") != nil {
            return Bundle.main
        }
        // Locate SwiftPM's adjacent resource bundle without embedding a developer's build path.
        let containers = [Bundle.main.bundleURL.deletingLastPathComponent(),
                          Bundle(for: LocalizationBundleAnchor.self).bundleURL.deletingLastPathComponent()]
        for container in containers {
            if let bundle = Bundle(url: container.appendingPathComponent("UnplugCue_UnplugCue.bundle")) {
                return bundle
            }
        }
        preconditionFailure("Missing UnplugCue language resources.")
    }

    static func text(_ key: String, _ arguments: String...) -> String {
        text(key, language: language, arguments: arguments)
    }

    static func text(_ key: String, language: AppLanguage, arguments: [String] = []) -> String {
        // SwiftPM normalizes language directory names to lowercase.
        let folder = resources.path(forResource: language.rawValue.lowercased(), ofType: "lproj")
            ?? resources.path(forResource: language.rawValue, ofType: "lproj")
        let localized = folder.flatMap(Bundle.init(path:))?
            .localizedString(forKey: key, value: key, table: nil) ?? key
        guard !arguments.isEmpty else { return localized }
        return String(format: localized, locale: Locale(identifier: language.rawValue), arguments: arguments)
    }
}

private final class LocalizationBundleAnchor: NSObject {}
