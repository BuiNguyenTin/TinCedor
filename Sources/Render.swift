import AppKit
import ImageIO
import UniformTypeIdentifiers

enum TinCedorError:LocalizedError {
    case message(String)
    var errorDescription:String? {switch self{case .message(let s):return s}}
}

struct TextRow { let y:CGFloat; let height:CGFloat; let number:Int }
final class Layout {
    let doc:Snippet
    let rich:NSAttributedString
    let storage:NSTextStorage
    let manager:NSLayoutManager
    let container:NSTextContainer
    let size:NSSize
    let panel:NSRect
    let content:NSRect
    let rows:[TextRow]
    let step:CGFloat
    init(_ snippet:Snippet,reusing previous:Layout?=nil){
        doc=snippet
        let s=snippet.style
        // Colorless frame edits and export settings cannot change line wrapping.
        if let old=previous {
            let a=old.doc.style
            if old.doc.code.utf8.elementsEqual(snippet.code.utf8),old.doc.lang==snippet.lang,
               a.fontName==s.fontName,a.fontSize==s.fontSize,a.spacing==s.spacing,
               a.themeName==s.themeName,a.overrides==s.overrides,a.numbers==s.numbers,
               a.width==s.width,a.automatic==s.automatic,a.padding==s.padding,
               a.dots==s.dots,a.caption==s.caption,a.start==s.start,
               old.doc.title.isEmpty==snippet.title.isEmpty {
                rich=old.rich;storage=old.storage;manager=old.manager;container=old.container
                panel=old.panel;size=old.size;content=old.content;rows=old.rows;step=old.step
                return
            }
        }
        manager=NSLayoutManager()
        container=NSTextContainer()
        let attr=Syntax.shared.rich(snippet.code,snippet.lang,s)
        rich=attr
        let st=NSTextStorage(attributedString:attr)
        storage=st
        let text=snippet.code as NSString
        let rowH=ceil(s.fontSize*s.spacing)
        step=rowH
        var indices=[0]
        for i in 0..<text.length where text.character(at:i)==10 {indices.append(i+1)}
        let margin=ceil(max(18,s.fontSize*1.15))
        let digits=String(max(99,s.start+indices.count-1)).count
        let gutter=s.numbers ? ceil(CGFloat(digits)*s.fontSize*0.64+s.fontSize*1.0) : 0
        let offset=(s.dots || (s.caption && !snippet.title.isEmpty)) ? max(50,margin+30) : margin
        let horizontal=s.padding*2+margin*2+gutter
        let w = s.automatic ? ceil(min(2400,max(400,attr.size().width+horizontal+6))) : s.width
        let width=max(64,w-horizontal)
        container.size=NSSize(width:width,height:CGFloat.greatestFiniteMagnitude)
        container.lineFragmentPadding=0
        container.lineBreakMode = .byCharWrapping
        manager.usesFontLeading=false
        manager.addTextContainer(container)
        st.addLayoutManager(manager)
        manager.ensureLayout(for:container)
        let used=manager.usedRect(for:container)
        var starts:[CGFloat]=[]
        for i in indices {
            if i>=text.length { starts.append(ceil(used.maxY)); continue }
            let glyph=manager.glyphIndexForCharacter(at:i)
            let rect=manager.lineFragmentRect(forGlyphAt:glyph,effectiveRange:nil)
            starts.append(rect.minY)
        }
        let h=ceil(max(used.maxY,(starts.last ?? 0)+rowH,rowH))
        var lines:[TextRow]=[]
        for (i,y) in starts.enumerated(){
            let bottom=(i+1<starts.count ? starts[i+1]:h)
            lines.append(TextRow(y:y,height:max(rowH,bottom-y),number:s.start+i))
        }
        rows=lines
        let left=s.padding+margin+gutter
        content=NSRect(x:left,y:s.padding+offset,width:width,height:h)
        size=NSSize(width:max(w,width+horizontal),height:content.maxY+margin+s.padding)
        panel=NSRect(origin:.zero,size:size).insetBy(dx:s.padding,dy:s.padding)
    }
    func draw(includeText:Bool=true,dirty:NSRect?=nil, page:PageSlice?=nil,photoPixels:Int=1440) {
        let s=doc.style
        let offset=page?.top ?? 0
        let size=page?.size ?? self.size
        let panel=NSRect(origin:.zero,size:size).insetBy(dx:s.padding,dy:s.padding)
        let t=s.theme
        if s.backdrop == -4,let photo=doc.photo {photo.draw(in:NSRect(origin:.zero,size:size),style:s,maxPixels:photoPixels)}
        else if let b=s.background {drawArt(b,in:NSRect(origin:.zero,size:size))}
        let path=NSBezierPath(roundedRect:panel,xRadius:s.radius,yRadius:s.radius)
        NSGraphicsContext.saveGraphicsState()
        if s.shadow {
            let shadow=NSShadow()
            shadow.shadowBlurRadius=min(36,s.padding*0.54)
            shadow.shadowOffset=NSSize(width:0,height:NSGraphicsContext.current?.isDrawingToScreen == true ? min(14,s.padding*0.23) : -min(14,s.padding*0.23))
            shadow.shadowColor=NSColor.black.withAlphaComponent(0.44)
            shadow.set()
        }
        t.bg.setFill();path.fill()
        NSGraphicsContext.restoreGraphicsState()
        NSGraphicsContext.saveGraphicsState()
        defer{NSGraphicsContext.restoreGraphicsState()}
        path.addClip()
        t.fg.withAlphaComponent(0.12).setStroke()
        path.lineWidth=2;path.stroke()
        let y=panel.minY+26
        if s.dots {
            for (i,color) in ["FF6159","FFBD43","28CA44"].enumerated(){
                NSColor(hex:color).setFill()
                NSBezierPath(ovalIn:NSRect(x:panel.minX+20+CGFloat(i*21),y:y-6,width:12,height:12)).fill()
            }
        }
        if s.caption && !doc.title.isEmpty {
            let edge:CGFloat=s.dots ? 86:18
            let para=NSMutableParagraphStyle()
            para.alignment = .center;para.lineBreakMode = .byTruncatingMiddle
            let r=NSRect(x:panel.minX+edge,y:y-10,width:max(0,panel.width-2*edge),height:22)
            (doc.title as NSString).draw(in:r,withAttributes:[.font:NSFont.systemFont(ofSize:15,weight:.medium),.foregroundColor:t.fg.withAlphaComponent(0.70),.paragraphStyle:para])
        }
        let nums=NSFont.monospacedDigitSystemFont(ofSize:s.fontSize*0.84,weight:.regular)
        let numberAttrs:[NSAttributedString.Key:Any]=[.font:nums,.foregroundColor:t.fg.withAlphaComponent(0.46)]
        let end=page?.bottom ?? content.height
        for row in rows {
            if row.y>=end { break }
            if row.y+row.height<=offset {continue}
            let top=content.minY+max(row.y,offset)-offset
            let visibleHeight=min(end,row.y+row.height)-max(offset,row.y)
            if let dirty=dirty,top>dirty.maxY || top+row.height<dirty.minY{continue}
            if !s.lines.isEmpty && s.emphasized(row.number){
                t.fg.withAlphaComponent(0.09).setFill()
                NSRect(x:panel.minX,y:top,width:panel.width,height:visibleHeight).fill()
                NSColor(hex:t.colors[4]).setFill()
                NSRect(x:panel.minX,y:top,width:3,height:visibleHeight).fill()
            }
            if s.numbers && row.y>=offset {
                let str=String(row.number) as NSString
                let wh=str.size(withAttributes:numberAttrs)
                str.draw(at:NSPoint(x:content.minX-s.fontSize-wh.width,y:top+(step-wh.height)*0.5),withAttributes:numberAttrs)
            }
        }
        if includeText{
            let range=page?.glyphs ?? manager.glyphRange(for:container)
            manager.drawGlyphs(forGlyphRange:range,at:NSPoint(x:content.minX,y:content.minY-offset))
        }
    }
    func imageData(_ kind:FileKind,scale:Int)throws->Data {
        try autoreleasepool { try encodeImage(kind,scale:scale) }
    }
    private func encodeImage(_ kind:FileKind,scale:Int)throws->Data {
        let w=Int(size.width)*scale, h=Int(size.height)*scale
        guard (1...4).contains(scale), w<=24000,h<=32000,w*h<=48_000_000,
            let ctx=CGContext(data:nil,width:w,height:h,bitsPerComponent:8,bytesPerRow:0,space:CGColorSpace(name:CGColorSpace.sRGB)!,bitmapInfo:CGImageAlphaInfo.premultipliedLast.rawValue)
        else{throw TinCedorError.message("This image is too large. Lower the export scale or shorten your snippet.")}
        NSGraphicsContext.saveGraphicsState()
        ctx.translateBy(x:0,y:CGFloat(h))
        ctx.scaleBy(x:CGFloat(scale),y:-CGFloat(scale))
        NSGraphicsContext.current=NSGraphicsContext(cgContext:ctx,flipped:true)
        if kind == .jpg {
            NSColor.white.setFill(); NSRect(origin:.zero,size:size).fill()
        }
        draw(photoPixels:max(w,h))
        NSGraphicsContext.restoreGraphicsState()
        guard let image=ctx.makeImage() else{throw TinCedorError.message("Couldn’t create the image.")}
        let encoded=NSMutableData()
        let format=kind == .jpg ? UTType.jpeg:UTType.png
        guard let sink=CGImageDestinationCreateWithData(encoded,format.identifier as CFString,1,nil) else{
            throw TinCedorError.message("Couldn’t create an image encoder.")
        }
        let options:[CFString:Any] = kind == .jpg ? [kCGImageDestinationLossyCompressionQuality:doc.style.jpegQuality]:[:]
        CGImageDestinationAddImage(sink,image,options as CFDictionary)
        guard CGImageDestinationFinalize(sink) else{throw TinCedorError.message("Couldn’t encode the image.")}
        return encoded as Data
    }

