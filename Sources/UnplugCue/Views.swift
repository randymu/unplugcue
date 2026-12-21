// Copyright (c) 2026 randymu
// Licensed under the UnplugCue Free Use and Non-Sale License 1.0.
import AppKit
import SwiftUI

struct MainView: View {
    @ObservedObject var model: AppModel
    @Environment(\.colorScheme) private var colorScheme
    @State private var selectedDiskID: String?
    @State private var occupancySheetDisk: ExternalDisk?
    @State private var confirmUnmountDisk: ExternalDisk?
    @State private var helpSheetInitialTab: HelpAndMoreTab?
    @State private var showSettingsSheet = false

    private var selectedDisk: ExternalDisk? {
        if let selectedDiskID, let match = model.disks.first(where: { $0.id == selectedDiskID }) {
            return match
        }
        return model.disks.first
    }

    var body: some View {
        ZStack {
            BentoPalette.stageBackground(for: colorScheme)

            HStack(spacing: 0) {
                LeftDriveRailView(
                    model: model,
                    selectedDiskID: selectedDisk?.id,
                    onSelectDisk: { selectedDiskID = $0 },
                    onOpenHelp: { helpSheetInitialTab = .guide },
                    onOpenSettings: { showSettingsSheet = true }
                )

                rightWorkspaceCanvas
                    .padding(.top, 12)
                    .padding(.trailing, 12)
                    .padding(.bottom, 12)
                    .padding(.leading, 14)
            }
        }
        .ignoresSafeArea(.container, edges: .top)
        .background(MainWindowChromeConfigurator())
        .onChange(of: model.disks) { _, newDisks in
            if let currentID = selectedDiskID, newDisks.contains(where: { $0.id == currentID }) {
                return
            }
            selectedDiskID = newDisks.first?.id
        }
        .sheet(item: $occupancySheetDisk) { disk in
            OccupancySheetView(disk: disk, model: model) {
                occupancySheetDisk = nil
            }
            .preferredColorScheme(model.preferredColorScheme)
        }
        .sheet(item: $confirmUnmountDisk) { disk in
            ConfirmUnmountSheetView(
                disk: disk,
                onCancel: { confirmUnmountDisk = nil },
                onConfirm: {
                    confirmUnmountDisk = nil
                    Task {
                        await model.beginSafeUnmount(disk)
                        if case .busy(let occupants, let warning, let failure) = model.state(for: disk),
                           failure != nil || !occupants.isEmpty || warning != nil {
                            occupancySheetDisk = disk
                        }
                    }
                }
            )
            .preferredColorScheme(model.preferredColorScheme)
        }
        .sheet(item: $helpSheetInitialTab) { tab in
            HelpAndMoreSheetView(model: model, selectedTab: tab) {
                helpSheetInitialTab = nil
            }
            .preferredColorScheme(model.preferredColorScheme)
        }
        .sheet(isPresented: $showSettingsSheet) {
            SettingsSheetView(model: model) {
                showSettingsSheet = false
            }
            .preferredColorScheme(model.preferredColorScheme)
        }
    }

