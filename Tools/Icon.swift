import Cocoa
let a=NSApplication.shared
func point(_ x:CGFloat,_ y:CGFloat)->CGPoint{CGPoint(x:x,y:y)}
func mark(_ n:Int,_ inset:Bool,_ path:String)throws{
    let cx=CGContext(data:nil,width:n,height:n,bitsPerComponent:8,bytesPerRow:0,space:CGColorSpace(name:CGColorSpace.sRGB)!,bitmapInfo:CGImageAlphaInfo.premultipliedLast.rawValue)!
    cx.scaleBy(x:CGFloat(n)/1024,y:CGFloat(n)/1024)
    if inset{cx.translateBy(x:100,y:100);cx.scaleBy(x:824/1024,y:824/1024)}
    let outline=CGPath(roundedRect:CGRect(x:0,y:0,width:1024,height:1024),cornerWidth:230,cornerHeight:230,transform:nil)
    if inset{
        cx.saveGState()
        cx.setShadow(offset:CGSize(width:0,height:-23),blur:45,color:NSColor.black.withAlphaComponent(0.38).cgColor)
        cx.addPath(outline);cx.fillPath();cx.restoreGState()
    }
    cx.addPath(outline);cx.clip()
    let grad=CGGradient(colorsSpace:CGColorSpace(name:CGColorSpace.sRGB)!,colors:[NSColor(srgbRed:1,green:0.94,blue:0.66,alpha:1).cgColor,NSColor(srgbRed:1,green:0.74,blue:0.33,alpha:1).cgColor,NSColor(srgbRed:1,green:0.51,blue:0.22,alpha:1).cgColor] as CFArray,locations:nil)!
    cx.drawLinearGradient(grad,start:point(200,1024),end:point(850,0),options:[.drawsAfterEndLocation,.drawsBeforeStartLocation])
    cx.setLineJoin(.round);cx.setLineCap(.round)
    cx.setStrokeColor(NSColor(srgbRed:0.12,green:0.1,blue:0.14,alpha:1).cgColor)
    cx.setLineWidth(82)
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
        try mark(n*k,true,folder+"/CodeMuse.iconset/icon_\(n)x\(n)"+(k==1 ? "":"@2x")+".png")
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
    let bytes=try Data(contentsOf:URL(fileURLWithPath:folder+"/CodeMuse.iconset/icon_"+name+".png"))
    chunks.append(block(kind,bytes))
}
try block("icns",chunks).write(to:URL(fileURLWithPath:folder+"/CodeMuse.icns"))
