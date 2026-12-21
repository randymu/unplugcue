// Copyright (c) 2026 randymu
// Licensed under the UnplugCue Free Use and Non-Sale License 1.0.
import SwiftUI

struct ConfirmUnmountSheetView: View {
    let disk: ExternalDisk
    let onCancel: () -> Void
    let onConfirm: () -> Void
    @Environment(\.colorScheme) private var colorScheme

    private var mountedVolumes: [DiskVolume] {
        disk.volumes.filter { $0.mountPoint != nil }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .top, spacing: 14) {
                BentoIconWell(outerSize: 50, innerSize: 40) {
                    Image(systemName: "eject.fill")
                        .font(.system(size: 16.5, weight: .semibold))
                        .foregroundStyle(BentoPalette.coralTint)
                }
                VStack(alignment: .leading, spacing: 4) {
                    Text(L10n.text("Safely unmount “%@”?", String(describing: disk.name)))
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(BentoPalette.inkPrimary)
                    Text(L10n.text("All mounted volumes on this physical drive will be unmounted normally."))
                        .font(.system(size: 12.5))
                        .foregroundStyle(BentoPalette.inkSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 0)
            }

            VStack(alignment: .leading, spacing: 10) {
                Text(L10n.text("Mounted volumes on this drive"))
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(BentoPalette.inkSecondary)

                VStack(alignment: .leading, spacing: 8) {
                    if mountedVolumes.isEmpty {
                        Text(L10n.text("No mounted volumes"))
                            .font(.system(size: 12.5))
                            .foregroundStyle(BentoPalette.inkSecondary)
                    } else {
                        ForEach(mountedVolumes) { volume in
                            HStack(spacing: 10) {
                                ZStack {
                                    Circle()
                                        .fill(BentoPalette.coralTop.opacity(0.12))
                                        .frame(width: 22, height: 22)
                                    Image(systemName: "externaldrive.fill")
                                        .font(.system(size: 10.5, weight: .semibold))
                                        .foregroundStyle(BentoPalette.coralText)
                                }
                                Text(volume.name)
                                    .font(.system(size: 12.5, weight: .medium))
                                    .foregroundStyle(BentoPalette.inkPrimary)
                                Spacer()
                                Text(volume.device)
                                    .font(.system(size: 12, design: .monospaced))
                                    .foregroundStyle(BentoPalette.inkSecondary)
                            }
                        }
                    }
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .frame(maxWidth: .infinity, minHeight: 38, alignment: .leading)
                .background(BentoPalette.cardWhite, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(BentoPalette.cardBorder, lineWidth: 0.75))

                Text(L10n.text("If macOS refuses, the operation stops and open files are checked again. Force mode is never used."))
                    .font(.system(size: 12))
                    .foregroundStyle(BentoPalette.inkSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 2)
            }
            .padding(14)
            .background(BentoPalette.wellBackground, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(BentoPalette.wellStroke, lineWidth: 0.75))

            HStack(spacing: 10) {
                Spacer()
                Button(L10n.text("Cancel"), role: .cancel, action: onCancel)
                    .buttonStyle(WhitePillButtonStyle(minHeight: 38, horizontalPadding: 20))
                    .keyboardShortcut(.cancelAction)
                Button(L10n.text("Unmount drive"), action: onConfirm)
                    .buttonStyle(CoralPillButtonStyle(minHeight: 38, horizontalPadding: 20))
                    .keyboardShortcut(.defaultAction)
            }
        }
        .padding(24)
        .frame(width: 540)
        .background(BentoPalette.shellBackground)
    }
}

struct OccupancySheetView: View {
    let disk: ExternalDisk
    @ObservedObject var model: AppModel
    @Environment(\.colorScheme) private var colorScheme
    let onClose: () -> Void

    private var state: AppModel.State { model.state(for: disk) }
    private var isChecking: Bool { state == .checking }
    private var busyPayload: (occupants: [DiskOccupant], warning: String?, failure: String?) {
        if case .busy(let occupants, let warning, let failure) = state {
            return (occupants, warning, failure)
        }
        return ([], nil, nil)
    }

    private var userOccupants: [DiskOccupant] {
        busyPayload.occupants.filter { !$0.isExpectedSystemService }
    }