    private var rightWorkspaceCanvas: some View {
        VStack(alignment: .leading, spacing: 14) {
            if let disk = selectedDisk {
                HStack(alignment: .center, spacing: 12) {
                    VStack(alignment: .leading, spacing: 3) {
                        Text(disk.name)
                            .font(.system(size: 23, weight: .bold))
                            .foregroundStyle(BentoPalette.inkPrimary)
                            .lineLimit(1)
                        Text(L10n.text("External drives · Unmount and check open files"))
                            .font(.system(size: 12.5))
                            .foregroundStyle(BentoPalette.inkSecondary)
                    }
                    Spacer()
                    if model.isRefreshing {
                        ProgressView()
                            .controlSize(.small)
                    }
                }
            }

            if let error = model.discoveryError {
                bannerError(error, color: BentoPalette.alertRed)
            }
            if let error = model.settingsError {
                bannerError(error, color: BentoPalette.coralTint)
            }

            if let disk = selectedDisk {
                DriveDetailCardView(
                    disk: disk,
                    model: model,
                    onCheckOccupants: {
                        Task {
                            await model.checkOccupants(disk)
                            if case .busy(let occupants, let warning, let failure) = model.state(for: disk),
                               !occupants.isEmpty || warning != nil || failure != nil {
                                occupancySheetDisk = disk
                            }
                        }
                    },
                    onOpenOccupancySheet: { occupancySheetDisk = disk },
                    onRequestUnmount: { confirmUnmountDisk = disk }
                )
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
            } else {
                emptyCenterView
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
            }

            bottomUtilityBar
        }
        .padding(.top, 20)
        .padding(.horizontal, 20)
        .padding(.bottom, 16)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(BentoPalette.shellBackground)
                .shadow(color: Color.black.opacity(colorScheme == .dark ? 0.38 : 0.14), radius: 24, x: 0, y: 12)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .stroke(BentoPalette.shellStroke, lineWidth: 1.5)
        )
    }

    private func bannerError(_ message: String, color: Color) -> some View {
        Label(message, systemImage: "exclamationmark.triangle")
            .font(.system(size: 12))
            .foregroundStyle(color)
            .textSelection(.enabled)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(color.opacity(0.10), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private var emptyCenterView: some View {
        VStack(spacing: 14) {
            BentoIconWell(outerSize: 68, innerSize: 56) {
                Image(systemName: model.isRefreshing ? "arrow.triangle.2.circlepath" : "externaldrive")
                    .font(.system(size: 24, weight: .medium))
                    .foregroundStyle(BentoPalette.inkSecondary)
            }
            VStack(spacing: 6) {
                Text(model.isRefreshing ? L10n.text("Reading drive information") : L10n.text("No external physical drives found"))
                    .font(.system(size: 15.5, weight: .semibold))
                    .foregroundStyle(BentoPalette.inkPrimary)
                    .multilineTextAlignment(.center)
                Text(L10n.text("Internal drives, network drives and disk images are excluded."))
                    .font(.system(size: 12.5))
                    .foregroundStyle(BentoPalette.inkSecondary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.horizontal, 32)
        .padding(.vertical, 34)
        .frame(maxWidth: 360)
        .background(BentoPalette.wellBackground, in: RoundedRectangle(cornerRadius: 26, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .stroke(BentoPalette.wellStroke, lineWidth: 1)
        )
    }

    private var bottomUtilityBar: some View {
        HStack(spacing: 8) {
            Button {
                Task { await model.refreshAll() }
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "arrow.clockwise")
                        .font(.system(size: 11.5, weight: .semibold))
                    Text(L10n.text("Refresh drives"))
                }
            }
            .buttonStyle(WhitePillButtonStyle(minHeight: 32, horizontalPadding: 14))
            .disabled(model.isRefreshing || model.isPerformingOperation)

            Button {
                model.exportDiagnostics()
            } label: {
                Image(systemName: "stethoscope")
                    .font(.system(size: 12.5, weight: .medium))
                    .foregroundStyle(BentoPalette.inkPrimary)
                    .frame(width: 32, height: 32)
                    .background(BentoPalette.cardWhite, in: Circle())
                    .overlay(Circle().stroke(BentoPalette.cardBorder, lineWidth: 0.75))
                    .shadow(color: Color.black.opacity(colorScheme == .dark ? 0.24 : 0.05), radius: 4, x: 0, y: 2)
            }
            .buttonStyle(.plain)
            .help(L10n.text("Export read-only device diagnostics"))
            .accessibilityLabel(L10n.text("Export read-only device diagnostics"))
            .disabled(model.isRefreshing || model.isPerformingOperation)

            Spacer()

            Button(L10n.text("Quit")) {
                NSApplication.shared.terminate(nil)
            }
            .buttonStyle(WhitePillButtonStyle(minHeight: 32, horizontalPadding: 16))
            .keyboardShortcut("q")
        }
        .padding(9)
        .background(BentoPalette.wellBackground, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(BentoPalette.wellStroke, lineWidth: 1)
        )
    }
}

private struct MainWindowChromeConfigurator: NSViewRepresentable {
    func makeNSView(context: Context) -> ChromeHookView { ChromeHookView() }

    func updateNSView(_ nsView: ChromeHookView, context: Context) {
        nsView.configureIfNeeded()
    }

    final class ChromeHookView: NSView {
        override func viewDidMoveToWindow() {
            super.viewDidMoveToWindow()
            configureIfNeeded()
        }

        func configureIfNeeded() {
            guard let window else { return }
            if window.titleVisibility != .hidden { window.titleVisibility = .hidden }
            if !window.titlebarAppearsTransparent { window.titlebarAppearsTransparent = true }
            if window.titlebarSeparatorStyle != .none { window.titlebarSeparatorStyle = .none }
            if window.toolbar == nil {
                window.toolbar = NSToolbar(identifier: "UnplugCueMainToolbar")
            }
            if window.toolbarStyle != .unified { window.toolbarStyle = .unified }
            if !window.isMovableByWindowBackground { window.isMovableByWindowBackground = true }
        }
    }
}

private enum DriveSidebarGroup: CaseIterable {
    case connected
    case safelyUnmounted
    case disconnected

    var title: String {
        switch self {
        case .connected: L10n.text("Connected")
        case .safelyUnmounted: L10n.text("Safely unmounted")
        case .disconnected: L10n.text("Disconnected")
        }
    }

    static func group(for state: AppModel.State) -> DriveSidebarGroup {
        switch state {
        case .countdown, .safeToDisconnect, .alreadyUnmounted: .safelyUnmounted
        case .notConnected: .disconnected
        case .ready, .checking, .busy, .unmounting, .failed: .connected
        }
    }
}

extension HelpAndMoreTab: Identifiable {
    var id: String { rawValue }
}

private struct RailScrollMetrics: Equatable {
    var minY: CGFloat = 0
    var height: CGFloat = 0
}

private struct RailScrollMetricsKey: PreferenceKey {
    static let defaultValue = RailScrollMetrics()
    static func reduce(value: inout RailScrollMetrics, nextValue: () -> RailScrollMetrics) {
        value = nextValue()
    }
}

private struct LeftDriveRailView: View {
    @ObservedObject var model: AppModel
    @Environment(\.colorScheme) private var colorScheme
    let selectedDiskID: String?
    let onSelectDisk: (String) -> Void
    let onOpenHelp: () -> Void
    let onOpenSettings: () -> Void

    @State private var viewportHeight: CGFloat = 0
    @State private var scrollMetrics = RailScrollMetrics()

    private var canScrollUp: Bool {
        scrollMetrics.minY < -4
    }

    private var canScrollDown: Bool {
        (scrollMetrics.minY + scrollMetrics.height) > viewportHeight + 4
    }

    private var nonEmptyGroups: [(group: DriveSidebarGroup, disks: [ExternalDisk])] {
        DriveSidebarGroup.allCases.compactMap { group in
            let matching = model.disks.filter { DriveSidebarGroup.group(for: model.state(for: $0)) == group }
            return matching.isEmpty ? nil : (group, matching)
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            // Ultra-clean top headroom below macOS window controls (Scheme B)
            Spacer().frame(height: 28)

            if model.disks.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    Text(L10n.text("Connected"))
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(Color.white.opacity(0.50))
                        .padding(.horizontal, 4)
                    Text(L10n.text("No external drives found"))
                        .font(.system(size: 12))
                        .foregroundStyle(Color.white.opacity(0.65))
                        .padding(12)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                }
                Spacer(minLength: 0)
            } else {
                ScrollView(.vertical) {
                    VStack(alignment: .leading, spacing: 12) {
                        ForEach(nonEmptyGroups, id: \.group) { entry in
                            VStack(alignment: .leading, spacing: 6) {
                                HStack {
                                    Text(entry.group.title)
                                        .font(.system(size: 11, weight: .medium))
                                        .foregroundStyle(Color.white.opacity(0.52))
                                    Spacer()
                                    Text(String(entry.disks.count))
                                        .font(.system(size: 11))
                                        .monospacedDigit()
                                        .foregroundStyle(Color.white.opacity(0.40))
                                }
                                .padding(.horizontal, 4)

                                VStack(spacing: 6) {
                                    ForEach(entry.disks) { disk in
                                        railItem(for: disk)
                                    }
                                }
                            }
                        }
                    }
                    .padding(.bottom, 12)
                    .background(
                        GeometryReader { proxy in
                            let frame = proxy.frame(in: .named("railScrollArea"))
                            Color.clear.preference(
                                key: RailScrollMetricsKey.self,
                                value: RailScrollMetrics(minY: frame.minY, height: frame.height)
                            )
                        }
                    )
                }
                .coordinateSpace(name: "railScrollArea")
                .scrollIndicators(.automatic)
                .onPreferenceChange(RailScrollMetricsKey.self) { scrollMetrics = $0 }
                .background(
                    GeometryReader { proxy in
                        Color.clear
                            .onAppear { viewportHeight = proxy.size.height }
                            .onChange(of: proxy.size.height) { _, newHeight in viewportHeight = newHeight }
                    }
                )
                .mask(fadeMask)
            }

            // Pinned 50pt Bottom Tray: Slim Help & More Pill (32pt) + Settings Circle (32x32)
            bottomActionTray
        }
        .padding(.top, 18)
        .padding(.horizontal, 20)
        .padding(.bottom, 28)
        .frame(width: 234)
        .frame(maxHeight: .infinity)
        .background(BentoPalette.railGradient(for: colorScheme))
        .overlay(alignment: .trailing) {
            Rectangle()
                .fill(BentoPalette.railDivider)
                .frame(width: 1)
        }
    }

    private var bottomActionTray: some View {
        HStack(spacing: 8) {
            Button(action: onOpenHelp) {
                HStack(spacing: 6) {
                    Image(systemName: "questionmark.circle")
                        .font(.system(size: 13.5, weight: .medium))
                        .foregroundStyle(Color(red: 0.953, green: 0.482, blue: 0.322))
                    Text(L10n.text("Help & More"))
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(Color.white.opacity(0.94))
                        .lineLimit(1)
                }
                .padding(.horizontal, 10)
                .frame(maxWidth: .infinity)
                .frame(height: 32)
                .background(Color.white.opacity(0.10), in: Capsule())
                .overlay(
                    Capsule()
                        .stroke(Color.white.opacity(0.11), lineWidth: 0.75)
                )
                .contentShape(Capsule())
            }
            .buttonStyle(.plain)

            Button(action: onOpenSettings) {
                Image(systemName: "gearshape")
                    .font(.system(size: 13.5, weight: .medium))
                    .foregroundStyle(Color.white.opacity(0.92))
                    .frame(width: 32, height: 32)
                    .background(Color.white.opacity(0.11), in: Circle())
                    .overlay(
                        Circle()
                            .stroke(Color.white.opacity(0.14), lineWidth: 0.75)
                    )
                    .contentShape(Circle())
            }
            .buttonStyle(.plain)
            .help(L10n.text("Settings"))
            .accessibilityLabel(L10n.text("Settings"))
        }
        .padding(9)
        .frame(maxWidth: .infinity)
        .frame(height: 50)
        .background(
            ZStack {
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(Color.white.opacity(0.08))
                RadialGradient(
                    colors: [BentoPalette.coralTop.opacity(0.32), .clear],
                    center: .bottomTrailing,
                    startRadius: 2,
                    endRadius: 115
                )
                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            }
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(BentoPalette.railDivider, lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.22), radius: 10, x: 0, y: 5)
    }

    private var fadeMask: LinearGradient {
        let topColor: Color = canScrollUp ? .clear : .black
        let bottomColor: Color = canScrollDown ? .clear : .black
        return LinearGradient(
            stops: [
                .init(color: topColor, location: 0.0),
                .init(color: .black, location: canScrollUp ? 0.10 : 0.0),
                .init(color: .black, location: canScrollDown ? 0.78 : 1.0),
                .init(color: bottomColor, location: 1.0)
            ],
            startPoint: .top,
            endPoint: .bottom
        )
    }

    private func railItem(for disk: ExternalDisk) -> some View {
        let isSelected = disk.id == selectedDiskID
        let state = model.state(for: disk)
        return Button {
            onSelectDisk(disk.id)
        } label: {
            HStack(spacing: 10) {
                ZStack {
                    Circle()
                        .fill(isSelected ? Color.white : Color.white.opacity(0.12))
                        .frame(width: 32, height: 32)
                        .shadow(color: isSelected ? Color.black.opacity(0.16) : .clear, radius: 4, x: 0, y: 2)
                    Image(systemName: railSymbol(for: state))
                        .font(.system(size: 13.5, weight: .semibold))
                        .foregroundStyle(isSelected ? BentoPalette.coralBottom : Color.white.opacity(0.84))
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(disk.name)
                        .font(.system(size: 12.5, weight: .semibold))
                        .foregroundStyle(Color.white)
                        .lineLimit(1)
                    HStack(spacing: 5) {
                        Circle()
                            .fill(railDotColor(for: state))
                            .frame(width: 6, height: 6)
                        Text(railStatusText(for: state))
                            .font(.system(size: 11.5))
                            .foregroundStyle(Color.white.opacity(0.68))
                            .lineLimit(1)
                            .minimumScaleFactor(0.85)
                    }
                }
                Spacer(minLength: 0)
            }
            .padding(.leading, 9)
            .padding(.trailing, 10)
            .padding(.vertical, 9)
            .background(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(isSelected ? Color.white.opacity(0.16) : Color.white.opacity(0.0))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .stroke(isSelected ? Color.white.opacity(0.18) : Color.clear, lineWidth: 0.75)
            )
            .contentShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    private func railSymbol(for state: AppModel.State) -> String {
        switch state {
        case .checking, .unmounting: "arrow.triangle.2.circlepath"
        case .countdown: "timer"
        case .safeToDisconnect, .alreadyUnmounted: "checkmark.circle"
        case .notConnected: "externaldrive.badge.xmark"
        case .busy, .failed: "exclamationmark.circle"
        case .ready: "externaldrive"
        }
    }

    private func railDotColor(for state: AppModel.State) -> Color {
        switch state {
        case .countdown, .busy, .failed: BentoPalette.coralTop
        case .safeToDisconnect, .alreadyUnmounted: BentoPalette.safeDot
        default: Color.white.opacity(0.45)
        }
    }

    private func railStatusText(for state: AppModel.State) -> String {
        switch state {
        case .ready: L10n.text("Mounted")
        case .checking: L10n.text("Checking or unmounting")
        case .unmounting: L10n.text("Unmounting the whole drive normally")
        case .busy(_, _, let failure): failure == nil ? L10n.text("Open-file check results") : L10n.text("macOS did not complete the unmount")
        case .countdown(let seconds): "\(seconds)s"
        case .safeToDisconnect: L10n.text("Safely unmounted")
        case .notConnected: L10n.text("Disconnected")
        case .alreadyUnmounted: L10n.text("Already unmounted")
        case .failed: L10n.text("Check incomplete")
        }
    }
}

private struct DriveDetailCardView: View {
    let disk: ExternalDisk
    @ObservedObject var model: AppModel
    @Environment(\.colorScheme) private var colorScheme
    let onCheckOccupants: () -> Void
    let onOpenOccupancySheet: () -> Void
    let onRequestUnmount: () -> Void

    @State private var showVolumesPopover = false

    private var state: AppModel.State { model.state(for: disk) }
    private var active: Bool {
        switch state { case .checking, .unmounting, .countdown: true; default: false }
    }
    private var canOperate: Bool {
        guard !model.isRefreshing, !model.isPerformingOperation, disk.safetyIssue == nil, !active else { return false }
        return switch state { case .ready, .busy, .failed: disk.isMounted; default: false }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Fixed-height Header Row (#14 and #16 unified at 50pt)
            HStack(spacing: 12) {
                BentoIconWell(outerSize: 50, innerSize: 40) {
                    Image(systemName: statusSymbol)
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(statusColor)
                }
                VStack(alignment: .leading, spacing: 3) {
                    Text(disk.name)
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(BentoPalette.inkPrimary)
                        .lineLimit(1)
                    Text(statusTitle)
                        .font(.system(size: 12.5, weight: .medium))
                        .foregroundStyle(statusTextColor)
                        .lineLimit(1)
                }
                Spacer(minLength: 8)
                topRightStatusCapsule
            }
            .frame(minHeight: 50)

            Spacer().frame(height: 15)

            // Uniform 10pt bento grid across minHeight 62 rows
            VStack(alignment: .leading, spacing: 10) {
                // 4-up Hardware Spec Sub-Tiles
                HStack(spacing: 10) {
                    specTile(label: L10n.text("Capacity"),
                             value: ByteCountFormatter.string(fromByteCount: disk.size, countStyle: .decimal),
                             monospaced: false)
                    specTile(label: L10n.text("Media"), value: disk.mediaType, monospaced: false)
                    specTile(label: L10n.text("Bus"), value: disk.connection, monospaced: false)
                    specTile(label: L10n.text("Device"), value: disk.wholeDisk, monospaced: true)
                }

                // Slot #3: Flexible minHeight 62 guidance / safety / Occupancy Summary Banner
                slotThreeView

                // Slot #4: Volumes Disclosure Popover + 60s Reminder Toggle (equal stretched height >= 62)
                HStack(spacing: 10) {
                    Button {
                        showVolumesPopover.toggle()
                    } label: {
                        HStack {
                            Text(L10n.text("Volumes on this drive: %@", String(describing: disk.volumes.count)))
                                .font(.system(size: 12.5, weight: .medium))
                                .foregroundStyle(BentoPalette.inkPrimary)
                                .lineLimit(2)
                            Spacer(minLength: 6)
                            Image(systemName: "chevron.down")
                                .font(.system(size: 11, weight: .semibold))
                                .foregroundStyle(BentoPalette.inkSecondary)
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 10)
                        .frame(width: 200, alignment: .leading)
                        .frame(minHeight: 62, maxHeight: .infinity, alignment: .leading)
                        .background(BentoPalette.cardWhite, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .stroke(BentoPalette.cardBorder, lineWidth: 0.75)
                        )
                        .shadow(color: Color.black.opacity(colorScheme == .dark ? 0.20 : 0.03), radius: 6, x: 0, y: 2)
                    }
                    .buttonStyle(.plain)
                    .popover(isPresented: $showVolumesPopover, arrowEdge: .bottom) {
                        volumesPopoverContent
                    }

                    HStack(spacing: 10) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(L10n.text("Remind me %@ seconds after unmounting", String(model.reminderDelaySeconds)))
                                .font(.system(size: 12.5, weight: .medium))
                                .foregroundStyle(BentoPalette.inkPrimary)
                                .fixedSize(horizontal: false, vertical: true)
                            Text(L10n.text("Power-off reminder only, not spindle detection"))
                                .font(.system(size: 11))
                                .foregroundStyle(BentoPalette.inkMuted)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        Spacer(minLength: 4)
                        Toggle("", isOn: Binding(
                            get: { model.waitsBeforeReminder(for: disk) },
                            set: { model.setWaitsBeforeReminder($0, for: disk) }
                        ))
                        .labelsHidden()
                        .toggleStyle(BentoSwitchToggleStyle())
                        .disabled(active || model.isPerformingOperation || !model.canEditReminderSettings)
                        .accessibilityLabel(L10n.text("Remind me %@ seconds after unmounting", String(model.reminderDelaySeconds)))
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .frame(maxWidth: .infinity, minHeight: 62, maxHeight: .infinity, alignment: .leading)
                    .background(BentoPalette.cardWhite, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .stroke(BentoPalette.cardBorder, lineWidth: 0.75)
                    )
                    .shadow(color: Color.black.opacity(colorScheme == .dark ? 0.20 : 0.03), radius: 6, x: 0, y: 2)
                }
                .fixedSize(horizontal: false, vertical: true)
            }

            Divider()
                .overlay(BentoPalette.subtleDivider)
                .padding(.vertical, 16)

            // Card Bottom Action Row
            HStack(spacing: 10) {
                Button(action: onCheckOccupants) {
                    Text(isBusy ? L10n.text("Check open files again") : L10n.text("Check open files"))
                }
                .buttonStyle(WhitePillButtonStyle(minHeight: 38, horizontalPadding: 18))
                .disabled(!canOperate)

                Spacer(minLength: 8)

                Button(action: onRequestUnmount) {
                    HStack(spacing: 6) {
                        Image(systemName: "eject.fill")
                            .font(.system(size: 11.5, weight: .semibold))
                        Text(L10n.text("Safely unmount drive"))
                    }
                }
                .buttonStyle(CoralPillButtonStyle(minHeight: 38, horizontalPadding: 20))
                .disabled(!canOperate)
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .topLeading)
        .background(cardWellBackground)
    }

    private var isBusy: Bool {
        if case .busy = state { return true }
        return false
    }

    private var cardWellBackground: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(BentoPalette.wellBackground)
            if case .countdown = state {
                RadialGradient(colors: [BentoPalette.coralTop.opacity(0.20), .clear],
                               center: .topTrailing, startRadius: 12, endRadius: 280)
                    .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
            } else if state == .safeToDisconnect || state == .alreadyUnmounted {
                RadialGradient(colors: [BentoPalette.safeGreen.opacity(0.14), .clear],
                               center: .topTrailing, startRadius: 12, endRadius: 280)
                    .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
            }
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(cardWellBorderColor, lineWidth: 1)
        }
    }

    private var cardWellBorderColor: Color {
        switch state {
        case .countdown: BentoPalette.coralTop.opacity(0.28)
        case .safeToDisconnect, .alreadyUnmounted: BentoPalette.safeGreen.opacity(0.24)
        default: BentoPalette.wellStroke
        }
    }

    @ViewBuilder
    private var topRightStatusCapsule: some View {
        switch state {
        case .countdown(let seconds):
            HStack(spacing: 10) {
                CompactProgressRing(seconds: seconds, totalSeconds: model.reminderDelaySeconds)
                VStack(alignment: .leading, spacing: 1) {
                    HStack(alignment: .firstTextBaseline, spacing: 5) {
                        Text("\(seconds)s")
                            .font(.system(size: 13.5, weight: .bold))
                            .monospacedDigit()
                            .foregroundStyle(BentoPalette.coralText)
                        Text(L10n.text("Buffer active"))
                            .font(.system(size: 11.5, weight: .medium))
                            .foregroundStyle(BentoPalette.inkSecondary)
                    }
                    Text(disk.wholeDisk)
                        .font(.system(size: 11, design: .monospaced))
                        .foregroundStyle(BentoPalette.inkMuted)
                }
            }
            .padding(.horizontal, 12)
            .frame(height: 50)
            .background(BentoPalette.cardWhite, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(BentoPalette.cardBorder, lineWidth: 0.75)
            )
            .shadow(color: Color.black.opacity(colorScheme == .dark ? 0.22 : 0.04), radius: 6, x: 0, y: 2)

        case .safeToDisconnect, .alreadyUnmounted:
            HStack(spacing: 10) {
                ZStack {
                    Circle()
                        .fill(BentoPalette.safeDot.opacity(0.20))
                        .frame(width: 30, height: 30)
                    Image(systemName: "checkmark")
                        .font(.system(size: 13.5, weight: .bold))
                        .foregroundStyle(BentoPalette.safeDot)
                }
                VStack(alignment: .leading, spacing: 1) {
                    Text(state == .safeToDisconnect ? L10n.text("Safe to unplug") : L10n.text("Already unmounted"))
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(Color.white)
                    Text(disk.wholeDisk)
                        .font(.system(size: 11, design: .monospaced))
                        .foregroundStyle(Color.white.opacity(0.60))
                }
            }
            .padding(.horizontal, 14)
            .frame(height: 50)
            .background(BentoPalette.safeCapsuleGradient(for: colorScheme), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(BentoPalette.safeCapsuleBorder, lineWidth: 1)
            )
            .shadow(color: Color.black.opacity(colorScheme == .dark ? 0.28 : 0.14), radius: 8, x: 0, y: 4)

        case .busy(let occupants, _, let failure):
            Button(action: onOpenOccupancySheet) {
                HStack(spacing: 8) {
                    Circle().fill(BentoPalette.coralTint).frame(width: 8, height: 8)
                    VStack(alignment: .leading, spacing: 1) {
                        Text(failure != nil ? L10n.text("Incomplete")
                             : (occupants.isEmpty ? L10n.text("Open-file check results")
                                : L10n.text("%@ items open", String(occupants.count))))
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(BentoPalette.coralText)
                        Text(disk.wholeDisk)
                            .font(.system(size: 11, design: .monospaced))
                            .foregroundStyle(BentoPalette.inkMuted)
                    }
                }
                .padding(.horizontal, 14)
                .frame(height: 50)
                .background(BentoPalette.cardWhite, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(BentoPalette.coralTop.opacity(colorScheme == .dark ? 0.45 : 0.35), lineWidth: 1)
                )
            }
            .buttonStyle(.plain)

        case .checking, .unmounting:
            HStack(spacing: 8) {
                ProgressView().controlSize(.small)
                VStack(alignment: .leading, spacing: 1) {
                    Text(L10n.text("In progress"))
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(BentoPalette.inkPrimary)
                    Text(disk.wholeDisk)
                        .font(.system(size: 11, design: .monospaced))
                        .foregroundStyle(BentoPalette.inkMuted)
                }
            }
            .padding(.horizontal, 14)
            .frame(height: 50)
            .background(BentoPalette.cardWhite, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(BentoPalette.cardBorder, lineWidth: 0.75)
            )

        default:
            HStack(spacing: 8) {
                Circle()
                    .fill(state == .failed("") || isFailed ? BentoPalette.coralTint : Color(red: 0.56, green: 0.59, blue: 0.64))
                    .frame(width: 8, height: 8)
                VStack(alignment: .leading, spacing: 1) {
                    Text(capsuleDefaultLabel)
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(BentoPalette.inkPrimary)
                    Text(disk.wholeDisk)
                        .font(.system(size: 11, design: .monospaced))
                        .foregroundStyle(BentoPalette.inkMuted)
                }
            }
            .padding(.horizontal, 14)
            .frame(height: 50)
            .background(BentoPalette.cardWhite, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(BentoPalette.cardBorder, lineWidth: 0.75)
            )
            .shadow(color: Color.black.opacity(colorScheme == .dark ? 0.20 : 0.03), radius: 5, x: 0, y: 2)
        }
    }

    private var isFailed: Bool {
        if case .failed = state { return true }
        return false
    }

    private var capsuleDefaultLabel: String {
        switch state {
        case .notConnected: L10n.text("Disconnected")
        case .failed: L10n.text("Incomplete")
        default: L10n.text("Ready")
        }
    }

    private func specTile(label: String, value: String, monospaced: Bool) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label)
                .font(.system(size: 11.5))
                .foregroundStyle(BentoPalette.inkMuted)
                .lineLimit(1)
            Text(value)
                .font(monospaced ? .system(size: 14, weight: .semibold, design: .monospaced)
                                 : .system(size: 14, weight: .semibold))
                .monospacedDigit()
                .foregroundStyle(BentoPalette.inkPrimary)
                .lineLimit(1)
                .minimumScaleFactor(0.9)
                .textSelection(.enabled)
        }
        .padding(.horizontal, 13)
        .padding(.vertical, 10)
        .frame(maxWidth: .infinity, minHeight: 62, alignment: .leading)
        .background(BentoPalette.cardWhite, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(BentoPalette.cardBorder, lineWidth: 0.75)
        )
        .shadow(color: Color.black.opacity(colorScheme == .dark ? 0.20 : 0.03), radius: 6, x: 0, y: 2)
    }

    @ViewBuilder
    private var slotThreeView: some View {
        if let issue = disk.safetyIssue {
            HStack(spacing: 10) {
                Image(systemName: "lock.shield.fill")
                    .font(.system(size: 16))
                    .foregroundStyle(BentoPalette.alertRed)
                VStack(alignment: .leading, spacing: 2) {
                    Text(L10n.text("Safety warning"))
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(BentoPalette.alertRed)
                    Text(issue)
                        .font(.system(size: 12))
                        .foregroundStyle(BentoPalette.inkPrimary)
                        .fixedSize(horizontal: false, vertical: true)
                        .textSelection(.enabled)
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 11)
            .frame(maxWidth: .infinity, minHeight: 62, alignment: .leading)
            .background(BentoPalette.safetyBannerBackground, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(BentoPalette.alertRed.opacity(0.32), lineWidth: 1)
            )
        } else if case .busy(let occupants, _, let failure) = state {
            occupancySummaryBanner(occupants: occupants, failure: failure)
        } else {
            Text(statusDetail)
                .font(.system(size: 12.5))
                .foregroundStyle(BentoPalette.inkSecondary)
                .fixedSize(horizontal: false, vertical: true)
                .textSelection(.enabled)
                .padding(.horizontal, 14)
                .padding(.vertical, 11)
                .frame(maxWidth: .infinity, minHeight: 62, alignment: .leading)
                .background(BentoPalette.cardWhite, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(BentoPalette.cardBorder, lineWidth: 0.75)
                )
                .shadow(color: Color.black.opacity(colorScheme == .dark ? 0.20 : 0.03), radius: 6, x: 0, y: 2)
        }
    }

    private func occupancySummaryBanner(occupants: [DiskOccupant], failure: String?) -> some View {
        let appCount = occupants.filter { !$0.isExpectedSystemService }.count
        let serviceCount = occupants.filter(\.isExpectedSystemService).count

        let headline: String = {
            if failure != nil {
                return L10n.text("macOS did not complete the unmount")
            }
            if occupants.isEmpty {
                return L10n.text("Open-file check complete: no processes found")
            }
            if appCount > 0 && serviceCount > 0 {
                return L10n.text("%@ apps & %@ services are using this drive", String(appCount), String(serviceCount))
            }
            return L10n.text("%@ items are using this drive", String(occupants.count))
        }()

        return Button(action: onOpenOccupancySheet) {
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(BentoPalette.coralGradient)
                        .frame(width: 32, height: 32)
                    Image(systemName: occupants.isEmpty && failure == nil ? "info.circle.fill" : "exclamationmark.triangle.fill")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(Color.white)
                }
                Text(headline)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Color.white)
                    .lineLimit(1)
                    .minimumScaleFactor(0.88)
                Spacer(minLength: 8)
                Text(L10n.text("View details"))
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(BentoPalette.spotlightActionInk)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 16)
                    .frame(height: 32)
                    .background(BentoPalette.spotlightActionFill, in: Capsule())
                    .shadow(color: Color.black.opacity(0.14), radius: 5, x: 0, y: 2)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 11)
            .frame(maxWidth: .infinity, minHeight: 62, alignment: .leading)
            .background(
                ZStack {
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(BentoPalette.spotlightDarkGradient(for: colorScheme))
                    RadialGradient(colors: [BentoPalette.coralTop.opacity(colorScheme == .dark ? 0.36 : 0.28), .clear],
                                   center: .topLeading, startRadius: 8, endRadius: 220)
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(BentoPalette.spotlightBorder, lineWidth: 1)
                }
            )
        }
        .buttonStyle(.plain)
    }

    private var volumesPopoverContent: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(L10n.text("Volumes on this drive: %@", String(describing: disk.volumes.count)))
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(BentoPalette.inkPrimary)
            Divider()
            VStack(alignment: .leading, spacing: 10) {
                ForEach(disk.volumes) { volume in
                    VStack(alignment: .leading, spacing: 2) {
                        HStack {
                            Text(volume.name)
                                .font(.system(size: 12.5, weight: .medium))
                            Spacer(minLength: 12)
                            Text(volume.device)
                                .font(.system(size: 11.5, design: .monospaced))
                                .foregroundStyle(BentoPalette.inkSecondary)
                        }
                        Text(volume.mountPoint ?? L10n.text("Not mounted"))
                            .font(.system(size: 11.5))
                            .foregroundStyle(BentoPalette.inkSecondary)
                            .textSelection(.enabled)
                    }
                }
            }
        }
        .padding(16)
        .frame(width: 300)
    }

    private var statusTitle: String {
        switch state {
        case .ready: L10n.text("Mounted")
        case .checking: L10n.text("Checking the device and open files")
        case .busy(_, _, let failure): failure == nil ? L10n.text("Open-file check results") : L10n.text("macOS did not complete the unmount")
        case .unmounting: L10n.text("Unmounting the whole drive normally")
        case .countdown: L10n.text("Unmounted; reminder countdown running")
        case .safeToDisconnect: L10n.text("Safely unmounted")
        case .notConnected: L10n.text("Drive disconnected")
        case .alreadyUnmounted: L10n.text("Drive already unmounted")
        case .failed: L10n.text("Check incomplete")
        }
    }

    private var statusDetail: String {
        switch state {
        case .ready: L10n.text("The UUID and whole-drive scope are checked again before unmounting. Open files are advisory; macOS decides whether unmounting is allowed.")
        case .checking, .unmounting: L10n.text("Do not unplug the cable or turn off the enclosure yet.")
        case .busy(_, _, let failure): failure.map { L10n.text("Checked again after unmounting failed: %@", String(describing: $0)) }
            ?? L10n.text("These files were open at the time of the check. The listed processes may not prevent unmounting.")
        case .countdown:
            L10n.text("All related volumes are confirmed unmounted. The %@-second delay is a reminder buffer, not detection of a stopped spindle.",
                      String(model.reminderDelaySeconds))
        case .safeToDisconnect: model.waitsBeforeReminder(for: disk) ? L10n.text("You can turn off the drive enclosure or unplug its cable.") : L10n.text("You can unplug the cable.")
        case .notConnected: L10n.text("The device record is kept for this session. Reconnected drives are discovered automatically.")
        case .alreadyUnmounted: L10n.text("The drive was already unmounted before this operation. No countdown will start.")
        case .failed(let message): message
        }
    }

    private var statusSymbol: String {
        switch state {
        case .checking, .unmounting: "arrow.triangle.2.circlepath"
        case .countdown: "timer"
        case .safeToDisconnect, .alreadyUnmounted: "checkmark.circle.fill"
        case .notConnected: "externaldrive.badge.xmark"
        case .busy(_, _, let failure): failure == nil ? "info.circle" : "exclamationmark.triangle"
        case .failed: "exclamationmark.triangle"
        case .ready: "externaldrive.fill"
        }
    }

    private var statusColor: Color {
        switch state {
        case .safeToDisconnect, .alreadyUnmounted: BentoPalette.safeGreen
        case .busy, .failed, .countdown: BentoPalette.coralTint
        default: BentoPalette.inkSecondary
        }
    }

    private var statusTextColor: Color {
        switch state {
        case .safeToDisconnect, .alreadyUnmounted: BentoPalette.safeGreen
        case .busy, .failed, .countdown: BentoPalette.coralText
        default: BentoPalette.inkSecondary
        }
    }
}

