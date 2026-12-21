// Copyright (c) 2026 randymu
// Licensed under the UnplugCue Free Use and Non-Sale License 1.0.
import AppKit
import CoreFoundation
import SwiftUI

enum AppearanceLogic {
    static func resolvedColorScheme(appAppearance: AppAppearancePreference, systemIsDark: Bool) -> ColorScheme {
        switch appAppearance {
        case .system: systemIsDark ? .dark : .light
        case .light: .light
        case .dark: .dark
        }
    }

    static func resolvedIconStyle(
        iconFollowsSystem: Bool,
        systemIsDark: Bool,
        lightSlot: AppIconStyle,
        darkSlot: AppIconStyle,
        fixed: AppIconStyle
    ) -> AppIconStyle {
        iconFollowsSystem ? (systemIsDark ? darkSlot : lightSlot) : fixed
    }
}

enum SystemAppearanceReader {
    static let interfaceThemeChangedNotification = Notification.Name("AppleInterfaceThemeChangedNotification")

    static func currentSystemIsDark() -> Bool {
        // Read macOS global preferences directly so NSApp.appearance overrides never mask OS appearance.
        CFPreferencesSynchronize(
            kCFPreferencesAnyApplication,
            kCFPreferencesCurrentUser,
            kCFPreferencesAnyHost
        )
        if let value = CFPreferencesCopyValue(
            "AppleInterfaceStyle" as CFString,
            kCFPreferencesAnyApplication,
            kCFPreferencesCurrentUser,
            kCFPreferencesAnyHost
        ) as? String {
            return value == "Dark"
        }
        return false
    }
}

@MainActor
enum AppIconRenderer {
    private static var dockCache: [AppIconStyle: NSImage] = [:]
    private static var previewCache: [AppIconStyle: NSImage] = [:]

    static func dockImage(for style: AppIconStyle) -> NSImage {
        if let cached = dockCache[style] { return cached }
        let rendered = renderImage(for: style, pixelSize: 512)
        dockCache[style] = rendered
        return rendered
    }

    static func previewImage(for style: AppIconStyle) -> NSImage {
        if let cached = previewCache[style] { return cached }
        let rendered = renderImage(for: style, pixelSize: 160)
        previewCache[style] = rendered
        return rendered
    }