    private var systemOccupants: [DiskOccupant] {
        busyPayload.occupants.filter(\.isExpectedSystemService)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .top, spacing: 12) {
                ZStack {
                    Circle()
                        .fill(BentoPalette.coralGradient)
                        .frame(width: 40, height: 40)
                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(Color.white)
                }
                VStack(alignment: .leading, spacing: 3) {
                    Text(L10n.text("Open-file results for %@", String(describing: disk.name)))
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(BentoPalette.inkPrimary)
                    Text(busyPayload.failure.map { L10n.text("Checked again after unmounting failed: %@", String(describing: $0)) }
                         ?? L10n.text("Quit occupying apps manually, then click Check open files again."))
                        .font(.system(size: 12))
                        .foregroundStyle(busyPayload.failure == nil ? BentoPalette.inkSecondary : BentoPalette.coralText)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 8)
                Button(action: onClose) {
                    Image(systemName: "xmark")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(BentoPalette.inkSecondary)
                        .frame(width: 32, height: 32)
                        .background(BentoPalette.cardWhite, in: Circle())
                        .overlay(Circle().stroke(BentoPalette.cardBorder, lineWidth: 0.75))
                        .shadow(color: Color.black.opacity(colorScheme == .dark ? 0.24 : 0.06), radius: 4, x: 0, y: 2)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(L10n.text("Close"))
            }

            // Single Scroll Region inside the Dark Spotlight Card
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text(L10n.text("Apps and background processes"))
                        .font(.system(size: 12.5, weight: .semibold))
                        .foregroundStyle(Color.white)
                    Spacer()
                    if isChecking {
                        ProgressView()
                            .controlSize(.small)
                            .tint(.white)
                    } else {
                        Text(L10n.text("%@ apps · %@ services", String(userOccupants.count), String(systemOccupants.count)))
                            .font(.system(size: 11.5, weight: .semibold))
                            .foregroundStyle(Color.white)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 4)
                            .background(BentoPalette.coralGradient, in: Capsule())
                    }
                }

                if let warning = busyPayload.warning {
                    Text(warning)
                        .font(.system(size: 12))
                        .foregroundStyle(Color(red: 1.0, green: 0.65, blue: 0.56))
                        .fixedSize(horizontal: false, vertical: true)
                        .textSelection(.enabled)
                }

                if busyPayload.occupants.isEmpty {
                    Text(L10n.text("No processes with open files were found. Brief activity or processes hidden by permissions may still exist."))
                        .font(.system(size: 12.5))
                        .foregroundStyle(Color.white.opacity(0.84))
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(14)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                } else {
                    ScrollView(.vertical) {
                        VStack(alignment: .leading, spacing: 10) {
                            ForEach(userOccupants) { occupant in
                                occupantRow(occupant, isSystem: false)
                            }
                            if !systemOccupants.isEmpty {
                                Divider().overlay(Color.white.opacity(0.12)).padding(.vertical, 2)
                                Text(L10n.text("macOS background services"))
                                    .font(.system(size: 11.5, weight: .medium))
                                    .foregroundStyle(Color.white.opacity(0.60))
                                ForEach(systemOccupants) { occupant in
                                    occupantRow(occupant, isSystem: true)
                                }
                            }
                        }
                        .padding(.trailing, 4)
                    }
                    .frame(maxHeight: 300)
                }
            }
            .padding(16)
            .background(spotlightBackground)

            HStack {
                Button(L10n.text("Close"), action: onClose)
                    .buttonStyle(WhitePillButtonStyle(minHeight: 38, horizontalPadding: 20))
                    .keyboardShortcut(.cancelAction)
                Spacer()
                Button(L10n.text("Check open files again")) {
                    Task { await model.checkOccupants(disk) }
                }
                .buttonStyle(CoralPillButtonStyle(minHeight: 38, horizontalPadding: 20))
                .disabled(model.isRefreshing || model.isPerformingOperation || !disk.isMounted || disk.safetyIssue != nil)
            }
        }
        .padding(24)
        .frame(width: 540)
        .background(BentoPalette.shellBackground)
    }

    private var spotlightBackground: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(BentoPalette.spotlightDarkGradient(for: colorScheme))
            RadialGradient(
                colors: [BentoPalette.coralTop.opacity(colorScheme == .dark ? 0.34 : 0.24), .clear],
                center: .topLeading,
                startRadius: 10,
                endRadius: 260
            )
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(BentoPalette.spotlightBorder, lineWidth: 1)
        }
    }

    private func occupantRow(_ occupant: DiskOccupant, isSystem: Bool) -> some View {
        HStack(alignment: .top, spacing: 10) {
            if !isSystem {
                RoundedRectangle(cornerRadius: 2, style: .continuous)
                    .fill(BentoPalette.coralTop)
                    .frame(width: 3.5)
                    .padding(.vertical, 2)
            }
            VStack(alignment: .leading, spacing: 4) {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text(occupant.displayName)
                        .font(.system(size: isSystem ? 12.5 : 13.5, weight: .semibold))
                        .foregroundStyle(Color.white.opacity(isSystem ? 0.88 : 1.0))
                    Text(occupant.kind.displayName)
                        .font(.system(size: 11))
                        .foregroundStyle(Color.white.opacity(0.80))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(Color.white.opacity(0.12), in: Capsule())
                    Spacer(minLength: 4)
                    Text(verbatim: "PID \(occupant.pid)")
                        .font(.system(size: 11.5, design: .monospaced))
                        .foregroundStyle(Color.white.opacity(0.55))
                }
                if occupant.command != occupant.displayName {
                    Text(L10n.text("Process: %@", String(describing: occupant.command)))
                        .font(.system(size: 11.5))
                        .foregroundStyle(Color.white.opacity(0.68))
                }
                if let note = occupant.note {
                    Text(note)
                        .font(.system(size: 11.5))
                        .foregroundStyle(Color.white.opacity(0.74))
                        .fixedSize(horizontal: false, vertical: true)
                }
                ForEach(Array(occupant.openPaths.prefix(4)), id: \.self) { path in
                    pathText(path)
                }
                if occupant.openPaths.count > 4 {
                    DisclosureGroup(L10n.text("More paths: %@", String(describing: occupant.openPaths.count - 4))) {
                        VStack(alignment: .leading, spacing: 3) {
                            ForEach(Array(occupant.openPaths.dropFirst(4)), id: \.self) { path in
                                pathText(path)
                            }
                        }
                        .padding(.top, 4)
                    }
                    .font(.system(size: 11.5))
                    .foregroundStyle(Color.white.opacity(0.80))
                    .tint(BentoPalette.coralTop)
                }
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(Color.white.opacity(isSystem ? 0.05 : 0.09), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(Color.white.opacity(isSystem ? 0.04 : 0.08), lineWidth: 0.75)
        )
    }

    private func pathText(_ path: String) -> some View {
        Text(path)
            .font(.system(size: 11, design: .monospaced))
            .foregroundStyle(Color.white.opacity(0.68))
            .fixedSize(horizontal: false, vertical: true)
            .textSelection(.enabled)
    }
}