struct MenuBarView: View {
    @ObservedObject var model: AppModel
    @Environment(\.openWindow) private var openWindow
    @Environment(\.colorScheme) private var colorScheme
    @State private var isMoreExpanded = false

    private var versionString: String {
        let info = Bundle.main.infoDictionary ?? [:]
        if Bundle.main.bundleIdentifier == "com.randymu.UnplugCue",
           let version = info["CFBundleShortVersionString"] as? String {
            return version
        }
        return "2.2.0"
    }

    private var drivesCountText: String {
        switch model.disks.count {
        case 0: L10n.text("0 external drives")
        case 1: L10n.text("1 external drive")
        default: L10n.text("%@ external drives", String(model.disks.count))
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 10) {
                Image(nsImage: model.dockIconImage)
                    .resizable()
                    .interpolation(.high)
                    .frame(width: 32, height: 32)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 1) {
                    Text("UnplugCue")
                        .font(.system(size: 13.5, weight: .semibold))
                        .foregroundStyle(BentoPalette.inkPrimary)
                    Text(drivesCountText)
                        .font(.system(size: 11.5))
                        .foregroundStyle(BentoPalette.inkSecondary)
                }
                Spacer()
                Text("v\(versionString)")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(BentoPalette.inkSecondary)
                    .padding(.horizontal, 9)
                    .padding(.vertical, 4)
                    .background(BentoPalette.wellBackground, in: Capsule())
            }

