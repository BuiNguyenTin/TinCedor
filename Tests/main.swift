import Cocoa
import PDFKit
import UniformTypeIdentifiers

let app=NSApplication.shared
let sy=Syntax.shared
func verify(_ ok:Bool,_ label:String) {
    guard ok else { print("FAIL",label); exit(1) }
}
let l=Layout(Snippet())
verify(sy.languages.count==192,"Grammar count")
verify(sy.loaded == ["core","swift"],"Start with only Swift and the core")
verify(Set(Theme.all.map{$0.colors}).count==120,"Distinct palettes")
verify(l.rows.count==10 && l.rows.last?.number==10,"Row count")
for lang in sy.languages {
    let snippet="let number = 123; // Xin chào 👋"
    let list=sy.tokens(snippet,lang.id)
    verify(sy.js.exception==nil && list.allSatisfy{NSMaxRange($0.range)<=snippet.utf16.count},lang.id)
}
for (lang,sample) in [("swift",demo),("javascript","const color = 0;"),("python","def say_hi():\n    print(42)"),("sql","SELECT name FROM users WHERE age > 21"),("xml","<div>Example</div>"),("java","public class App { }")]{
    verify(!sy.tokens(sample,lang).isEmpty,"Syntax "+lang)
}
verify(sy.loaded.count == 193, "All packaged grammar modules load on demand")
print("OK · 192 grammars, 120 themes")
let png=try l.export(.png)
for kind in [FileKind.png,.jpg]{
    for scale in 1...4{
        let data=try l.imageData(kind,scale:scale)
        let rep=NSBitmapImageRep(data:data)!
        verify(rep.pixelsWide==860*scale && rep.pixelsHigh==Int(l.size.height)*scale,kind.ext)
        verify(rep.colorAt(x:10,y:10)!.alphaComponent > 0.99,"opaque")
    }
}
let data=try l.rtf()
let back=try NSAttributedString(data:data,options:[.documentType:NSAttributedString.DocumentType.rtf],documentAttributes:nil)
verify(back.string==demo, "RTF sample round trip")
let unicode=Snippet(code:"// Xin chào Tin! 👋",lang:"swift",title:"Unicode.swift")
let unicodeBack=try NSAttributedString(data:Layout(unicode).rtf(),options:[.documentType:NSAttributedString.DocumentType.rtf],documentAttributes:nil)
verify(unicodeBack.string==unicode.code, "RTF text, Vietnamese and emoji")
let danger=Snippet(code:"<script>alert('XSS')</script>\n\t& \u{1f44b}",lang:"xml",title:"</title><script>document.write(0)</script>")
let html=String(decoding:Layout(danger).html(),as:UTF8.self)
verify(!html.contains("<script>") && html.contains("&lt;") && html.contains("&amp;"),"HTML escaping")
var a=Snippet(code:"\nXin chào\n\n",lang:"plaintext",title:"")
a.style.backdrop = -1
a.style.numbers=false;a.style.dots=false;a.style.caption=false
let tr=Layout(a)
let alpha=try tr.export(.png)
verify(NSBitmapImageRep(data:alpha)!.colorAt(x:0,y:0)!.alphaComponent==0,"transparency")
verify(tr.rows.count==4,"trailing empty lines")
a.code=String(repeating:"x",count:350)+"\nZ"
a.style.width=500;a.style.lines="1, 7-9"
let wrap=Layout(a)
verify(wrap.rows.count==2 && wrap.rows[0].height>wrap.step && wrap.rows[1].y>=wrap.rows[0].height,"soft wrap")
verify(a.style.emphasized(8) && !a.style.emphasized(10),"emphasis")
a.style.automatic=true
verify(Layout(a).size.width > 500,"dynamic size")
a.code=""
verify(Layout(a).rows.count==1,"empty code")
let url=URL(fileURLWithPath:"photo-test.png")
try png.write(to:url)
a.photo=try Photo(url)
a.style.backdrop = -4;a.style.blur=8;a.style.shade=20
let photo=try Layout(a).export(.png)
verify(NSBitmapImageRep(data:photo)!.colorAt(x:0,y:0)!.alphaComponent>0.99,"photo")
try FileManager.default.removeItem(at:url)
verify(sy.forFile("Hello.ts")=="typescript" && sy.forFile("Foo.swift")=="swift","extension")
verify((try? validate(String(repeating:"a",count:60001)))==nil,"oversize")
print("OK · PNG/JPEG 1–4x, RTF, HTML, transparency, photo blur, wrapping, auto width, line numbers, limits")
let intent=MakeCodeImage()
let shortcut=try MainActor.assumeIsolated { try intent.generate("SELECT 1","sql","test.sql") }
verify(NSBitmapImageRep(data:shortcut) != nil,"Shortcuts PNG")
print("OK · Shortcuts image generator")

