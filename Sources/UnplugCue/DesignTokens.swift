// Copyright (c) 2026 randymu
// Licensed under the UnplugCue Free Use and Non-Sale License 1.0.
import AppKit
import SwiftUI

private extension Color {
    static func dynamic(light: (CGFloat, CGFloat, CGFloat, CGFloat),
                        dark: (CGFloat, CGFloat, CGFloat, CGFloat)) -> Color {
        Color(nsColor: NSColor(name: nil) { appearance in
            let isDark = appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
            let c = isDark ? dark : light
            return NSColor(srgbRed: c.0, green: c.1, blue: c.2, alpha: c.3)
        })
    }
}

enum BentoPalette {
    static func stageBackground(for colorScheme: ColorScheme) -> LinearGradient {
        LinearGradient(
            colors: colorScheme == .dark
                ? [Color(red: 0.090, green: 0.094, blue: 0.110), Color(red: 0.067, green: 0.071, blue: 0.086)]
                : [Color(red: 0.855, green: 0.863, blue: 0.875), Color(red: 0.784, green: 0.796, blue: 0.816)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    static var stageBackground: LinearGradient {
        LinearGradient(
            colors: [
                .dynamic(light: (0.855, 0.863, 0.875, 1), dark: (0.090, 0.094, 0.110, 1)),
                .dynamic(light: (0.784, 0.796, 0.816, 1), dark: (0.067, 0.071, 0.086, 1))
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    static let shellBackground = Color.dynamic(
        light: (0.965, 0.965, 0.973, 1),
        dark: (0.110, 0.118, 0.137, 1)
    )
    static let shellStroke = Color.dynamic(
        light: (1.0, 1.0, 1.0, 0.92),
        dark: (1.0, 1.0, 1.0, 0.10)
    )
    static let wellBackground = Color.dynamic(
        light: (0.918, 0.922, 0.937, 1),
        dark: (0.141, 0.153, 0.180, 1)
    )
    static let wellStroke = Color.dynamic(
        light: (1.0, 1.0, 1.0, 0.65),
        dark: (1.0, 1.0, 1.0, 0.07)
    )
    static let cardWhite = Color.dynamic(
        light: (1.0, 1.0, 1.0, 1),
        dark: (0.184, 0.200, 0.235, 1)
    )
    static let cardBorder = Color.dynamic(
        light: (0.0, 0.0, 0.0, 0.06),
        dark: (1.0, 1.0, 1.0, 0.09)
    )
    static let segmentedTrack = Color.dynamic(
        light: (0.906, 0.910, 0.925, 1),
        dark: (0.141, 0.153, 0.180, 1)
    )
    static let segmentedActivePill = Color.dynamic(
        light: (1.0, 1.0, 1.0, 1),
        dark: (0.212, 0.227, 0.267, 1)
    )

    static let inkPrimary = Color.dynamic(
        light: (0.086, 0.090, 0.102, 1),
        dark: (0.949, 0.953, 0.961, 1)
    )
    static let inkSecondary = Color.dynamic(
        light: (0.365, 0.376, 0.408, 1),
        dark: (0.647, 0.663, 0.710, 1)
    )
    static let inkMuted = Color.dynamic(
        light: (0.541, 0.557, 0.596, 1),
        dark: (0.471, 0.490, 0.541, 1)
    )

    static let coralTop = Color(red: 0.945, green: 0.431, blue: 0.267)
    static let coralBottom = Color(red: 0.875, green: 0.314, blue: 0.149)
    static let coralTint = Color(red: 0.910, green: 0.365, blue: 0.200)
    static let coralText = Color.dynamic(
        light: (0.875, 0.314, 0.149, 1),
        dark: (1.0, 0.522, 0.361, 1)
    )
    static let coralGradient = LinearGradient(colors: [coralTop, coralBottom], startPoint: .topLeading, endPoint: .bottomTrailing)

    static func railGradient(for colorScheme: ColorScheme) -> LinearGradient {
        LinearGradient(
            colors: colorScheme == .dark
                ? [Color(red: 0.153, green: 0.161, blue: 0.184), Color(red: 0.110, green: 0.118, blue: 0.137)]
                : [Color(red: 0.349, green: 0.353, blue: 0.369), Color(red: 0.227, green: 0.231, blue: 0.247)],
            startPoint: .top,
            endPoint: .bottom
        )
    }

    static let railDivider = Color.dynamic(
        light: (1.0, 1.0, 1.0, 0.14),
        dark: (1.0, 1.0, 1.0, 0.08)
    )

    static func safeCapsuleGradient(for colorScheme: ColorScheme) -> LinearGradient {
        LinearGradient(
            colors: colorScheme == .dark
                ? [Color(red: 0.141, green: 0.200, blue: 0.173), Color(red: 0.098, green: 0.141, blue: 0.122)]
                : [Color(red: 0.263, green: 0.271, blue: 0.294), Color(red: 0.161, green: 0.165, blue: 0.180)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    static let safeCapsuleBorder = Color.dynamic(
        light: (1.0, 1.0, 1.0, 0.0),
        dark: (0.290, 0.851, 0.533, 0.28)
    )

    static func darkTileGradient(for colorScheme: ColorScheme) -> LinearGradient {
        LinearGradient(
            colors: colorScheme == .dark
                ? [Color(red: 0.106, green: 0.090, blue: 0.094), Color(red: 0.078, green: 0.078, blue: 0.090)]
                : [Color(red: 0.263, green: 0.271, blue: 0.294), Color(red: 0.161, green: 0.165, blue: 0.180)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    static func spotlightDarkGradient(for colorScheme: ColorScheme) -> LinearGradient {
        LinearGradient(
            colors: colorScheme == .dark
                ? [Color(red: 0.106, green: 0.090, blue: 0.094), Color(red: 0.078, green: 0.078, blue: 0.090)]
                : [Color(red: 0.235, green: 0.243, blue: 0.267), Color(red: 0.149, green: 0.153, blue: 0.169)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    static let spotlightBorder = Color.dynamic(
        light: (1.0, 1.0, 1.0, 0.10),
        dark: (0.945, 0.431, 0.267, 0.42)
    )
    static let spotlightActionFill = Color(red: 0.961, green: 0.965, blue: 0.973)
    static let spotlightActionInk = Color(red: 0.086, green: 0.090, blue: 0.102)

    static let iconWellOuter = Color.dynamic(
        light: (0.941, 0.945, 0.957, 1),
        dark: (0.149, 0.161, 0.196, 1)
    )
    static let iconWellInner = Color.dynamic(
        light: (1.0, 1.0, 1.0, 1),
        dark: (0.204, 0.220, 0.263, 1)
    )
    static let ringTrack = Color.dynamic(
        light: (0.902, 0.906, 0.925, 1),
        dark: (0.227, 0.243, 0.282, 1)
    )
    static let toggleOff = Color.dynamic(
        light: (0.827, 0.835, 0.863, 1),
        dark: (0.275, 0.294, 0.337, 1)
    )
    static let subtleDivider = Color.dynamic(
        light: (0.0, 0.0, 0.0, 0.08),
        dark: (1.0, 1.0, 1.0, 0.09)
    )
    static let cautionBackground = Color.dynamic(
        light: (0.992, 0.953, 0.937, 1),
        dark: (0.945, 0.431, 0.267, 0.12)
    )
    static let cautionInk = Color.dynamic(
        light: (0.451, 0.271, 0.208, 1),
        dark: (0.969, 0.678, 0.580, 1)
    )
    static let safetyBannerBackground = Color.dynamic(
        light: (0.996, 0.945, 0.941, 1),
        dark: (0.880, 0.260, 0.240, 0.14)
    )

    static let safeGreen = Color.dynamic(
        light: (0.141, 0.580, 0.329, 1),
        dark: (0.290, 0.851, 0.533, 1)
    )
    static let safeDot = Color(red: 0.235, green: 0.816, blue: 0.486)
    static let alertRed = Color.dynamic(
        light: (0.788, 0.235, 0.208, 1),
        dark: (1.0, 0.455, 0.424, 1)
    )
}

struct CoralPillButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled
    var minHeight: CGFloat = 36
    var horizontalPadding: CGFloat = 20
    var fontSize: CGFloat? = nil

    private var resolvedFontSize: CGFloat {
        fontSize ?? (minHeight <= 33 ? 12 : 12.5)
    }

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: resolvedFontSize, weight: .semibold))
            .foregroundStyle(Color.white)
            .padding(.horizontal, horizontalPadding)
            .frame(minHeight: minHeight)
            .background(BentoPalette.coralGradient, in: Capsule())
            .overlay(
                Capsule()
                    .stroke(Color.white.opacity(0.28), lineWidth: 0.75)
            )
            .shadow(color: isEnabled ? BentoPalette.coralBottom.opacity(configuration.isPressed ? 0.18 : 0.30) : .clear,
                    radius: configuration.isPressed ? 4 : 8, x: 0, y: configuration.isPressed ? 2 : 4)
            .opacity(isEnabled ? (configuration.isPressed ? 0.90 : 1.0) : 0.42)
            .scaleEffect(configuration.isPressed && isEnabled ? 0.985 : 1.0)
            .animation(.easeOut(duration: 0.14), value: configuration.isPressed)
    }
}

struct WhitePillButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.colorScheme) private var colorScheme
    var minHeight: CGFloat = 36
    var horizontalPadding: CGFloat = 18
    var fontSize: CGFloat? = nil
    var isHighlighted: Bool = false

    private var resolvedFontSize: CGFloat {
        fontSize ?? (minHeight <= 33 ? 12 : 12.5)
    }

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: resolvedFontSize, weight: isHighlighted ? .semibold : .medium))
            .foregroundStyle(isHighlighted ? BentoPalette.coralText : BentoPalette.inkPrimary)
            .padding(.horizontal, horizontalPadding)
            .frame(minHeight: minHeight)
            .background(isHighlighted ? BentoPalette.cautionBackground : BentoPalette.cardWhite, in: Capsule())
            .overlay(
                Capsule()
                    .stroke(isHighlighted ? BentoPalette.coralTop.opacity(0.45) : BentoPalette.cardBorder,
                            lineWidth: isHighlighted ? 0.9 : 0.75)
            )
            .shadow(color: Color.black.opacity(colorScheme == .dark ? 0.24 : (configuration.isPressed ? 0.03 : 0.06)),
                    radius: configuration.isPressed ? 2 : 5, x: 0, y: configuration.isPressed ? 1 : 2)
            .opacity(isEnabled ? (configuration.isPressed ? 0.88 : 1.0) : 0.45)
            .scaleEffect(configuration.isPressed && isEnabled ? 0.985 : 1.0)
            .animation(.easeOut(duration: 0.14), value: configuration.isPressed)
    }
}

struct FrostedRailPillLabel: View {
    let title: String

    var body: some View {
        Text(title)
            .font(.system(size: 12, weight: .medium))
            .foregroundStyle(Color.white.opacity(0.90))
            .multilineTextAlignment(.center)
            .padding(.horizontal, 16)
            .frame(height: 32)
            .background(Color.white.opacity(0.14), in: Capsule())
            .overlay(
                Capsule()
                    .stroke(Color.white.opacity(0.18), lineWidth: 0.75)
            )
    }
}

struct BentoIconWell<Content: View>: View {
    @Environment(\.colorScheme) private var colorScheme
    var outerSize: CGFloat = 52
    var innerSize: CGFloat = 42
    @ViewBuilder var content: () -> Content

    var body: some View {
        ZStack {
            Circle()
                .fill(BentoPalette.iconWellOuter)
                .frame(width: outerSize, height: outerSize)
            Circle()
                .fill(BentoPalette.iconWellInner)
                .frame(width: innerSize, height: innerSize)
                .overlay(Circle().stroke(BentoPalette.cardBorder, lineWidth: 0.5))
                .shadow(color: Color.black.opacity(colorScheme == .dark ? 0.28 : 0.07), radius: 5, x: 0, y: 2)
            content()
        }
    }
}

struct CompactProgressRing: View {
    let seconds: Int
    var totalSeconds: Int = ReminderPreferences.defaultDelaySeconds

    private var progress: Double {
        let total = Double(max(1, totalSeconds))
        return min(1, max(0, Double(seconds) / total))
    }

    var body: some View {
        ZStack {
            Circle()
                .stroke(BentoPalette.ringTrack, lineWidth: 3.4)
            Circle()
                .trim(from: 0, to: progress)
                .stroke(BentoPalette.coralTint, style: StrokeStyle(lineWidth: 3.4, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(.easeOut(duration: 0.35), value: progress)
        }
        .frame(width: 30, height: 30)
    }
}

struct BentoSwitchToggleStyle: ToggleStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        Button {
            withAnimation(.easeOut(duration: 0.16)) {
                configuration.isOn.toggle()
            }
        } label: {
            ZStack(alignment: configuration.isOn ? .trailing : .leading) {
                Capsule()
                    .fill(configuration.isOn ? BentoPalette.coralTint : BentoPalette.toggleOff)
                    .frame(width: 42, height: 24)
                    .shadow(color: configuration.isOn ? BentoPalette.coralTint.opacity(0.28) : .clear, radius: 5, x: 0, y: 2)
                Circle()
                    .fill(Color.white)
                    .frame(width: 18, height: 18)
                    .shadow(color: Color.black.opacity(0.16), radius: 2.5, x: 0, y: 1)
                    .padding(3)
            }
            .opacity(isEnabled ? 1.0 : 0.48)
        }
        .buttonStyle(.plain)
        .accessibilityValue(configuration.isOn ? "On" : "Off")
    }
}
