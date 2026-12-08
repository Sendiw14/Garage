// Draws the two original app icon candidates (plan 3.3) in light, dark and tinted appearances.
// Usage: swift Scripts/make_icons.swift <output folder>
import AppKit

let output = URL(filePath: CommandLine.arguments[1])
try FileManager.default.createDirectory(at: output, withIntermediateDirectories: true)

func color(_ hex: UInt32) -> CGColor {
  CGColor(
    srgbRed: CGFloat(hex >> 16 & 0xFF) / 255, green: CGFloat(hex >> 8 & 0xFF) / 255, blue: CGFloat(hex & 0xFF) / 255,
    alpha: 1)
}

struct Appearance {
  var name: String
  var background: UInt32
  var ink: UInt32
  var accent: UInt32
}

let appearances = [
  Appearance(name: "light", background: 0xF7F7F3, ink: 0x121416, accent: 0xF45124),
  Appearance(name: "dark", background: 0x191C20, ink: 0xF2F3F1, accent: 0xF45124),
  Appearance(name: "tinted", background: 0x000000, ink: 0xFFFFFF, accent: 0xB4B4B4),
]

/// Three garage-door slats under a roof line.
func doorMark(_ context: CGContext, _ look: Appearance) {
  context.setStrokeColor(color(look.ink))
  context.setLineWidth(64)
  context.setLineCap(.round)
  context.setLineJoin(.round)
  context.move(to: CGPoint(x: 192, y: 610))
  context.addLine(to: CGPoint(x: 512, y: 820))
  context.addLine(to: CGPoint(x: 832, y: 610))
  context.strokePath()
  for (index, y) in [CGFloat(500), 372, 244].enumerated() {
    context.setStrokeColor(color(index == 2 ? look.accent : look.ink))
    context.move(to: CGPoint(x: 252, y: y))
    context.addLine(to: CGPoint(x: 772, y: y))
    context.strokePath()
  }
}

/// A geometric G with the orange period of the wordmark.
func monogram(_ context: CGContext, _ look: Appearance) {
  context.setStrokeColor(color(look.ink))
  context.setLineWidth(96)
  context.setLineCap(.butt)
  context.addArc(center: CGPoint(x: 478, y: 512), radius: 262, startAngle: .pi / 4, endAngle: 0, clockwise: false)
  context.strokePath()
  context.setFillColor(color(look.ink))
  context.fill(CGRect(x: 486, y: 464, width: 302, height: 96))
  context.setFillColor(color(look.accent))
  context.fill(CGRect(x: 800, y: 202, width: 108, height: 108))
}

for (mark, draw) in [("door", doorMark), ("monogram", monogram)] {
  for look in appearances {
    let context = CGContext(
      data: nil, width: 1024, height: 1024, bitsPerComponent: 8, bytesPerRow: 0,
      space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!
    context.setFillColor(color(look.background))
    context.fill(CGRect(x: 0, y: 0, width: 1024, height: 1024))
    draw(context, look)
    let data = NSBitmapImageRep(cgImage: context.makeImage()!).representation(using: .png, properties: [:])!
    try data.write(to: output.appending(path: "icon-\(mark)-\(look.name).png"))
  }
}