let samplePDF=try l.export(.pdf)
let sampleDoc=PDFDocument(data:samplePDF)!
verify(sampleDoc.pageCount==1 && sampleDoc.page(at:0)?.bounds(for:.mediaBox).size==l.size,"PDF matches the frame")
verify(sampleDoc.string?.contains("greeting")==true,"selectable PDF text")
var long=Snippet(code:(1...105).map{String(format:"row%04dX", $0)}.joined(separator:"\n"),lang:"plaintext",title:"Example.txt")
long.style.lines="30-45"
let longPDF=try Layout(long).pdf()
let fullPDF=PDFDocument(data:longPDF)!
verify(fullPDF.pageCount>1, "PDF pagination")
let extracted=fullPDF.string ?? ""
for n in 1...105 {
    let token=String(format:"row%04dX",n)
    verify(extracted.components(separatedBy:token).count==2,"Missing or repeated PDF marker "+token)
}
long.code=String(repeating:"XYZ",count:1250)
long.style.width=520;long.style.numbers=false;long.style.caption=false
let wrappedPDF=try Layout(long).pdf()
let wrappedDocument=PDFDocument(data:wrappedPDF)!
let wrappedText=(wrappedDocument.string ?? "").filter{"XYZ".contains($0)}
verify(wrappedDocument.pageCount>1 && wrappedText==long.code, "Wrapped PDF across pages")
print("OK · PDF frame, selectable text, pagination, line wrapping")

MainActor.assumeIsolated {
    let studio=Studio(testing:true)
    let stage=StageScroll(frame:NSRect(x:0,y:0,width:800,height:600))
    stage.render(studio)
    let zoom=studio.preview
    let initial=zoom.scale
    let originalSize=studio.layout.size
    verify(stage.gestureRecognizers.contains{$0 is NSMagnificationGestureRecognizer},"Pinch gesture installed")
    let startWidth=stage.panel.frame.width
    zoom.step(-1)
    verify(zoom.scale<initial && stage.panel.frame.width<startWidth,"Minus works immediately in Fit")
    zoom.set(1)
    for _ in 0..<5 {zoom.step(-1)}
    verify(zoom.scale==0.5 && stage.panel.frame.width==originalSize.width/2,"Consecutive minus clicks")
    zoom.set(1.5)
    let anchor=NSPoint(x:390,y:230)
    let before=(stage.contentView.bounds.minX+anchor.x-stage.panel.frame.minX)/zoom.scale
    zoom.pinch(from:zoom.scale,magnification:0.5,at:anchor)
    let after=(stage.contentView.bounds.minX+anchor.x-stage.panel.frame.minX)/zoom.scale
    verify(zoom.scale==2.25 && abs(after-before)<1.5,"Pinch zoom keeps the focal point")
    zoom.pinch(from:2.25,magnification:-0.5,at:anchor)
    verify(zoom.scale==1.125,"Pinch to shrink")
    zoom.set(10);verify(zoom.scale==4,"Maximum zoom")
    zoom.set(0);verify(zoom.scale==0.05,"Minimum zoom")
    zoom.fit()
    verify(abs(initial-zoom.scale)<0.00001 && studio.layout.size==originalSize,"Fit and unchanged export size")
    let manager=studio.layout.manager
    studio.doc.style.radius=20
    verify(studio.layout.manager===manager,"Frame edit reuses the text layout")
    studio.doc.style.fontSize-=1
    verify(studio.layout.manager !== manager && studio.layout.step<l.step,"Font minus reflows the text")
    print("OK · zoom out, repeated steps, pinch, focal point, fit, text reuse and font size")
}
