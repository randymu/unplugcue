// Copyright (c) 2026 randymu
import AppKit

guard CommandLine.arguments.count == 2 else { fatalError("Pass the output directory") }
let directory = URL(fileURLWithPath: CommandLine.arguments[1], isDirectory: true)
try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
let width: CGFloat = 760
let height: CGFloat = 620

for scale in [1, 2] {
    guard let bitmap = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: Int(width) * scale,
        pixelsHigh: Int(height) * scale, bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true,
        isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0),
        let context = NSGraphicsContext(bitmapImageRep: bitmap) else { fatalError("Cannot draw background") }
    bitmap.size = NSSize(width: width, height: height)
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = context
    context.cgContext.scaleBy(x: CGFloat(scale), y: CGFloat(scale))
    NSColor(calibratedRed: 0.98, green: 0.97, blue: 0.95, alpha: 1).setFill()
    NSRect(x: 0, y: 0, width: width, height: height).fill()

    func text(_ value: String, top: CGFloat, size: CGFloat, weight: NSFont.Weight, color: NSColor) {
        let paragraph = NSMutableParagraphStyle()
        paragraph.alignment = .center
        let attributes: [NSAttributedString.Key: Any] = [
            .font: NSFont.systemFont(ofSize: size, weight: weight), .foregroundColor: color,
            .paragraphStyle: paragraph
        ]
        (value as NSString).draw(in: NSRect(x: 30, y: height - top - size * 1.6,
                                          width: width - 60, height: size * 1.6), withAttributes: attributes)
    }
    let ink = NSColor(calibratedRed: 0.16, green: 0.20, blue: 0.20, alpha: 1)
    let muted = NSColor(calibratedRed: 0.38, green: 0.42, blue: 0.42, alpha: 1)
    text("UnplugCue", top: 25, size: 34, weight: .semibold, color: ink)
    text("Drag UnplugCue to Applications to install", top: 82, size: 17, weight: .medium, color: ink)
    text("将 UnplugCue 拖到“应用程序”完成安装", top: 111, size: 16, weight: .regular, color: muted)

    let divider = NSBezierPath()
    divider.move(to: NSPoint(x: 80, y: height - 335))
    divider.line(to: NSPoint(x: 680, y: height - 335))
    NSColor(calibratedWhite: 0.85, alpha: 1).setStroke()
    divider.lineWidth = 1
    divider.stroke()
    text("macOS 14+  ·  Apple Silicon + Intel  ·  randymu", top: 506, size: 11, weight: .regular, color: muted)
    NSGraphicsContext.restoreGraphicsState()
    let filename = scale == 1 ? "Installer.png" : "Installer@2x.png"
    try bitmap.representation(using: .png, properties: [:])!.write(to: directory.appendingPathComponent(filename))
}
