import AppKit
func drawArt(_ art:Backdrop, in rect:NSRect) {
    NSGraphicsContext.saveGraphicsState()
    defer{ NSGraphicsContext.restoreGraphicsState() }
    let ctx=NSGraphicsContext.current!.cgContext
    ctx.clip(to:rect)
    ctx.translateBy(x:rect.minX,y:rect.minY)
    ctx.scaleBy(x:rect.width,y:rect.height)
    let colors=art.stops.map{NSColor(hex:$0)}
    func gradient(_ palette:[NSColor], _ x:CGFloat,_ y:CGFloat,_ u:CGFloat,_ v:CGFloat){
        let cg=CGGradient(colorsSpace:CGColorSpace(name:CGColorSpace.sRGB)!,colors:palette.map{$0.cgColor} as CFArray,locations:nil)!
        ctx.drawLinearGradient(cg,start:CGPoint(x:x,y:y),end:CGPoint(x:u,y:v),options:[.drawsBeforeStartLocation,.drawsAfterEndLocation])
    }
    gradient(colors,0,0,1,0.96)
    guard art.silk,colors.count==5 else{return}
    func ribbon(_ s:CGFloat,_ a:CGFloat,_ b:CGFloat,_ c:CGFloat,_ d:CGFloat,_ e:CGFloat,_ palette:[NSColor],_ direction:[CGFloat]){
        ctx.saveGState()
        ctx.move(to:CGPoint(x:0,y:s))
        ctx.addCurve(to:CGPoint(x:1,y:e), control1:CGPoint(x:a,y:b),control2:CGPoint(x:c,y:d))
        ctx.addLine(to:CGPoint(x:1,y:1));ctx.addLine(to:CGPoint(x:0,y:1));ctx.closePath();ctx.clip()
        gradient(palette,direction[0],direction[1],direction[2],direction[3])
        ctx.restoreGState()
    }
    ribbon(0.03,0.33,0.40,0.67,-0.43,-0.01,[colors[1],colors[2],colors[3],colors[4]],[0,0,1,0.15])
    ribbon(0.44,0.24,-0.21,0.73,0.46,0.02,[colors[0],colors[1],colors[2],colors[3]],[0,0.24,0.95,0.04])
    ribbon(0.58,0.30,-0.21,0.78,0.68,0.12,[colors[1],colors[2],colors[3],colors[4]],[0,0.5,1,0.45])
    ribbon(0.65,0.43,0.24,0.65,1.01,0.34,[colors[0],colors[1],colors[2],colors[3],colors[4]],[0,0.87,1,0.47])
    ribbon(0.68,0.32,1.31,0.77,0.35,0.76,[colors[1],colors[2],colors[3],colors[4]],[0.06,0.8,0.9,0.42])
    ribbon(0.75,0.29,1.41,0.81,0.30,0.97,[colors[0],colors[1],colors[2],colors[3]],[0,1,0.87,0.72])
    ribbon(0.84,0.25,1.4,0.8,0.52,1.08,[colors[0],colors[1],colors[2]],[0.15,1,1,0.95])
}
func swatch(_ b:Backdrop) -> NSImage {
    NSImage(size:NSSize(width:80,height:62),flipped:true){ r in drawArt(b,in:r);return true }
}
