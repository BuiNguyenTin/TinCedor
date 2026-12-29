import Cocoa
import UniformTypeIdentifiers

let app=NSApplication.shared
let sy=Syntax.shared
func verify(_ ok:Bool,_ label:String) {
    guard ok else { print("FAIL",label); exit(1) }
}
let l=Layout(Snippet())
verify(sy.languages.count==192,"Grammar count")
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