enum HelpAndMoreTab: String, CaseIterable {
    case guide
    case license
    case about

    var title: String {
        switch self {
        case .guide: L10n.text("User Guide")
        case .license: L10n.text("License")
        case .about: L10n.text("About & Tools")
        }
    }
}

struct HelpAndMoreSheetView: View {
    @ObservedObject var model: AppModel
    @Environment(\.colorScheme) private var colorScheme
    @State var selectedTab: HelpAndMoreTab
    @State var isPlainGuide = false
    let onClose: () -> Void

    private var versionSummary: String {
        let info = Bundle.main.infoDictionary ?? [:]
        let version = info["CFBundleShortVersionString"] as? String ?? L10n.text("Development build")
        let build = info["CFBundleVersion"] as? String ?? "—"
        return "\(version) (\(build))"
    }

    private var lockedWellInnerMinHeight: CGFloat {
        L10n.language == .english ? 396 : 348
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 12) {
                Image(nsImage: model.dockIconImage)
                    .resizable()
                    .interpolation(.high)
                    .frame(width: 40, height: 40)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 2) {
                    Text(L10n.text("Help, License & About"))
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(BentoPalette.inkPrimary)
                    Text(L10n.text("Bundled offline docs · accessible anytime inside the app"))
                        .font(.system(size: 12))
                        .foregroundStyle(BentoPalette.inkSecondary)
                }
                Spacer()
                Button(action: onClose) {
                    Image(systemName: "xmark")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(BentoPalette.inkSecondary)
                        .frame(width: 32, height: 32)
                        .background(BentoPalette.cardWhite, in: Circle())
                        .overlay(Circle().stroke(BentoPalette.cardBorder, lineWidth: 0.75))
                        .shadow(color: Color.black.opacity(colorScheme == .dark ? 0.24 : 0.06), radius: 4, x: 0, y: 2)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(L10n.text("Close"))
            }

            // Segmented Tab Bar
            HStack(spacing: 4) {
                ForEach(HelpAndMoreTab.allCases, id: \.self) { tab in
                    Button {
                        withAnimation(.easeOut(duration: 0.16)) { selectedTab = tab }
                    } label: {
                        Text(tab.title)
                            .font(.system(size: 12.5, weight: selectedTab == tab ? .semibold : .medium))
                            .foregroundStyle(selectedTab == tab ? BentoPalette.inkPrimary : BentoPalette.inkSecondary)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 6.5)
                            .background(
                                selectedTab == tab ? BentoPalette.segmentedActivePill : Color.clear,
                                in: Capsule()
                            )
                            .shadow(color: selectedTab == tab ? Color.black.opacity(colorScheme == .dark ? 0.22 : 0.07) : .clear, radius: 4, x: 0, y: 2)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(4)
            .background(BentoPalette.segmentedTrack, in: Capsule())

            VStack(alignment: .leading, spacing: 10) {
                switch selectedTab {
                case .guide: guideTab
                case .license: licenseTab
                case .about: aboutTab
                }
            }
            .frame(maxWidth: .infinity, minHeight: lockedWellInnerMinHeight, alignment: .topLeading)
            .padding(12)
            .background(BentoPalette.wellBackground, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(BentoPalette.wellStroke, lineWidth: 0.75))

            HStack {
                Spacer()
                Button(L10n.text("Done"), action: onClose)
                    .buttonStyle(CoralPillButtonStyle(minHeight: 32, horizontalPadding: 24))
                    .keyboardShortcut(.defaultAction)
            }
        }
        .padding(24)
        .frame(width: 540)
        .background(BentoPalette.shellBackground)
    }