    static func renderImage(for style: AppIconStyle, pixelSize: Int) -> NSImage {
        let size = CGFloat(pixelSize)
        let scale = size / 1024.0
        let image = NSImage(size: NSSize(width: size, height: size))
        image.lockFocus()
        defer { image.unlockFocus() }

        NSColor.clear.setFill()
        NSRect(x: 0, y: 0, width: size, height: size).fill()

        if let ctx = NSGraphicsContext.current?.cgContext {
            ctx.scaleBy(x: scale, y: scale)
        }

        let tileRect = NSRect(x: 72, y: 72, width: 880, height: 880)
        let tile = NSBezierPath(roundedRect: tileRect, xRadius: 198, yRadius: 198)

        switch style {
        case .warmOrange:
            NSGradient(
                starting: NSColor(calibratedRed: 1.0, green: 0.66, blue: 0.29, alpha: 1),
                ending: NSColor(calibratedRed: 0.93, green: 0.35, blue: 0.13, alpha: 1)
            )?.draw(in: tile, angle: -75)

        case .slateOrange:
            NSGradient(
                starting: NSColor(srgbRed: 0.180, green: 0.196, blue: 0.231, alpha: 1),
                ending: NSColor(srgbRed: 0.082, green: 0.090, blue: 0.110, alpha: 1)
            )?.draw(in: tile, angle: -75)
            drawRadialGlow(in: tile, center: NSPoint(x: 760, y: 780), radius: 580,
                           color: NSColor(srgbRed: 0.945, green: 0.431, blue: 0.267, alpha: 0.22))
            drawInnerRim(tileRect: tileRect, topAlpha: 0.24)

        case .nightGlow:
            NSGradient(
                starting: NSColor(srgbRed: 0.165, green: 0.176, blue: 0.208, alpha: 1),
                ending: NSColor(srgbRed: 0.075, green: 0.082, blue: 0.098, alpha: 1)
            )?.draw(in: tile, angle: -75)
            drawRadialGlow(in: tile, center: NSPoint(x: 676, y: 672), radius: 280,
                           color: NSColor(srgbRed: 1.0, green: 0.471, blue: 0.278, alpha: 0.34))
            drawInnerRim(tileRect: tileRect, topAlpha: 0.22)

        case .darkAmber:
            NSGradient(
                colors: [
                    NSColor(srgbRed: 0.345, green: 0.180, blue: 0.110, alpha: 1),
                    NSColor(srgbRed: 0.208, green: 0.106, blue: 0.075, alpha: 1),
                    NSColor(srgbRed: 0.114, green: 0.067, blue: 0.055, alpha: 1)
                ]
            )?.draw(in: tile, angle: -75)
            drawInnerRim(tileRect: tileRect, topAlpha: 0.26, tint: NSColor(srgbRed: 1.0, green: 0.694, blue: 0.510, alpha: 1))
        }

        // Exact U-shaped cable & plug geometry from scripts/generate-app-icon.swift
        let cable = NSBezierPath()
        cable.move(to: NSPoint(x: 316, y: 680))
        cable.line(to: NSPoint(x: 316, y: 440))
        cable.curve(to: NSPoint(x: 676, y: 440),
                    controlPoint1: NSPoint(x: 316, y: 196),
                    controlPoint2: NSPoint(x: 676, y: 196))
        cable.line(to: NSPoint(x: 676, y: 516))
        cable.lineWidth = 76
        cable.lineCapStyle = .round

        let sleeve = NSBezierPath(roundedRect: NSRect(x: 620, y: 466, width: 112, height: 110),
                                  xRadius: 24, yRadius: 24)
        let cueDot = NSBezierPath(ovalIn: NSRect(x: 630, y: 626, width: 92, height: 92))

        switch style {
        case .warmOrange:
            NSColor(calibratedWhite: 1, alpha: 0.98).setStroke()
            cable.stroke()
            NSColor.white.setFill()
            sleeve.fill()
            NSColor(calibratedRed: 0.16, green: 0.22, blue: 0.23, alpha: 1).setFill()
            cueDot.fill()

        case .slateOrange:
            let orangeGradient = NSGradient(colors: [
                NSColor(srgbRed: 1.0, green: 0.624, blue: 0.290, alpha: 1),
                NSColor(srgbRed: 0.945, green: 0.431, blue: 0.267, alpha: 1),
                NSColor(srgbRed: 0.871, green: 0.298, blue: 0.133, alpha: 1)
            ])
            let strokedCable = cable.copy() as! NSBezierPath
            // Rasterize stroked cable into fill path for clean gradient rendering.
            if let cgStroke = CGPath(
                __byStroking: cgPath(from: strokedCable),
                transform: nil,
                lineWidth: 76,
                lineCap: .round,
                lineJoin: .round,
                miterLimit: 10
            ) {
                let strokeFill = NSBezierPath(cgPath: cgStroke)
                orangeGradient?.draw(in: strokeFill, angle: -65)
            }
            orangeGradient?.draw(in: sleeve, angle: -65)
            NSColor(srgbRed: 0.957, green: 0.961, blue: 0.973, alpha: 1).setFill()
            cueDot.fill()

        case .nightGlow:
            NSColor(srgbRed: 0.95, green: 0.96, blue: 0.98, alpha: 1).setStroke()
            cable.stroke()
            NSColor(srgbRed: 0.96, green: 0.97, blue: 0.985, alpha: 1).setFill()
            sleeve.fill()
            NSGradient(
                starting: NSColor(srgbRed: 1.0, green: 0.580, blue: 0.369, alpha: 1),
                ending: NSColor(srgbRed: 0.894, green: 0.298, blue: 0.118, alpha: 1)
            )?.draw(in: cueDot, angle: -45)

        case .darkAmber:
            NSColor(srgbRed: 0.985, green: 0.945, blue: 0.922, alpha: 1).setStroke()
            cable.stroke()
            NSColor(srgbRed: 0.992, green: 0.955, blue: 0.935, alpha: 1).setFill()
            sleeve.fill()
            NSGradient(
                starting: NSColor(srgbRed: 1.0, green: 0.620, blue: 0.322, alpha: 1),
                ending: NSColor(srgbRed: 0.922, green: 0.329, blue: 0.141, alpha: 1)
            )?.draw(in: cueDot, angle: -45)
        }

        return image
    }

    private static func drawRadialGlow(in clipPath: NSBezierPath, center: NSPoint, radius: CGFloat, color: NSColor) {
        NSGraphicsContext.saveGraphicsState()
        clipPath.addClip()
        NSGradient(starting: color, ending: color.withAlphaComponent(0))?
            .draw(fromCenter: center, radius: 0, toCenter: center, radius: radius, options: [])
        NSGraphicsContext.restoreGraphicsState()
    }

    private static func drawInnerRim(tileRect: NSRect, topAlpha: CGFloat, tint: NSColor = .white) {
        let rimPath = NSBezierPath(roundedRect: tileRect.insetBy(dx: 4, dy: 4), xRadius: 194, yRadius: 194)
        rimPath.lineWidth = 8
        tint.withAlphaComponent(topAlpha * 0.55).setStroke()
        rimPath.stroke()
    }

    private static func cgPath(from bezier: NSBezierPath) -> CGPath {
        let path = CGMutablePath()
        var points = [NSPoint](repeating: .zero, count: 3)
        for index in 0..<bezier.elementCount {
            switch bezier.element(at: index, associatedPoints: &points) {
            case .moveTo:
                path.move(to: points[0])
            case .lineTo:
                path.addLine(to: points[0])
            case .curveTo, .cubicCurveTo:
                path.addCurve(to: points[2], control1: points[0], control2: points[1])
            case .quadraticCurveTo:
                path.addQuadCurve(to: points[1], control: points[0])
            case .closePath:
                path.closeSubpath()
            @unknown default:
                break
            }
        }
        return path
    }
}
