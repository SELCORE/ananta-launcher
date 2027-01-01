// swift Icon/draw.swift -> Icon/AppIcon.icns   Our own drawing: an infinity sign, nothing from the game.
import AppKit

func draw(_ size: CGFloat) -> NSBitmapImageRep {
    let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: Int(size), pixelsHigh: Int(size), bitsPerSample: 8, samplesPerPixel: 4,
                               hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
    let c = NSGraphicsContext.current!.cgContext, space = CGColorSpace(name: CGColorSpace.sRGB)!
    func color(_ r: CGFloat, _ g: CGFloat, _ b: CGFloat, _ a: CGFloat = 1) -> CGColor { CGColor(colorSpace: space, components: [r, g, b, a])! }
    func gradient(_ a: CGColor, _ b: CGColor) -> CGGradient { CGGradient(colorsSpace: space, colors: [a, b] as CFArray, locations: nil)! }
    c.scaleBy(x: size / 1024, y: size / 1024)

    c.addPath(CGPath(roundedRect: CGRect(x: 100, y: 100, width: 824, height: 824), cornerWidth: 185, cornerHeight: 185, transform: nil))
    c.clip()
    c.drawLinearGradient(gradient(color(0.13, 0.16, 0.42), color(0.03, 0.03, 0.12)), start: CGPoint(x: 300, y: 924), end: CGPoint(x: 700, y: 100), options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
    c.drawRadialGradient(gradient(color(0.16, 0.45, 1, 0.55), color(0.16, 0.45, 1, 0)), startCenter: CGPoint(x: 512, y: 512), startRadius: 0,
                         endCenter: CGPoint(x: 512, y: 512), endRadius: 430, options: [])

    // the curve x = a cos t / (1 + sin² t), y = x sin t, a little taller than it really is
    func point(_ t: CGFloat) -> CGPoint {
        let d = 1 + sin(t) * sin(t), x = 300 * cos(t) / d
        return CGPoint(x: 512 + x, y: 512 + x * sin(t) * 1.32)
    }
    func stroke(_ from: CGFloat, _ to: CGFloat, _ width: CGFloat) -> CGPath {
        let p = CGMutablePath()
        p.move(to: point(from))
        for i in 1...200 { p.addLine(to: point(from + (to - from) * CGFloat(i) / 200)) }
        if to - from > 6 { p.closeSubpath() }
        return p.copy(strokingWithWidth: width, lineCap: .butt, lineJoin: .round, miterLimit: 1)
    }
    func fill(_ path: CGPath) {
        c.saveGState(); c.addPath(path); c.clip()
        c.drawLinearGradient(gradient(color(0.2, 0.42, 1), color(0.45, 0.93, 1)), start: CGPoint(x: 200, y: 400), end: CGPoint(x: 824, y: 624), options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
        c.restoreGState()
    }
    fill(stroke(0, 2 * .pi, 92))
    // one strand passes over the other in the middle
    c.saveGState()
    c.addPath(stroke(0, 2 * .pi, 92)); c.clip()
    c.addPath(stroke(.pi / 2 - 0.3, .pi / 2 + 0.3, 132)); c.setFillColor(color(0.06, 0.12, 0.36)); c.fillPath()
    c.restoreGState()
    fill(stroke(.pi / 2 - 0.36, .pi / 2 + 0.36, 92))
    return rep
}

let folder = URL(fileURLWithPath: CommandLine.arguments[0]).deletingLastPathComponent(), set = FileManager.default.temporaryDirectory.appending(path: "AppIcon-\(getpid()).iconset")
try FileManager.default.createDirectory(at: set, withIntermediateDirectories: true)
for s in [16, 32, 128, 256, 512] {
    try draw(CGFloat(s)).representation(using: .png, properties: [:])!.write(to: set.appending(path: "icon_\(s)x\(s).png"))
    try draw(CGFloat(s * 2)).representation(using: .png, properties: [:])!.write(to: set.appending(path: "icon_\(s)x\(s)@2x.png"))
}
let tool = try Process.run(URL(fileURLWithPath: "/usr/bin/iconutil"), arguments: ["-c", "icns", set.path, "-o", folder.appending(path: "AppIcon.icns").path])
tool.waitUntilExit()
try FileManager.default.removeItem(at: set)
exit(tool.terminationStatus)
