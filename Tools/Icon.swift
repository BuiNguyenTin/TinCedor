import Cocoa
let a=NSApplication.shared
func point(_ x:CGFloat,_ y:CGFloat)->CGPoint{CGPoint(x:x,y:y)}
func mark(_ n:Int,_ inset:Bool,_ path:String)throws{
    let cx=CGContext(data:nil,width:n,height:n,bitsPerComponent:8,bytesPerRow:0,space:CGColorSpace(name:CGColorSpace.sRGB)!,bitmapInfo:CGImageAlphaInfo.premultipliedLast.rawValue)!
    cx.scaleBy(x:CGFloat(n)/1024,y:CGFloat(n)/1024)
    if inset{cx.translateBy(x:100,y:100);cx.scaleBy(x:824/1024,y:824/1024)}
    let outline=CGPath(roundedRect:CGRect(x:0,y:0,width:1024,height:1024),cornerWidth:230,cornerHeight:230,transform:nil)
    if inset && n >= 64 {
        // Shadow parameters are in device pixels and must fit the transparent margin.
        let scale = CGFloat(n) / 1024
        cx.saveGState()
        cx.setShadow(offset:CGSize(width:0,height:-14*scale),blur:32*scale,color:NSColor.black.withAlphaComponent(0.28).cgColor)
        cx.addPath(outline);cx.fillPath();cx.restoreGState()
    }
    cx.addPath(outline);cx.clip()
    // Deterministic gradient stops compress well at Retina sizes.
    cx.saveGState()
    cx.translateBy(x:200,y:1024)
    cx.rotate(by:atan2(-1024.0,650.0))
    cx.setShouldAntialias(false)
    for i in -1...255 {
        let t=CGFloat(max(i,0))/255
        // Pale mint to cyan to sky blue. Keep the lower edge bright on a dark Dock.
        let red = t < 0.5 ? 0.72-t*0.88 : 0.28+(t-0.5)*0.05
        let green = t < 0.5 ? 1-t*0.14 : 0.93-(t-0.5)*0.52
        let blue = t < 0.5 ? 0.88+t*0.08 : 0.92+(t-0.5)*0.16
        cx.setFillColor(red:red,green:green,blue:blue,alpha:1)
        cx.fill(CGRect(x:i<0 ? -2048:CGFloat(i)*4.74,y:-2048,width:(i<0 || i==255) ? 2050:5.0,height:4096))
    }
    cx.restoreGState()
    // The clip keeps the light rim inside the silhouette, including at 16 pt.
    cx.setStrokeColor(red:0.92,green:1,blue:1,alpha:0.78)
    cx.setLineWidth(n <= 32 ? 76 : 38)
    cx.addPath(outline);cx.strokePath()
    cx.setLineJoin(.round);cx.setLineCap(.round)
    cx.setStrokeColor(red:0.035,green:0.137,blue:0.259,alpha:1)
    cx.setLineWidth(n <= 32 ? 102 : 90)
    cx.addLines(between:[point(308,676),point(148,512),point(308,348)])
    cx.strokePath()
    cx.addLines(between:[point(716,676),point(876,512),point(716,348)])
    cx.strokePath()
    cx.addLines(between:[point(430,235),point(594,789)])
    cx.strokePath()
    let rep=NSBitmapImageRep(cgImage:cx.makeImage()!)
    try rep.representation(using:.png,properties:[:])!.write(to:URL(fileURLWithPath:path))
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