    struct PageSlice {
        let size:NSSize
        let top:CGFloat
        let bottom:CGFloat
        let glyphs:NSRange
    }
    // Break only between visual lines, including wrapped lines. Never flatten the
    // document into a bitmap or draw text from another page outside the crop.
    func pages()->[PageSlice] {
        let chrome=size.height-content.height
        let available=max(4*step,max(1100,ceil(size.width*1.4142))-chrome)
        var result=[PageSlice]()
        var start:CGFloat=0
        var first=0
        func append(_ bottom:CGFloat,_ limit:Int) {
            let paper=NSSize(width:size.width,height:ceil(chrome+bottom-start))
            result.append(PageSlice(size:paper,top:start,bottom:bottom,glyphs:NSRange(location:first,length:limit-first)))
            start=bottom;first=limit
        }
        let all=manager.glyphRange(for:container)
        if content.height>available {
            manager.enumerateLineFragments(forGlyphRange:all){_,rect,_,glyphs,_ in
                if rect.maxY-start>available && rect.minY>start {append(rect.minY,glyphs.location)}
            }
        }
        append(content.height,NSMaxRange(all))
        return result
    }
    func pdf()throws->Data {
        let data=NSMutableData()
        let sheets=pages()
        var media=CGRect(origin:.zero,size:sheets[0].size)
        let metadata=[kCGPDFContextCreator as String:"TinCedor", kCGPDFContextTitle as String:doc.title]
        guard let target=CGDataConsumer(data:data),let pdf=CGContext(consumer:target,mediaBox:&media,metadata as CFDictionary) else {
            throw TinCedorError.message("Couldn’t create a PDF document.")
        }
        for sheet in sheets {
            autoreleasepool {
                var r=CGRect(origin:.zero,size:sheet.size)
                let box=Data(bytes:&r,count:MemoryLayout<CGRect>.size)
                pdf.beginPDFPage([kCGPDFContextMediaBox as String:box] as CFDictionary)
                pdf.saveGState()
                pdf.translateBy(x:0,y:r.height)
                pdf.scaleBy(x:1,y:-1)
                NSGraphicsContext.saveGraphicsState()
                NSGraphicsContext.current=NSGraphicsContext(cgContext:pdf,flipped:true)
                draw(page:sheet,photoPixels:Int(2*max(r.width,r.height)))
                NSGraphicsContext.restoreGraphicsState()
                pdf.restoreGState()
                pdf.endPDFPage()
            }
        }
        pdf.closePDF()
        guard data.length>0 else {throw TinCedorError.message("Couldn’t write this PDF.")}
        return data as Data
    }
    func rtf()throws->Data {
        let a=NSMutableAttributedString(attributedString:rich)
        let r=NSRange(location:0,length:a.length)
        a.addAttribute(.backgroundColor,value:doc.style.theme.bg,range:r)
        return try a.data(from:r,documentAttributes:[.documentType:NSAttributedString.DocumentType.rtf,.backgroundColor:doc.style.theme.bg])
    }
    func html()->Data {
        let s=doc.style, t=s.theme
        let c=rich.string as NSString
        var rows=[""]
        rich.enumerateAttribute(.foregroundColor,in:NSRange(location:0,length:rich.length)) { attr, r, _ in
            let col=(attr as? NSColor)?.hex ?? t.fg.hex
            for (j,sub) in c.substring(with:r).components(separatedBy:"\n").enumerated(){
                if j>0 {rows.append("")}
                if !sub.isEmpty {rows[rows.count-1]+="<span style=\"color:#\(col)\">\(sub.escaped)</span>"}
            }
        }
        var body=""
        for (j,row) in rows.enumerated(){
            let n=j+s.start
            let mark=s.emphasized(n) ? " marked":""
            let num=s.numbers ? "<b aria-hidden=\"true\">\(n)</b>":""
            body+="<div class=\"ln\(mark)\">\(num)<code>\(row.isEmpty ? "&#8203;" : row)</code></div>"
        }
        let cssBg=s.background.map{"linear-gradient(125deg,"+$0.stops.map{"#"+$0}.joined(separator:",")+")"} ?? "transparent"
        let head=(s.caption ? doc.title.escaped:"")
        let lights=s.dots ? "<i></i>":""
        let font=s.fontName.filter{$0.isLetter || $0.isNumber || $0==" " || $0=="-"}
        let html="""
        <!doctype html><html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
        <meta http-equiv="Content-Security-Policy" content="default-src 'none';style-src 'unsafe-inline'">
        <title>\(doc.title.escaped)</title><style>
        *{box-sizing:border-box}body{margin:0}main{max-width:\(Int(size.width))px;margin:auto;background:\(cssBg);padding:min(\(Int(s.padding))px,9vw)}
        article{background:#\(t.bg.hex);color:#\(t.fg.hex);font:\(Int(s.fontSize))px/\(s.spacing) '\(font)',monospace;padding:1.1em 0;border-radius:\(s.radius)px;box-shadow:\(s.shadow ? "0 12px 30px #0004":"none")}
        header{font:500 15px system-ui;text-align:center;margin:0 20px 18px;position:relative;padding:0 64px;overflow:hidden;white-space:nowrap;text-overflow:ellipsis;min-height:18px}
        i{background:#ff6159;width:12px;height:12px;position:absolute;left:0;top:3px;box-shadow:20px 0 #ffbd43,40px 0 #28ca44;border-radius:50%}
        .ln{display:flex;padding:0 1em}.marked{background:#8883}b{font-weight:400;min-width:2ch;margin-right:1em;opacity:.5;text-align:right;user-select:none}code{font:inherit;white-space:pre-wrap;overflow-wrap:anywhere;tab-size:4;min-width:0}
        </style><main><article>\(head.isEmpty && lights.isEmpty ? "":"<header>\(lights)\(head)</header>")\(body)</article></main></html>
        """
        return Data(html.utf8)
    }
    func export(_ kind:FileKind)throws->Data {
        switch kind {case .pdf:return try pdf();case .html:return html();case .rtf:return try rtf();default:return try imageData(kind,scale:doc.style.scale)}
    }
}