    private var currentGuideSteps: [(index: String, title: String, detail: String)] {
        if isPlainGuide {
            return [
                ("1",
                 L10n.text("Don’t pull it out like a phone charger"),
                 L10n.text("When an external drive is plugged in, don’t just yank the cable out.\nLet your Mac and the drive finish up and stop cleanly first.")),
                ("2",
                 L10n.text("Stuck ejecting? See which app is using it"),
                 L10n.text("Sometimes macOS won’t let a drive eject without saying why.\nUnplugCue shows you what’s still using it so you can close that app and disconnect safely.")),
                ("3",
                 L10n.text("Extra 60-second cue for spinning drives"),
                 L10n.text("For older spinning hard drives, it waits an extra 60 seconds before reminding you to power off and unplug, helping newcomers avoid damaging the drive."))
            ]
        }
        return [
            ("1",
             L10n.text("Save work and pick an external drive"),
             L10n.text("Wait for file copies or backups to finish. Internal drives, network shares, and disk images are excluded automatically.")),
            ("2",
             L10n.text("Check open files when needed"),
             L10n.text("Click Check open files to inspect processes using the drive. UnplugCue never closes apps for you; close them manually, then click Check open files again.")),
            ("3",
             L10n.text("Normal whole-drive unmount & 60s cue"),
             L10n.text("Confirm Safely unmount drive. The 60-second delay is a power-off reminder only, not spindle detection, and does not cut power."))
        ]
    }

    private var guideTab: some View {
        VStack(alignment: .leading, spacing: 10) {
            ForEach(currentGuideSteps, id: \.index) { step in
                guideStep(index: step.index, title: step.title, detail: step.detail)
            }

            Text(L10n.text("If an unmount times out, its outcome is uncertain. Wait and verify status in macOS Disk Utility before unplugging."))
                .font(.system(size: 12))
                .foregroundStyle(BentoPalette.cautionInk)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(BentoPalette.cautionBackground, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .stroke(BentoPalette.coralTop.opacity(0.30), lineWidth: 1)
                )

            Spacer(minLength: 0)

            HStack(spacing: 10) {
                Button {
                    withAnimation(.easeOut(duration: 0.16)) {
                        isPlainGuide.toggle()
                    }
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: isPlainGuide ? "list.bullet" : "sparkles")
                        Text(L10n.text(isPlainGuide ? "Standard steps" : "Explain simply"))
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(WhitePillButtonStyle(minHeight: 32, horizontalPadding: 12, isHighlighted: isPlainGuide))

                Button {
                    AppDocuments.showHelp()
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "doc.text")
                        Text(L10n.text("Open offline guide"))
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(WhitePillButtonStyle(minHeight: 32, horizontalPadding: 12))
            }
        }
        .frame(maxWidth: .infinity, minHeight: lockedWellInnerMinHeight, alignment: .topLeading)
    }

    private func guideStep(index: String, title: String, detail: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Text(index)
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(Color.white)
                .frame(width: 24, height: 24)
                .background(BentoPalette.coralGradient, in: Circle())
            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.system(size: 12.5, weight: .semibold))
                    .foregroundStyle(BentoPalette.inkPrimary)
                Text(detail)
                    .font(.system(size: 12))
                    .foregroundStyle(BentoPalette.inkSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(BentoPalette.cardWhite, in: RoundedRectangle(cornerRadius: 15, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 15, style: .continuous).stroke(BentoPalette.cardBorder, lineWidth: 0.75))
    }

