// Copyright (c) 2026 randymu
// Licensed under the UnplugCue Free Use and Non-Sale License 1.0.
import AppKit

@MainActor
enum AppIdentity {
    static let author = "randymu"
    static let copyright = "Copyright © 2026 randymu. All rights reserved."
    static let licenseName = "UnplugCue Free Use and Non-Sale License 1.0"
    static let licenseSummary = L10n.text("Free use, modification and free sharing are allowed, including use at work. Sale, paid distribution and inclusion in paid products require separate permission. Retain randymu attribution and the license when sharing.")

    static func showAbout() {
        let info = Bundle.main.infoDictionary ?? [:]
        let version = info["CFBundleShortVersionString"] as? String ?? L10n.text("Development build")
        let build = info["CFBundleVersion"] as? String ?? "—"
        let alert = NSAlert()
        alert.messageText = "UnplugCue \(version) (\(build))"
        alert.informativeText = L10n.text("Author and maintainer: %@\n%@\n\n%@\n%@", String(describing: author), String(describing: copyright), String(describing: licenseName), String(describing: licenseSummary))
        alert.addButton(withTitle: L10n.text("Close"))
        if Bundle.main.url(forResource: "LICENSE", withExtension: "txt") != nil {
            alert.addButton(withTitle: L10n.text("View full license"))
        }
        NSApp.activate(ignoringOtherApps: true)
        if alert.runModal() == .alertSecondButtonReturn {
            AppDocuments.showLicense()
        }
    }
}