            // Compact Drives Status Well
            VStack(alignment: .leading, spacing: 6) {
                if model.disks.isEmpty {
                    Text(L10n.text("No external drives found"))
                        .font(.system(size: 12))
                        .foregroundStyle(BentoPalette.inkSecondary)
                        .padding(10)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(BentoPalette.cardWhite, in: RoundedRectangle(cornerRadius: 13, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 13, style: .continuous).stroke(BentoPalette.cardBorder, lineWidth: 0.75))
                } else {
                    ScrollView(.vertical) {
                        VStack(spacing: 6) {
                            ForEach(model.disks) { disk in
                                let st = model.state(for: disk)
                                HStack {
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(disk.name)
                                            .font(.system(size: 12.5, weight: .semibold))
                                            .foregroundStyle(BentoPalette.inkPrimary)
                                            .lineLimit(1)
                                        Text(compactStatus(st))
                                            .font(.system(size: 11.5))
                                            .foregroundStyle(compactColor(st))
                                            .lineLimit(1)
                                    }
                                    Spacer(minLength: 8)
                                    Circle()
                                        .fill(compactDot(st))
                                        .frame(width: 8, height: 8)
                                }
                                .padding(.horizontal, 12)
                                .padding(.vertical, 8)
                                .background(BentoPalette.cardWhite, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                                .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(BentoPalette.cardBorder, lineWidth: 0.75))
                            }
                        }
                    }
                    .frame(maxHeight: 165)
                }
            }
            .padding(8)
            .background(BentoPalette.wellBackground, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(BentoPalette.wellStroke, lineWidth: 0.75))

            Button {
                openWindow(id: "main")
                NSApp.activate(ignoringOtherApps: true)
            } label: {
                Text(L10n.text("Open main window"))
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(CoralPillButtonStyle(minHeight: 32, horizontalPadding: 16))

            // Simplified Bottom Tray: Expandable "More" + Always-visible "Quit"
            VStack(alignment: .leading, spacing: 6) {
                Button {
                    withAnimation(.easeOut(duration: 0.16)) { isMoreExpanded.toggle() }
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "ellipsis")
                            .font(.system(size: 12, weight: .semibold))
                        Text(L10n.text("More"))
                            .font(.system(size: 12.5, weight: .medium))
                        Spacer()
                        Text(L10n.text("%@ items", "5"))
                            .font(.system(size: 11.5))
                            .foregroundStyle(BentoPalette.inkMuted)
                        Image(systemName: "chevron.down")
                            .font(.system(size: 10.5, weight: .semibold))
                            .foregroundStyle(BentoPalette.inkMuted)
                            .rotationEffect(.degrees(isMoreExpanded ? 180 : 0))
                    }
                    .foregroundStyle(BentoPalette.inkPrimary)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 7)
                    .background(isMoreExpanded ? BentoPalette.cardWhite : Color.clear,
                                in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
                .buttonStyle(.plain)

                if isMoreExpanded {
                    VStack(alignment: .leading, spacing: 2) {
                        menuRowButton(L10n.text("About UnplugCue")) { AppIdentity.showAbout() }
                        menuRowButton(L10n.text("User guide")) { AppDocuments.showHelp() }
                        menuRowButton(L10n.text("View license")) { AppDocuments.showLicense() }
                        Divider().overlay(BentoPalette.subtleDivider).padding(.vertical, 2)
                        menuRowButton(L10n.text("Refresh drives")) { Task { await model.refreshAll() } }
                            .disabled(model.isRefreshing || model.isPerformingOperation)
                        menuRowButton(L10n.text("Export read-only device diagnostics")) { model.exportDiagnostics() }
                            .disabled(model.isRefreshing || model.isPerformingOperation)
                    }
                    .padding(6)
                    .background(BentoPalette.cardWhite, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(BentoPalette.cardBorder, lineWidth: 0.75))
                }

                Divider().overlay(BentoPalette.subtleDivider)

                Button {
                    NSApplication.shared.terminate(nil)
                } label: {
                    HStack {
                        Text(L10n.text("Quit"))
                            .font(.system(size: 12.5, weight: .medium))
                            .foregroundStyle(BentoPalette.inkSecondary)
                        Spacer()
                        Text(verbatim: "⌘Q")
                            .font(.system(size: 11.5))
                            .foregroundStyle(BentoPalette.inkMuted)
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
            .padding(8)
            .background(BentoPalette.wellBackground, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(BentoPalette.wellStroke, lineWidth: 0.75))
        }
        .padding(14)
        .frame(width: 308)
        .background(BentoPalette.shellBackground)
        .environment(\.colorScheme, colorScheme)
    }

    private func menuRowButton(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 12))
                .foregroundStyle(BentoPalette.inkPrimary)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func compactStatus(_ state: AppModel.State) -> String {
        switch state {
        case .ready: L10n.text("Mounted")
        case .checking, .unmounting: L10n.text("Checking or unmounting")
        case .busy: L10n.text("View open-file check results")
        case .countdown(let seconds): L10n.text("Unmounted; reminder in %@ seconds", String(describing: seconds))
        case .safeToDisconnect: L10n.text("Ready to unplug or turn off")
        case .notConnected: L10n.text("Disconnected")
        case .alreadyUnmounted: L10n.text("Already unmounted")
        case .failed: L10n.text("Last check incomplete")
        }
    }

    private func compactColor(_ state: AppModel.State) -> Color {
        switch state {
        case .countdown, .busy, .failed: BentoPalette.coralText
        case .safeToDisconnect, .alreadyUnmounted: BentoPalette.safeGreen
        default: BentoPalette.inkSecondary
        }
    }

    private func compactDot(_ state: AppModel.State) -> Color {
        switch state {
        case .countdown, .busy, .failed: BentoPalette.coralTint
        case .safeToDisconnect, .alreadyUnmounted: BentoPalette.safeDot
        default: Color(red: 0.557, green: 0.573, blue: 0.612)
        }
    }
}
