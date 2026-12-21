// Copyright (c) 2026 randymu
// Licensed under the UnplugCue Free Use and Non-Sale License 1.0.
import SwiftUI

@main
struct UnplugCueApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @StateObject private var model = AppModel()

    var body: some Scene {
        Window("UnplugCue", id: "main") {
            MainWindowContent(model: model, delegate: appDelegate)
                .frame(minWidth: 880, idealWidth: 920, minHeight: 560, idealHeight: 590)
        }
        .windowStyle(.hiddenTitleBar)
        .windowResizability(.automatic)
        .commands {
            CommandGroup(replacing: .appInfo) {
                Button(L10n.text("About UnplugCue")) { AppIdentity.showAbout() }
            }
            CommandGroup(after: .appInfo) {
                Button(L10n.text("View license")) { AppDocuments.showLicense() }
            }
            CommandGroup(replacing: .help) {
                Button(L10n.text("User guide")) { AppDocuments.showHelp() }
            }
        }

        MenuBarExtra {
            MenuBarView(model: model)
                .preferredColorScheme(model.preferredColorScheme)
        } label: {
            Image(systemName: model.menuBarSymbol)
        }
        .menuBarExtraStyle(.window)
    }
}

private struct MainWindowContent: View {
    @ObservedObject var model: AppModel
    let delegate: AppDelegate
    @Environment(\.openWindow) private var openWindow

    var body: some View {
        MainView(model: model)
            .preferredColorScheme(model.preferredColorScheme)
            .onAppear {
                let action = openWindow
                delegate.reopenMainWindow = { action(id: "main") }
                model.syncApplicationChrome()
            }
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    var reopenMainWindow: (() -> Void)?

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows _: Bool) -> Bool {
        // The single Window scene reuses its window, including when another popover is visible.
        reopenMainWindow?()
        sender.activate(ignoringOtherApps: true)
        return true
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        let args = ProcessInfo.processInfo.arguments
        if let flag = args.firstIndex(of: "--diagnostics"), args.indices.contains(flag + 1) {
            let path = args[flag + 1]
            Task {
                do {
                    let disks = try await DiskService().discover()
                    let encoder = JSONEncoder()
                    encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
                    try encoder.encode(disks).write(to: URL(fileURLWithPath: path), options: .atomic)
                } catch {
                    try? Data(error.localizedDescription.utf8).write(to: URL(fileURLWithPath: path), options: .atomic)
                }
                NSApp.terminate(nil)
            }
            return
        }
        let otherCopies = NSWorkspace.shared.runningApplications.filter {
            $0.processIdentifier != ProcessInfo.processInfo.processIdentifier &&
            ["com.randymu.UnplugCue", LegacyCompatibility.bundleIdentifier].contains($0.bundleIdentifier ?? "")
        }
        guard otherCopies.isEmpty else {
            let alert = NSAlert()
            alert.messageText = L10n.text("Another copy is running")
            alert.informativeText = L10n.text("Quit the other copy of UnplugCue before opening this version.")
            alert.addButton(withTitle: L10n.text("Close"))
            NSApp.activate(ignoringOtherApps: true)
            alert.runModal()
            NSApp.terminate(nil)
            return
        }
        NSApp.setActivationPolicy(.regular)
        NSApp.activate(ignoringOtherApps: true)
    }
}
