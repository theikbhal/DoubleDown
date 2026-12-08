import AppKit
let s: CGFloat = 1024
let img = NSImage(size: NSSize(width: s, height: s))
img.lockFocus()
let r = NSRect(x: 0, y: 0, width: s, height: s).insetBy(dx: 40, dy: 40)
NSGradient(colors: [.orange, NSColor(red: 0.8, green: 0.1, blue: 0.3, alpha: 1)])!
    .draw(in: NSBezierPath(roundedRect: r, xRadius: 220, yRadius: 220), angle: -90)
let a: [NSAttributedString.Key: Any] = [.font: NSFont.systemFont(ofSize: 560, weight: .black), .foregroundColor: NSColor.white]
let t = NSAttributedString(string: "⇈", attributes: a)
let z = t.size()
t.draw(at: NSPoint(x: (s - z.width) / 2, y: (s - z.height) / 2))
img.unlockFocus()
let rep = NSBitmapImageRep(data: img.tiffRepresentation!)!
try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: CommandLine.arguments[1]))
