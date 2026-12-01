// Draws assets/ios-icon.png (the Baton iOS and watch icon). Run: swift scripts/make-ios-icon.swift assets/ios-icon.png
import AppKit
import CoreGraphics

// Baton app icon: a conductor's baton on the boot-logo black, with a teal motion arc.
let size = 1024
let out = CommandLine.arguments[1]

let space = CGColorSpace(name: CGColorSpace.sRGB)!
// noneSkipLast = no alpha channel, as App Store icons require.
let ctx = CGContext(data: nil, width: size, height: size, bitsPerComponent: 8, bytesPerRow: 0,
                    space: space, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!
func rgb(_ hex: UInt32) -> CGColor {
    CGColor(srgbRed: CGFloat((hex >> 16) & 0xff) / 255, green: CGFloat((hex >> 8) & 0xff) / 255,
            blue: CGFloat(hex & 0xff) / 255, alpha: 1)
}

// Background.
ctx.setFillColor(rgb(0x0B0C10))
ctx.fill(CGRect(x: 0, y: 0, width: size, height: size))

// Coordinates: origin bottom-left. The baton runs from the handle (lower left) to the tip (upper right).
let handle = CGPoint(x: 262, y: 262)
let tip = CGPoint(x: 650, y: 650)

// Motion arc behind the tip, in the app's teal.
ctx.setStrokeColor(rgb(0x3FA58A))
ctx.setLineWidth(44)
ctx.setLineCap(.round)
ctx.addArc(center: handle, radius: 625, startAngle: .pi * 0.16, endAngle: .pi * 0.34, clockwise: false)
ctx.strokePath()
ctx.setStrokeColor(rgb(0x2E6B57))
ctx.setLineWidth(30)
ctx.addArc(center: handle, radius: 715, startAngle: .pi * 0.20, endAngle: .pi * 0.30, clockwise: false)
ctx.strokePath()

// Tapered shaft: a long thin triangle-ish shape from handle to tip.
let dx = tip.x - handle.x, dy = tip.y - handle.y
let len = (dx * dx + dy * dy).squareRoot()
let ux = dx / len, uy = dy / len          // along the baton
let px = -uy, py = ux                     // perpendicular
func pt(_ along: CGFloat, _ across: CGFloat) -> CGPoint {
    CGPoint(x: handle.x + ux * along + px * across, y: handle.y + uy * along + py * across)
}
let shaft = CGMutablePath()
shaft.move(to: pt(40, 32))
shaft.addLine(to: pt(len, 9))
shaft.addArc(center: pt(len, 0), radius: 9, startAngle: atan2(py, px), endAngle: atan2(-py, -px), clockwise: true)
shaft.addLine(to: pt(40, -32))
shaft.closeSubpath()
ctx.setFillColor(rgb(0xF2F3F5))
ctx.addPath(shaft)
ctx.fillPath()

// Handle: a rounded cork grip.
let grip = CGMutablePath()
let gripLen: CGFloat = 170
grip.addEllipse(in: CGRect(x: -66, y: -66, width: 132, height: 132))
var t = CGAffineTransform(translationX: handle.x, y: handle.y).rotated(by: atan2(uy, ux))
ctx.addPath(grip.copy(using: &t)!)
ctx.setFillColor(rgb(0xF2F3F5))
ctx.fillPath()
let collar = CGPath(roundedRect: CGRect(x: 0, y: -46, width: gripLen, height: 92), cornerWidth: 46, cornerHeight: 46, transform: &t)
ctx.addPath(collar)
ctx.fillPath()

let image = ctx.makeImage()!
let rep = NSBitmapImageRep(cgImage: image)
try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: out))
print("wrote \(out)")