    private var licenseTab: some View {
        VStack(alignment: .leading, spacing: 10) {
            VStack(alignment: .leading, spacing: 4) {
                Text(AppIdentity.licenseName)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(Color.white)
                Text(L10n.text("Custom source-available license · not MIT"))
                    .font(.system(size: 12))
                    .foregroundStyle(Color.white.opacity(0.68))
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(BentoPalette.darkTileGradient(for: colorScheme), in: RoundedRectangle(cornerRadius: 15, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 15, style: .continuous).stroke(BentoPalette.spotlightBorder, lineWidth: 0.75))

            HStack(alignment: .top, spacing: 10) {
                VStack(alignment: .leading, spacing: 6) {
                    HStack(spacing: 6) {
                        Circle().fill(BentoPalette.safeGreen).frame(width: 7, height: 7)
                        Text(L10n.text("Allowed"))
                            .font(.system(size: 12.5, weight: .semibold))
                            .foregroundStyle(BentoPalette.safeGreen)
                    }
                    Text(L10n.text("Free use, study, modification, building, and free sharing, including internal use at work or in commercial offices."))
                        .font(.system(size: 12))
                        .foregroundStyle(BentoPalette.inkSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(12)
                .frame(maxWidth: .infinity, minHeight: L10n.language == .english ? 176 : 150, maxHeight: .infinity, alignment: .topLeading)
                .background(BentoPalette.cardWhite, in: RoundedRectangle(cornerRadius: 15, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 15, style: .continuous).stroke(BentoPalette.cardBorder, lineWidth: 0.75))

                VStack(alignment: .leading, spacing: 6) {
                    HStack(spacing: 6) {
                        Circle().fill(BentoPalette.coralTint).frame(width: 7, height: 7)
                        Text(L10n.text("Not allowed without permission"))
                            .font(.system(size: 12.5, weight: .semibold))
                            .foregroundStyle(BentoPalette.coralText)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    Text(L10n.text("Sale, paid distribution, paid access, or inclusion in paid products, subscriptions, or paid services without written permission from the developer."))
                        .font(.system(size: 12))
                        .foregroundStyle(BentoPalette.inkSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(12)
                .frame(maxWidth: .infinity, minHeight: L10n.language == .english ? 176 : 150, maxHeight: .infinity, alignment: .topLeading)
                .background(BentoPalette.cardWhite, in: RoundedRectangle(cornerRadius: 15, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 15, style: .continuous).stroke(BentoPalette.cardBorder, lineWidth: 0.75))
            }
            .fixedSize(horizontal: false, vertical: true)

            Text(L10n.text("Keep developer attribution and license text when sharing or distributing modified copies. English LICENSE.txt is the official text."))
                .font(.system(size: 12))
                .foregroundStyle(BentoPalette.inkSecondary)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(BentoPalette.cardWhite, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(BentoPalette.cardBorder, lineWidth: 0.75))

            Spacer(minLength: 0)

            Button {
                AppDocuments.showLicense()
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "doc.plaintext")
                    Text(L10n.text("View full official LICENSE.txt"))
                }
                .frame(maxWidth: .infinity)
            }
            .buttonStyle(WhitePillButtonStyle(minHeight: 32, horizontalPadding: 16))
        }
        .frame(maxWidth: .infinity, minHeight: lockedWellInnerMinHeight, alignment: .topLeading)
    }

    private var aboutTab: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 10) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(L10n.text("Author & Maintainer"))
                        .font(.system(size: 11.5))
                        .foregroundStyle(BentoPalette.inkMuted)
                    Text(AppIdentity.author)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(BentoPalette.inkPrimary)
                }
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(BentoPalette.cardWhite, in: RoundedRectangle(cornerRadius: 15, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 15, style: .continuous).stroke(BentoPalette.cardBorder, lineWidth: 0.75))

                VStack(alignment: .leading, spacing: 3) {
                    Text(L10n.text("Version"))
                        .font(.system(size: 11.5))
                        .foregroundStyle(BentoPalette.inkMuted)
                    Text(versionSummary)
                        .font(.system(size: 14, weight: .semibold))
                        .monospacedDigit()
                        .foregroundStyle(BentoPalette.inkPrimary)
                }
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(BentoPalette.cardWhite, in: RoundedRectangle(cornerRadius: 15, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 15, style: .continuous).stroke(BentoPalette.cardBorder, lineWidth: 0.75))
            }

            VStack(alignment: .leading, spacing: 8) {
                Text(L10n.text("Privacy & Safety Boundaries"))
                    .font(.system(size: 12.5, weight: .semibold))
                    .foregroundStyle(BentoPalette.inkPrimary)
                bulletRow(L10n.text("No automatic networking, telemetry, analytics, background daemons, or login items."))
                bulletRow(L10n.text("Normal use requires no admin password, Full Disk Access, or Accessibility permission."))
                bulletRow(L10n.text("Settings stay local in Application Support/UnplugCue; diagnostics are exported only when you choose to save them."))
            }
            .padding(15)
            .frame(maxWidth: .infinity, minHeight: L10n.language == .english ? 190 : 172, alignment: .topLeading)
            .background(BentoPalette.cardWhite, in: RoundedRectangle(cornerRadius: 15, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 15, style: .continuous).stroke(BentoPalette.cardBorder, lineWidth: 0.75))

            HStack {
                Text(AppIdentity.copyright)
                Spacer()
                Text(verbatim: Bundle.main.bundleIdentifier ?? "com.randymu.UnplugCue")
                    .font(.system(size: 11.5, design: .monospaced))
            }
            .font(.system(size: 11.5))
            .foregroundStyle(BentoPalette.inkSecondary)
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(BentoPalette.cardWhite, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(BentoPalette.cardBorder, lineWidth: 0.75))

            Spacer(minLength: 0)

            Button {
                model.exportDiagnostics()
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "stethoscope")
                    Text(L10n.text("Export read-only device diagnostics"))
                }
                .frame(maxWidth: .infinity)
            }
            .buttonStyle(WhitePillButtonStyle(minHeight: 32, horizontalPadding: 16))
            .disabled(model.isRefreshing || model.isPerformingOperation)
        }
        .frame(maxWidth: .infinity, minHeight: lockedWellInnerMinHeight, alignment: .topLeading)
    }

    private func bulletRow(_ text: String) -> some View {
        HStack(alignment: .top, spacing: 8) {
            Text("•").foregroundStyle(BentoPalette.coralTint)
            Text(text)
                .font(.system(size: 12))
                .foregroundStyle(BentoPalette.inkSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

struct SettingsSheetView: View {
    @ObservedObject var model: AppModel
    @Environment(\.colorScheme) private var colorScheme
    let onClose: () -> Void

    @State private var secondsDraft: String = ""
    @State private var editingDarkSlot: Bool = true
    @FocusState private var secondsFieldFocused: Bool

    private let quickPresets = [30, 60, 90, 120]

    private var currentEditingIcon: AppIconStyle {
        if model.iconFollowsSystem {
            return editingDarkSlot ? model.darkSystemIconStyle : model.lightSystemIconStyle
        }
        return model.fixedIconStyle
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 11) {
            HStack(spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(BentoPalette.coralGradient)
                        .frame(width: 38, height: 38)
                        .shadow(color: BentoPalette.coralBottom.opacity(0.28), radius: 6, x: 0, y: 3)
                    Image(systemName: "gearshape.fill")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(Color.white)
                }
                VStack(alignment: .leading, spacing: 1.5) {
                    Text(L10n.text("Settings"))
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(BentoPalette.inkPrimary)
                    Text(L10n.text("Reminder delay, app appearance & Dock icon"))
                        .font(.system(size: 11.5))
                        .foregroundStyle(BentoPalette.inkSecondary)
                }
                Spacer()
                Button(action: { commitSecondsInput(); onClose() }) {
                    Image(systemName: "xmark")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(BentoPalette.inkSecondary)
                        .frame(width: 32, height: 32)
                        .background(BentoPalette.cardWhite, in: Circle())
                        .overlay(Circle().stroke(BentoPalette.cardBorder, lineWidth: 0.75))
                        .shadow(color: Color.black.opacity(colorScheme == .dark ? 0.24 : 0.06), radius: 4, x: 0, y: 2)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(L10n.text("Close"))
            }

            VStack(alignment: .leading, spacing: 8) {
                reminderDelayCard
                appearanceCard
                dockIconCard
            }
            .padding(10)
            .background(BentoPalette.wellBackground, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(BentoPalette.wellStroke, lineWidth: 0.75))
            .disabled(!model.canEditReminderSettings)

            HStack {
                Button(L10n.text("Reset defaults")) {
                    model.resetDisplayAndTimerSettings()
                    secondsDraft = String(model.reminderDelaySeconds)
                    editingDarkSlot = model.systemIsDark
                }
                .buttonStyle(WhitePillButtonStyle(minHeight: 32, horizontalPadding: 16))
                .disabled(!model.canEditReminderSettings)

                Spacer()

                Button(L10n.text("Done")) {
                    commitSecondsInput()
                    onClose()
                }
                .buttonStyle(CoralPillButtonStyle(minHeight: 32, horizontalPadding: 24))
                .keyboardShortcut(.defaultAction)
            }
        }
        .padding(.horizontal, 22)
        .padding(.vertical, 18)
        .frame(width: 540)
        .background(BentoPalette.shellBackground)
        .onAppear {
            secondsDraft = String(model.reminderDelaySeconds)
            editingDarkSlot = model.systemIsDark
        }
        .onChange(of: model.reminderDelaySeconds) { _, newValue in
            if !secondsFieldFocused {
                secondsDraft = String(newValue)
            }
        }
        .onChange(of: secondsFieldFocused) { _, focused in
            if !focused {
                commitSecondsInput()
            }
        }
    }

    private var reminderDelayCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            VStack(alignment: .leading, spacing: 1.5) {
                Text(L10n.text("Power-off reminder delay"))
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(BentoPalette.inkPrimary)
                Text(L10n.text("Countdown in seconds after unmounting (5–600s). Reminder only, not spindle detection."))
                    .font(.system(size: 11))
                    .foregroundStyle(BentoPalette.inkSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            HStack(spacing: 10) {
                HStack(spacing: 8) {
                    HStack(spacing: 4) {
                        Button {
                            adjustSeconds(by: -5)
                        } label: {
                            Image(systemName: "minus")
                                .font(.system(size: 11.5, weight: .bold))
                                .foregroundStyle(BentoPalette.inkPrimary)
                                .frame(width: 26, height: 26)
                                .background(BentoPalette.cardWhite, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                                .shadow(color: Color.black.opacity(colorScheme == .dark ? 0.20 : 0.06), radius: 2, x: 0, y: 1)
                        }
                        .buttonStyle(.plain)

                        TextField("", text: $secondsDraft)
                            .textFieldStyle(.plain)
                            .font(.system(size: 13.5, weight: .semibold))
                            .monospacedDigit()
                            .foregroundStyle(BentoPalette.inkPrimary)
                            .multilineTextAlignment(.center)
                            .focused($secondsFieldFocused)
                            .frame(width: 52, height: 26)
                            .background(
                                RoundedRectangle(cornerRadius: 8, style: .continuous)
                                    .fill(secondsFieldFocused ? BentoPalette.cardWhite : Color.clear)
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 8, style: .continuous)
                                    .stroke(secondsFieldFocused ? BentoPalette.coralTop.opacity(0.55) : Color.clear, lineWidth: 1.2)
                            )
                            .onChange(of: secondsDraft) { _, newText in
                                let filtered = newText.filter(\.isNumber)
                                if filtered != newText { secondsDraft = filtered }
                            }
                            .onSubmit {
                                commitSecondsInput()
                                secondsFieldFocused = false
                            }

                        Button {
                            adjustSeconds(by: 5)
                        } label: {
                            Image(systemName: "plus")
                                .font(.system(size: 11.5, weight: .bold))
                                .foregroundStyle(BentoPalette.inkPrimary)
                                .frame(width: 26, height: 26)
                                .background(BentoPalette.cardWhite, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                                .shadow(color: Color.black.opacity(colorScheme == .dark ? 0.20 : 0.06), radius: 2, x: 0, y: 1)
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(3)
                    .background(BentoPalette.wellBackground, in: RoundedRectangle(cornerRadius: 11, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 11, style: .continuous).stroke(BentoPalette.cardBorder, lineWidth: 0.75))

                    Text(L10n.text("sec"))
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(BentoPalette.inkSecondary)
                }

                Spacer(minLength: 4)

                HStack(spacing: 5) {
                    ForEach(quickPresets, id: \.self) { value in
                        let selected = model.reminderDelaySeconds == value
                        Button {
                            secondsFieldFocused = false
                            model.setReminderDelaySeconds(value)
                            secondsDraft = String(model.reminderDelaySeconds)
                        } label: {
                            Text("\(value)s")
                                .font(.system(size: 11.5, weight: selected ? .semibold : .medium))
                                .monospacedDigit()
                                .foregroundStyle(selected ? BentoPalette.coralText : BentoPalette.inkSecondary)
                                .padding(.horizontal, 10)
                                .frame(height: 26)
                                .background(selected ? BentoPalette.cautionBackground : BentoPalette.wellBackground, in: Capsule())
                                .overlay(
                                    Capsule()
                                        .stroke(selected ? BentoPalette.coralTop.opacity(0.45) : BentoPalette.cardBorder, lineWidth: 0.75)
                                )
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
        .padding(.horizontal, 13)
        .padding(.vertical, 10)
        .background(BentoPalette.cardWhite, in: RoundedRectangle(cornerRadius: 15, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 15, style: .continuous).stroke(BentoPalette.cardBorder, lineWidth: 0.75))
    }

    private var appearanceCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            VStack(alignment: .leading, spacing: 1.5) {
                Text(L10n.text("App appearance"))
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(BentoPalette.inkPrimary)
                Text(L10n.text("Controls windows and sheets only; never overrides your Dock icon setting."))
                    .font(.system(size: 11))
                    .foregroundStyle(BentoPalette.inkSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            HStack(spacing: 4) {
                ForEach(AppAppearancePreference.allCases, id: \.self) { option in
                    let active = model.appAppearance == option
                    Button {
                        withAnimation(.easeOut(duration: 0.16)) {
                            model.setAppAppearance(option)
                        }
                    } label: {
                        Text(appearanceLabel(option))
                            .font(.system(size: 12, weight: active ? .semibold : .medium))
                            .foregroundStyle(active ? BentoPalette.inkPrimary : BentoPalette.inkSecondary)
                            .frame(maxWidth: .infinity)
                            .frame(height: 28)
                            .background(active ? BentoPalette.segmentedActivePill : Color.clear, in: RoundedRectangle(cornerRadius: 9, style: .continuous))
                            .shadow(color: active ? Color.black.opacity(colorScheme == .dark ? 0.24 : 0.07) : .clear, radius: 3, x: 0, y: 1.5)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(3)
            .background(BentoPalette.segmentedTrack, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
        .padding(.horizontal, 13)
        .padding(.vertical, 10)
        .background(BentoPalette.cardWhite, in: RoundedRectangle(cornerRadius: 15, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 15, style: .continuous).stroke(BentoPalette.cardBorder, lineWidth: 0.75))
    }

    private var dockIconCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            VStack(alignment: .leading, spacing: 1.5) {
                Text(L10n.text("Dock icon"))
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(BentoPalette.inkPrimary)
                Text(L10n.text("Pick freely from all 4 icons, with optional macOS Light/Dark auto-switch."))
                    .font(.system(size: 11))
                    .foregroundStyle(BentoPalette.inkSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            HStack {
                Text(L10n.text("Follow macOS appearance"))
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(BentoPalette.inkPrimary)
                Spacer()
                Toggle("", isOn: Binding(
                    get: { model.iconFollowsSystem },
                    set: { enabled in
                        withAnimation(.easeOut(duration: 0.16)) {
                            model.setIconFollowsSystem(enabled)
                            if enabled { editingDarkSlot = model.systemIsDark }
                        }
                    }
                ))
                .labelsHidden()
                .toggleStyle(BentoSwitchToggleStyle())
                .accessibilityLabel(L10n.text("Follow macOS appearance"))
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(BentoPalette.wellBackground, in: RoundedRectangle(cornerRadius: 11, style: .continuous))

            if model.iconFollowsSystem {
                HStack(spacing: 8) {
                    slotButton(title: L10n.text("When macOS is Light"), isDarkSlot: false, preview: model.lightSystemIconStyle)
                    slotButton(title: L10n.text("When macOS is Dark"), isDarkSlot: true, preview: model.darkSystemIconStyle)
                }
            }

            HStack(spacing: 10) {
                ForEach(AppIconStyle.allCases, id: \.self) { style in
                    let isSelected = currentEditingIcon == style
                    Button {
                        model.setIconStyle(style, darkSlot: model.iconFollowsSystem ? editingDarkSlot : nil)
                    } label: {
                        ZStack(alignment: .topTrailing) {
                            Image(nsImage: AppIconRenderer.previewImage(for: style))
                                .resizable()
                                .interpolation(.high)
                                .frame(width: 46, height: 46)
                                .shadow(color: Color.black.opacity(0.22), radius: 4, x: 0, y: 2.5)
                                .frame(maxWidth: .infinity)
                                .frame(height: 66)
                                .background(
                                    isSelected ? BentoPalette.cautionBackground : BentoPalette.wellBackground,
                                    in: RoundedRectangle(cornerRadius: 14, style: .continuous)
                                )
                                .overlay(
                                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                                        .stroke(isSelected ? BentoPalette.coralTop : BentoPalette.cardBorder, lineWidth: isSelected ? 1.5 : 0.75)
                                )

                            if isSelected {
                                ZStack {
                                    Circle()
                                        .fill(BentoPalette.coralGradient)
                                        .frame(width: 15, height: 15)
                                    Image(systemName: "checkmark")
                                        .font(.system(size: 8.5, weight: .bold))
                                        .foregroundStyle(Color.white)
                                }
                                .padding(5)
                            }
                        }
                    }
                    .buttonStyle(.plain)
                }
            }

            Text(model.iconFollowsSystem
                 ? L10n.text("Auto-switch mode follows macOS Light/Dark only, independent of App appearance.")
                 : L10n.text("Fixed icon mode always displays the selected icon regardless of appearance."))
                .font(.system(size: 11))
                .foregroundStyle(BentoPalette.inkMuted)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(BentoPalette.wellBackground, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
        }
        .padding(.horizontal, 13)
        .padding(.vertical, 10)
        .background(BentoPalette.cardWhite, in: RoundedRectangle(cornerRadius: 15, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 15, style: .continuous).stroke(BentoPalette.cardBorder, lineWidth: 0.75))
    }

    private func slotButton(title: String, isDarkSlot: Bool, preview: AppIconStyle) -> some View {
        let active = editingDarkSlot == isDarkSlot
        return Button {
            editingDarkSlot = isDarkSlot
        } label: {
            HStack(spacing: 8) {
                Text(title)
                    .font(.system(size: 12, weight: active ? .semibold : .medium))
                    .foregroundStyle(active ? BentoPalette.inkPrimary : BentoPalette.inkSecondary)
                    .lineLimit(1)
                Spacer(minLength: 4)
                Image(nsImage: AppIconRenderer.previewImage(for: preview))
                    .resizable()
                    .interpolation(.high)
                    .frame(width: 22, height: 22)
            }
            .padding(.leading, 12)
            .padding(.trailing, 10)
            .frame(maxWidth: .infinity)
            .frame(height: 36)
            .background(active ? BentoPalette.cautionBackground : BentoPalette.wellBackground,
                        in: RoundedRectangle(cornerRadius: 11, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 11, style: .continuous)
                    .stroke(active ? BentoPalette.coralTop.opacity(0.45) : BentoPalette.cardBorder, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }

    private func appearanceLabel(_ option: AppAppearancePreference) -> String {
        switch option {
        case .system: L10n.text("System")
        case .light: L10n.text("Light")
        case .dark: L10n.text("Dark")
        }
    }

    private func adjustSeconds(by delta: Int) {
        secondsFieldFocused = false
        let base = Int(secondsDraft) ?? model.reminderDelaySeconds
        model.setReminderDelaySeconds(base + delta)
        secondsDraft = String(model.reminderDelaySeconds)
    }

    private func commitSecondsInput() {
        let parsed = Int(secondsDraft) ?? model.reminderDelaySeconds
        model.setReminderDelaySeconds(parsed)
        secondsDraft = String(model.reminderDelaySeconds)
    }
}
