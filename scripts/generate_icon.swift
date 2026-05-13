import AppKit
import Foundation

guard CommandLine.arguments.count == 2 else {
    fputs("Usage: generate_icon.swift <output.icns>\n", stderr)
    exit(2)
}

let outputURL = URL(fileURLWithPath: CommandLine.arguments[1])
let tempRoot = URL(fileURLWithPath: NSTemporaryDirectory())
    .appendingPathComponent("ChemEGETrainerIcon-\(UUID().uuidString)", isDirectory: true)
let iconsetURL = tempRoot.appendingPathComponent("AppIcon.iconset", isDirectory: true)
try FileManager.default.createDirectory(at: iconsetURL, withIntermediateDirectories: true)

let iconFiles: [(String, CGFloat)] = [
    ("icon_16x16.png", 16),
    ("icon_16x16@2x.png", 32),
    ("icon_32x32.png", 32),
    ("icon_32x32@2x.png", 64),
    ("icon_128x128.png", 128),
    ("icon_128x128@2x.png", 256),
    ("icon_256x256.png", 256),
    ("icon_256x256@2x.png", 512),
    ("icon_512x512.png", 512),
    ("icon_512x512@2x.png", 1024)
]

func drawIcon(size: CGFloat) -> NSImage {
    let image = NSImage(size: NSSize(width: size, height: size))
    image.lockFocus()
    defer { image.unlockFocus() }

    let rect = NSRect(x: 0, y: 0, width: size, height: size)
    NSGraphicsContext.current?.imageInterpolation = .high

    let bg = NSBezierPath(roundedRect: rect.insetBy(dx: size * 0.055, dy: size * 0.055), xRadius: size * 0.19, yRadius: size * 0.19)
    let bgGradient = NSGradient(colors: [
        NSColor(calibratedRed: 0.05, green: 0.50, blue: 0.72, alpha: 1),
        NSColor(calibratedRed: 0.09, green: 0.77, blue: 0.58, alpha: 1),
        NSColor(calibratedRed: 1.00, green: 0.43, blue: 0.32, alpha: 1)
    ])!
    bgGradient.draw(in: bg, angle: -38)

    let shine = NSBezierPath(ovalIn: NSRect(x: size * 0.08, y: size * 0.70, width: size * 0.34, height: size * 0.18))
    NSColor.white.withAlphaComponent(0.22).setFill()
    shine.fill()

    let shadow = NSBezierPath(roundedRect: NSRect(x: size * 0.24, y: size * 0.15, width: size * 0.50, height: size * 0.10), xRadius: size * 0.05, yRadius: size * 0.05)
    NSColor.black.withAlphaComponent(0.18).setFill()
    shadow.fill()

    let tubePath = NSBezierPath()
    tubePath.move(to: NSPoint(x: size * 0.43, y: size * 0.75))
    tubePath.line(to: NSPoint(x: size * 0.62, y: size * 0.75))
    tubePath.line(to: NSPoint(x: size * 0.62, y: size * 0.32))
    tubePath.curve(
        to: NSPoint(x: size * 0.525, y: size * 0.20),
        controlPoint1: NSPoint(x: size * 0.62, y: size * 0.25),
        controlPoint2: NSPoint(x: size * 0.58, y: size * 0.20)
    )
    tubePath.curve(
        to: NSPoint(x: size * 0.43, y: size * 0.32),
        controlPoint1: NSPoint(x: size * 0.47, y: size * 0.20),
        controlPoint2: NSPoint(x: size * 0.43, y: size * 0.25)
    )
    tubePath.close()

    NSColor.white.withAlphaComponent(0.90).setFill()
    tubePath.fill()
    NSColor(calibratedRed: 0.08, green: 0.19, blue: 0.25, alpha: 0.25).setStroke()
    tubePath.lineWidth = max(1.5, size * 0.012)
    tubePath.stroke()

    let liquidPath = NSBezierPath()
    liquidPath.move(to: NSPoint(x: size * 0.45, y: size * 0.40))
    liquidPath.curve(
        to: NSPoint(x: size * 0.60, y: size * 0.38),
        controlPoint1: NSPoint(x: size * 0.49, y: size * 0.43),
        controlPoint2: NSPoint(x: size * 0.56, y: size * 0.34)
    )
    liquidPath.line(to: NSPoint(x: size * 0.60, y: size * 0.31))
    liquidPath.curve(
        to: NSPoint(x: size * 0.525, y: size * 0.22),
        controlPoint1: NSPoint(x: size * 0.60, y: size * 0.26),
        controlPoint2: NSPoint(x: size * 0.57, y: size * 0.22)
    )
    liquidPath.curve(
        to: NSPoint(x: size * 0.45, y: size * 0.31),
        controlPoint1: NSPoint(x: size * 0.48, y: size * 0.22),
        controlPoint2: NSPoint(x: size * 0.45, y: size * 0.26)
    )
    liquidPath.close()
    NSColor(calibratedRed: 0.12, green: 0.82, blue: 0.55, alpha: 0.92).setFill()
    liquidPath.fill()

    let rim = NSBezierPath(roundedRect: NSRect(x: size * 0.38, y: size * 0.72, width: size * 0.29, height: size * 0.085), xRadius: size * 0.035, yRadius: size * 0.035)
    NSColor.white.setFill()
    rim.fill()
    NSColor(calibratedRed: 0.08, green: 0.19, blue: 0.25, alpha: 0.18).setStroke()
    rim.lineWidth = max(1, size * 0.01)
    rim.stroke()

    let highlight = NSBezierPath()
    highlight.move(to: NSPoint(x: size * 0.48, y: size * 0.69))
    highlight.line(to: NSPoint(x: size * 0.48, y: size * 0.36))
    highlight.lineWidth = max(1.2, size * 0.018)
    NSColor.white.withAlphaComponent(0.56).setStroke()
    highlight.stroke()

    let bubbles: [(CGFloat, CGFloat, CGFloat)] = [
        (0.35, 0.39, 0.035),
        (0.69, 0.57, 0.028),
        (0.64, 0.27, 0.020),
        (0.30, 0.62, 0.022)
    ]
    for bubble in bubbles {
        let bubbleRect = NSRect(
            x: size * (bubble.0 - bubble.2 / 2),
            y: size * (bubble.1 - bubble.2 / 2),
            width: size * bubble.2,
            height: size * bubble.2
        )
        NSColor.white.withAlphaComponent(0.75).setFill()
        NSBezierPath(ovalIn: bubbleRect).fill()
    }

    let letters = "EГЭ"
    let paragraph = NSMutableParagraphStyle()
    paragraph.alignment = .center
    let attributes: [NSAttributedString.Key: Any] = [
        .font: NSFont.systemFont(ofSize: size * 0.105, weight: .black),
        .foregroundColor: NSColor.white.withAlphaComponent(0.92),
        .paragraphStyle: paragraph
    ]
    letters.draw(in: NSRect(x: size * 0.18, y: size * 0.10, width: size * 0.64, height: size * 0.13), withAttributes: attributes)

    return image
}

func writePNG(_ image: NSImage, to url: URL) throws {
    guard let tiff = image.tiffRepresentation,
          let bitmap = NSBitmapImageRep(data: tiff),
          let png = bitmap.representation(using: .png, properties: [:])
    else {
        throw NSError(domain: "IconGeneration", code: 1, userInfo: [NSLocalizedDescriptionKey: "Could not create PNG"])
    }
    try png.write(to: url)
}

for (fileName, size) in iconFiles {
    try writePNG(drawIcon(size: size), to: iconsetURL.appendingPathComponent(fileName))
}

let process = Process()
process.executableURL = URL(fileURLWithPath: "/usr/bin/iconutil")
process.arguments = ["-c", "icns", iconsetURL.path, "-o", outputURL.path]
try process.run()
process.waitUntilExit()

try? FileManager.default.removeItem(at: tempRoot)

if process.terminationStatus != 0 {
    fputs("iconutil failed\n", stderr)
    exit(process.terminationStatus)
}
