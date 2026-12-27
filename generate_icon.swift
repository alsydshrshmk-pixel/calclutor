import AppKit

let size: CGFloat = 1024
let rep = NSBitmapImageRep(
    bitmapDataPlanes: nil,
    pixelsWide: Int(size),
    pixelsHigh: Int(size),
    bitsPerSample: 8,
    samplesPerPixel: 3,
    hasAlpha: false,
    isPlanar: false,
    colorSpaceName: .deviceRGB,
    bytesPerRow: 0,
    bitsPerPixel: 0
)!

NSGraphicsContext.saveGraphicsState()
let context = NSGraphicsContext(bitmapImageRep: rep)
NSGraphicsContext.current = context

let rect = NSRect(x: 0, y: 0, width: size, height: size)

// 1. Background Gradient (iOS Silver Style)
let bgGradient = NSGradient(starting: NSColor(calibratedRed: 0.886, green: 0.886, blue: 0.906, alpha: 1.0),
                           ending: NSColor(calibratedRed: 0.788, green: 0.788, blue: 0.816, alpha: 1.0))!
bgGradient.draw(in: rect, angle: -90)

// 2. Calculator Body (Dark Charcoal Rounded Rect)
let bodyW = size * 0.56
let bodyH = size * 0.68
let bodyRect = NSRect(x: (size - bodyW) / 2, y: (size - bodyH) / 2, width: bodyW, height: bodyH)
let bodyGradient = NSGradient(starting: NSColor(calibratedRed: 0.165, green: 0.165, blue: 0.176, alpha: 1.0),
                              ending: NSColor(calibratedRed: 0.106, green: 0.106, blue: 0.114, alpha: 1.0))!
let bodyPath = NSBezierPath(roundedRect: bodyRect, xRadius: 80, yRadius: 80)
bodyPath.addClip()
bodyGradient.draw(in: bodyRect, angle: -90)

// 3. Display Bar
let dispW = bodyW * 0.82
let dispH: CGFloat = 54
let dispRect = NSRect(x: bodyRect.minX + (bodyW - dispW) / 2, y: bodyRect.maxY - 130, width: dispW, height: dispH)
NSColor(calibratedRed: 0.588, green: 0.588, blue: 0.608, alpha: 1.0).setFill()
NSBezierPath(roundedRect: dispRect, xRadius: 12, yRadius: 12).fill()

// 4. 3x3 Grid of Circular Dots
let dotR: CGFloat = 28
let gridTop = dispRect.minY - 70
let gridLeft = bodyRect.minX + (bodyW - (2 * 110 + 2 * dotR)) / 2 + dotR
let gapX: CGFloat = 110
let gapY: CGFloat = 110

for r in 0..<3 {
    for c in 0..<3 {
        let cx = gridLeft + CGFloat(c) * gapX
        let cy = gridTop - CGFloat(r) * gapY
        let dotRect = NSRect(x: cx - dotR, y: cy - dotR, width: dotR * 2, height: dotR * 2)
        
        if c < 2 {
            NSColor(calibratedRed: 0.949, green: 0.949, blue: 0.969, alpha: 1.0).setFill()
        } else {
            NSColor(calibratedRed: 1.0, green: 0.624, blue: 0.039, alpha: 1.0).setFill()
        }
        NSBezierPath(ovalIn: dotRect).fill()
    }
}

NSGraphicsContext.restoreGraphicsState()

if let data = rep.representation(using: .png, properties: [:]) {
    let outURL = URL(fileURLWithPath: "Assets.xcassets/AppIcon.appiconset/AppIcon.png")
    try? FileManager.default.createDirectory(at: outURL.deletingLastPathComponent(), withIntermediateDirectories: true)
    try data.write(to: outURL)
    print("Generated Exact iOS Calculator AppIcon.png")
}
