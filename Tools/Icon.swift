import Cocoa

// A graphite tile and two sheets, like TinPDF, with a cyan code sheet for TinCedor.
let sRGB = CGColorSpace(name: CGColorSpace.sRGB)!

func color(_ hex: Int, alpha: CGFloat = 1) -> CGColor {
    let channels = [16, 8, 0].map { CGFloat((hex >> $0) & 255) / 255 }
    return CGColor(colorSpace: sRGB, components: channels + [alpha])!
}

func mark(_ n: Int, _ dock: Bool, _ path: String) throws {
    let ctx = CGContext(data: nil, width: n, height: n, bitsPerComponent: 8, bytesPerRow: 0,
                        space: sRGB, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    // The toolbar mark fills its frame. Dock icons include the standard transparent margin.
    let scale = CGFloat(n) / (dock ? 1024 : 840)
    let compact = n <= 32 || !dock
    ctx.scaleBy(x: scale, y: scale)
    if !dock { ctx.translateBy(x: -92, y: -92) }

    func sheet(_ rect: CGRect, radius: CGFloat, top: Int, bottom: Int, base: Bool = false) {
        let shape = CGPath(roundedRect: rect, cornerWidth: radius, cornerHeight: radius, transform: nil)
        if n >= 64 && (!base || dock) {
            ctx.saveGState()
            ctx.setShadow(offset: CGSize(width: 0, height: -10 * scale), blur: 21 * scale,
                          color: color(0x000000, alpha: base ? 0.36 : 0.22))
            ctx.addPath(shape)
            ctx.setFillColor(color(bottom))
            ctx.fillPath()
            ctx.restoreGState()
        }
        ctx.saveGState()
        ctx.addPath(shape)
        ctx.clip()
        // Use solid strips to avoid dither noise that inflates the Retina PNGs.
        let dx = rect.width * 0.46, dy = -rect.height
        let length = hypot(dx, dy)
        let start = color(top).components!, end = color(bottom).components!
        ctx.translateBy(x: rect.minX + 0.27 * rect.width, y: rect.maxY)
        ctx.rotate(by: atan2(dy, dx))
        ctx.setShouldAntialias(false)
        let extent = hypot(rect.width, rect.height)
        for i in 0...255 {
            let t = CGFloat(i) / 255
            func channel(_ c: Int) -> CGFloat { start[c] + (end[c] - start[c]) * t }
            ctx.setFillColor(red: channel(0), green: channel(1), blue: channel(2), alpha: 1)
            let left = i == 0 ? -extent : length * CGFloat(i) / 256
            let right = i == 255 ? extent : length * CGFloat(i + 1) / 256
            ctx.fill(CGRect(x: left, y: -extent, width: right - left + 0.5, height: 2 * extent))
        }
        ctx.restoreGState()

        // Keep the rim visible against a dark Dock even at 1x.
        ctx.addPath(shape)
        ctx.setStrokeColor(color(0xFFFFFF, alpha: base ? 0.34 : 0.23))
        ctx.setLineWidth(max(3, (base ? 0.85 : 0.42) / scale))
        ctx.strokePath()
    }

    sheet(CGRect(x: 92, y: 92, width: 840, height: 840), radius: 190,
          top: 0x404D57, bottom: 0x0E1115, base: true)
    ctx.saveGState()
    ctx.translateBy(x: 464, y: 540)
    ctx.rotate(by: 0.21)
    sheet(CGRect(x: -218, y: -265, width: 410, height: 520), radius: 56,
          top: 0x45BDBE, bottom: 0x164779)
    ctx.restoreGState()

    // Give the code symbol extra room in the smallest representations.
    ctx.translateBy(x: compact ? 538 : 557, y: 478)
    if compact { ctx.scaleBy(x: 1.14, y: 1.06) }
    sheet(CGRect(x: -234, y: -260, width: 468, height: 520), radius: 56,
          top: 0xA4FFF3, bottom: 0x35B8FA)
    ctx.setLineJoin(.round)
    ctx.setLineCap(.round)
    ctx.setLineWidth(n == 16 ? 57 : (compact ? 49 : 45))
    ctx.setStrokeColor(color(0x0D2B3B))
    for side: CGFloat in [-1, 1] {
        ctx.move(to: CGPoint(x: side * 108, y: 76))
        ctx.addLine(to: CGPoint(x: side * 179, y: 0))
        ctx.addLine(to: CGPoint(x: side * 108, y: -76))
    }
    ctx.move(to: CGPoint(x: -36, y: -128))
    ctx.addLine(to: CGPoint(x: 36, y: 128))
    ctx.strokePath()

    let rep = NSBitmapImageRep(cgImage: ctx.makeImage()!)
    try rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: path))
}

let folder=CommandLine.arguments[1]
for n in [16,32,128,256,512] {
    for k in 1...2 {
        try mark(n*k,true,folder+"/TinCedor.iconset/icon_\(n)x\(n)"+(k==1 ? "":"@2x")+".png")
    }
}
try mark(128,false,folder+"/Mark.png")
func block(_ kind:String,_ payload:Data)->Data {
    var result = Data(kind.utf8)
    var size=UInt32(payload.count+8).bigEndian
    withUnsafeBytes(of:&size){result.append(contentsOf:$0)}
    result.append(payload)
    return result
}
var chunks=Data()
for (kind,name) in [("icp4","16x16"),("ic11","16x16@2x"),("icp5","32x32"),("ic12","32x32@2x"),("ic07","128x128"),("ic13","128x128@2x"),("ic08","256x256"),("ic14","256x256@2x"),("ic09","512x512"),("ic10","512x512@2x")]{
    let bytes=try Data(contentsOf:URL(fileURLWithPath:folder+"/TinCedor.iconset/icon_"+name+".png"))
    chunks.append(block(kind,bytes))
}
try block("icns",chunks).write(to:URL(fileURLWithPath:folder+"/TinCedor.icns"))
