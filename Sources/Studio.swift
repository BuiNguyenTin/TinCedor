import AppKit
import SwiftUI
import UniformTypeIdentifiers

let maxCharacters=60000
func validate(_ text:String)throws {
    if text.utf16.count>maxCharacters || text.utf8.lazy.filter({$0==10}).prefix(2000).count>=2000 {
        throw TinCedorError.message("Use a shorter snippet. The limit is 60,000 UTF-16 code units and 2,000 lines.")
    }
    if text.contains("\0"){throw TinCedorError.message("Choose a UTF-8 text file.")}
}
class Studio:ObservableObject {
    @Published var doc:Snippet { didSet{
        if oldValue.style != doc.style, !testing {
            var saved=doc.style
            if saved.backdrop == -4 {saved.backdrop=0}
            saved.lines="";saved.start=1
            UserDefaults.standard.set(try? JSONEncoder().encode(saved),forKey:"appearance1")
        }
        if doc.style.backdrop != -4 {doc.photo?.releaseCache()}
        if !inBatch {refresh()}
    }}
    @Published private(set) var layout:Layout
    let preview=PreviewZoom()
    @Published var inspectorVisible=true
    @Published var notice:String?
    var counter=0
    var inBatch=false
    var testing:Bool
    var original=demo
    weak var editor:CodeText?
    weak var window:NSWindow?
    init(testing:Bool=false) {
        self.testing=testing
        var input=Snippet()
        if !testing,let data=UserDefaults.standard.data(forKey:"appearance1"),let s=try? JSONDecoder().decode(Style.self,from:data){
            input.style=s;input.style.lines="";input.style.start=1
        }
        doc=input
        layout=Layout(input)
    }
    func refresh(){layout=Layout(doc,reusing:layout)}
    func tell(_ message:String) {
        notice=message;counter+=1;let ticket=counter
        DispatchQueue.main.asyncAfter(deadline:.now()+2.7){[weak self] in
            if self?.counter==ticket {self?.notice=nil}
        }
    }
    func error(_ e:Error){
        if testing {print("Error",e.localizedDescription);return}
        let a=NSAlert();a.messageText="TinCedor";a.informativeText=e.localizedDescription
        a.addButton(withTitle:"Close");a.runModal()
    }
    var modified:Bool {doc.code != original && !doc.code.isEmpty}
    func allowReplace()->Bool{
        guard modified && !testing else{return true}
        let alert=NSAlert()
        alert.messageText="Save changes to this snippet?"
        alert.informativeText="TinCedor remembers your appearance settings. You’ll lose unsaved changes if you continue."
        alert.addButton(withTitle:"Save Code…");alert.addButton(withTitle:"Cancel");alert.addButton(withTitle:"Discard Changes")
        switch alert.runModal(){case .alertFirstButtonReturn: return saveSource()
        case .alertThirdButtonReturn:return true
        default:return false}
    }
    var base:String {
        let name=(doc.title as NSString).lastPathComponent
        return name.isEmpty ? "TinCedor":name
    }
    @discardableResult func saveSource()->Bool{
        let p=NSSavePanel();p.nameFieldStringValue=base;p.title="Save a Copy of the Source Code"
        guard p.runModal() == .OK,let url=p.url else{return false}
        do{try Data(doc.code.utf8).write(to:url,options:.atomic);original=doc.code;doc.title=url.lastPathComponent;tell("Source code saved");return true}
        catch{self.error(error);return false}
    }
    func load(_ text:String,title:String?,lang:String?=nil){
        let t=text.clean
        do{try validate(t)}catch{self.error(error);return}
        if !allowReplace(){return}
        var a=doc
        a.code=t
        a.lang=lang ?? title.flatMap{Syntax.shared.forFile($0)} ?? (t.isEmpty ? doc.lang:Syntax.shared.detect(t))
        a.title=title ?? (t.isEmpty ? "":"Snippet")
        a.style.lines="";a.style.start=1
        original=title == nil ? "":t
        preview.fit()
        doc=a
        DispatchQueue.main.async { [weak self] in
            guard let e=self?.editor else{return}
            e.setSelectedRange(NSRange(location:0,length:0))
            e.undoManager?.removeAllActions(withTarget:e)
            e.enclosingScrollView?.contentView.scroll(to:.zero)
            e.window?.makeFirstResponder(e)
        }
    }
    func open(){
        let p=NSOpenPanel();p.allowsMultipleSelection=false;p.canChooseDirectories=false;p.prompt="Open"
        if p.runModal() == .OK,let url=p.url {read(url)}
    }
    func read(_ url:URL) {
        do{
            let size=try url.resourceValues(forKeys:[.fileSizeKey]).fileSize ?? 0
            guard size<=maxCharacters*4+4 else{throw TinCedorError.message("This file is too large. Paste just the section you want to export.")}
            let data=try Data(contentsOf:url)
            guard var str=String(data:data,encoding:.utf8) else{throw TinCedorError.message("Couldn’t read this file. Choose a UTF-8 source file.")}
            if str.first=="\u{FEFF}" {str.removeFirst()}
            load(str,title:url.lastPathComponent)
        }catch{self.error(error)}
    }
    func paste(){
        guard let str=NSPasteboard.general.string(forType:.string),!str.isEmpty else{tell("The clipboard has no text.");return}
        load(str,title:nil)
    }
    func copy(_ type:FileKind){
        do{
            let data=try layout.export(type)
            let pb=NSPasteboard.general
            let key:NSPasteboard.PasteboardType=type == .pdf ? .pdf:(type == .rtf ? .rtf:(type == .html ? .html:.png))
            pb.clearContents()
            guard pb.setData(data,forType:key) else{throw TinCedorError.message("Couldn’t copy to the clipboard.")}
            if type == .rtf {pb.setString(doc.code,forType:.string)}
            if type == .html {pb.setString(String(decoding:data,as:UTF8.self),forType:.string)}
            tell(type == .png ? "PNG copied to the clipboard":"Copied "+type.rawValue)
        }catch{self.error(error)}
    }
    func export(as override:FileKind?=nil){
        let p=NSSavePanel()
        let kind=override ?? doc.style.kind
        let name=(base as NSString).deletingPathExtension
        p.nameFieldStringValue=name+"."+kind.ext
        p.allowedContentTypes=[UTType(filenameExtension:kind.ext) ?? .data]
        p.canCreateDirectories=true;p.title="Export "+kind.rawValue;p.prompt="Export"
        guard p.runModal() == .OK, let url=p.url else{return}
        do {try layout.export(kind).write(to:url,options:.atomic);tell("Saved "+url.lastPathComponent)}
        catch{self.error(error)}
    }
    func reset(){
        doc.style=Style();preview.fit();tell("Appearance reset")
    }
}
