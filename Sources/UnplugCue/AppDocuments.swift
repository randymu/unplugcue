// Copyright (c) 2026 randymu
// Licensed under the UnplugCue Free Use and Non-Sale License 1.0.
import AppKit

@MainActor
enum AppDocuments {
    static func showHelp() {
        open(L10n.language == .simplifiedChinese ? "请先阅读-简体中文" : "Read-Me-English")
    }

    static func showLicense() {
        // The authoritative English license also includes a Chinese explanatory summary.
        open("LICENSE")
    }

    private static func open(_ name: String) {
        if let url = Bundle.main.url(forResource: name, withExtension: "txt", subdirectory: "Documentation"),
           NSWorkspace.shared.open(url) { return }
        let alert = NSAlert()
        alert.messageText = L10n.text("Unable to open document")
        alert.informativeText = L10n.text("The bundled document could not be opened. Please reinstall UnplugCue from its original download.")
        alert.addButton(withTitle: L10n.text("Close"))
        NSApp.activate(ignoringOtherApps: true)
        alert.runModal()
    }
}
