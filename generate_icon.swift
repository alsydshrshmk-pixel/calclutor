import AppKit

let size = 1024
let rep = NSBitmapImageRep(
    bitmapDataPlanes: nil,
    pixelsWide: size,
    pixelsHigh: size,
    bitsPerSample: 8,
    samplesPerPixel: 4,
    hasAlpha: true,
    isPlanar: false,
    colorSpaceName: .deviceRGB,
    bytesPerRow: 0,
    bitsPerPixel: 0
)!

NSGraphicsContext.saveGraphicsState()
NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)

let rect = NSRect(x: 0, y: 0, width: size, height: size)
NSColor(calibratedRed: 0.11, green: 0.11, blue: 0.12, alpha: 1.0).setFill()
rect.fill()

// Screen at top (y is bottom-up in AppKit)
let screenRect = NSRect(x: 96, y: 744, width: 832, height: 200)
NSColor(calibratedRed: 0.04, green: 0.04, blue: 0.05, alpha: 1.0).setFill()
NSBezierPath(roundedRect: screenRect, xRadius: 36, yRadius: 36).fill()

let btnR: CGFloat = 76
let startX: CGFloat = 176
let topRowY: CGFloat = 634
let gapX: CGFloat = 224
let gapY: CGFloat = 170

for r in 0..<4 {
    for c in 0..<4 {
        if r == 3 && c == 1 { continue }
        let cx = startX + CGFloat(c) * gapX
        let cy = topRowY - CGFloat(r) * gapY

        if c == 3 {
            NSColor(calibratedRed: 1.0, green: 0.62, blue: 0.04, alpha: 1.0).setFill()
        } else if r == 0 && c < 3 {
            NSColor(calibratedRed: 0.65, green: 0.65, blue: 0.65, alpha: 1.0).setFill()
        } else {
            NSColor(calibratedRed: 0.23, green: 0.23, blue: 0.24, alpha: 1.0).setFill()
        }

        if r == 3 && c == 0 {
            let zeroRect = NSRect(x: cx - btnR, y: cy - btnR, width: gapX + btnR * 2, height: btnR * 2)
            NSBezierPath(roundedRect: zeroRect, xRadius: btnR, yRadius: btnR).fill()
        } else {
            let ovalRect = NSRect(x: cx - btnR, y: cy - btnR, width: btnR * 2, height: btnR * 2)
            NSBezierPath(ovalIn: ovalRect).fill()
        }
    }
}

NSGraphicsContext.restoreGraphicsState()

if let data = rep.representation(using: .png, properties: [:]) {
    let outURL = URL(fileURLWithPath: "Assets.xcassets/AppIcon.appiconset/AppIcon.png")
    try data.write(to: outURL)
    print("Generated AppIcon.png")
}
