import AppKit
import SwiftUI
import UniformTypeIdentifiers

let maxCharacters=60000
func validate(_ text:String)throws {
    if text.utf16.count>maxCharacters || text.utf8.lazy.filter({$0==10}).prefix(2000).count>=2000 {
        throw MuseError.message("Hãy chọn một đoạn mã ngắn hơn (tối đa 60.000 ký tự hoặc 2.000 dòng).")
    }
    if text.contains("\0"){throw MuseError.message("Hãy chọn tệp văn bản UTF-8.")}
}
class Studio:ObservableObject {
    @Published var doc:Snippet { didSet{
        if oldValue.style != doc.style, !testing {
            var saved=doc.style
            if saved.backdrop == -4 {saved.backdrop=0}
            saved.lines="";saved.start=1
            UserDefaults.standard.set(try? JSONEncoder().encode(saved),forKey:"appearance1")
        }
        if !inBatch {refresh()}
    }}
    @Published private(set) var layout:Layout
    @Published var zoom:CGFloat=0
    @Published var actualZoom:CGFloat=1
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
    func refresh(){layout=Layout(doc)}
    func tell(_ message:String) {
        notice=message;counter+=1;let ticket=counter
        DispatchQueue.main.asyncAfter(deadline:.now()+2.7){[weak self] in
            if self?.counter==ticket {self?.notice=nil}
        }
    }
    func error(_ e:Error){
        if testing {print("Error",e.localizedDescription);return}
        let a=NSAlert();a.messageText="CodeMuse";a.informativeText=e.localizedDescription
        a.addButton(withTitle:"Đóng");a.runModal()
    }
    var modified:Bool {doc.code != original && !doc.code.isEmpty}
    func allowReplace()->Bool{
        guard modified && !testing else{return true}
        let alert=NSAlert()
        alert.messageText="Lưu đoạn mã đang sửa?"
        alert.informativeText="CodeMuse chỉ ghi nhớ giao diện. Đoạn mã chưa lưu sẽ mất khi bạn tiếp tục."
        alert.addButton(withTitle:"Lưu mã…");alert.addButton(withTitle:"Hủy");alert.addButton(withTitle:"Bỏ thay đổi")
        switch alert.runModal(){case .alertFirstButtonReturn: return saveSource()
        case .alertThirdButtonReturn:return true
        default:return false}
    }
    var base:String {
        let name=(doc.title as NSString).lastPathComponent
        return name.isEmpty ? "CodeMuse":name
    }
    @discardableResult func saveSource()->Bool{
        let p=NSSavePanel();p.nameFieldStringValue=base;p.title="Lưu bản sao mã nguồn"
        guard p.runModal() == .OK,let url=p.url else{return false}
        do{try Data(doc.code.utf8).write(to:url,options:.atomic);original=doc.code;doc.title=url.lastPathComponent;tell("Đã lưu mã nguồn");return true}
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
        zoom=0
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
        let p=NSOpenPanel();p.allowsMultipleSelection=false;p.canChooseDirectories=false;p.prompt="Mở"
        if p.runModal() == .OK,let url=p.url {read(url)}
    }
    func read(_ url:URL) {
        do{
            let size=try url.resourceValues(forKeys:[.fileSizeKey]).fileSize ?? 0
            guard size<=maxCharacters*4+4 else{throw MuseError.message("Tệp quá lớn. Hãy dán đoạn mã cần xuất.")}
            let data=try Data(contentsOf:url)
            guard var str=String(data:data,encoding:.utf8) else{throw MuseError.message("Không đọc được tệp. Hãy chọn mã nguồn UTF-8.")}
            if str.first=="\u{FEFF}" {str.removeFirst()}
            load(str,title:url.lastPathComponent)
        }catch{self.error(error)}
    }
    func paste(){
        guard let str=NSPasteboard.general.string(forType:.string),!str.isEmpty else{tell("Bảng nhớ tạm chưa có văn bản");return}
        load(str,title:nil)
    }
    func copy(_ type:FileKind){
        do{
            let data=try layout.export(type)
            let pb=NSPasteboard.general
            let key:NSPasteboard.PasteboardType=type == .rtf ? .rtf:(type == .html ? .html:.png)
            pb.clearContents()
            guard pb.setData(data,forType:key) else{throw MuseError.message("Không sao chép được.")}
            if type == .rtf {pb.setString(doc.code,forType:.string)}
            if type == .html {pb.setString(String(decoding:data,as:UTF8.self),forType:.string)}
            tell(type == .png ? "Đã sao chép ảnh PNG":"Đã sao chép "+type.rawValue)
        }catch{self.error(error)}
    }
    func export(){
        let p=NSSavePanel()
        let kind=doc.style.kind
        let name=(base as NSString).deletingPathExtension
        p.nameFieldStringValue=name+"."+kind.ext
        p.allowedContentTypes=[UTType(filenameExtension:kind.ext) ?? .data]
        p.canCreateDirectories=true;p.title="Xuất "+kind.rawValue;p.prompt="Xuất"
        guard p.runModal() == .OK, let url=p.url else{return}
        do {try layout.export(kind).write(to:url,options:.atomic);tell("Đã lưu "+url.lastPathComponent)}
        catch{self.error(error)}
    }
    func reset(){
        doc.style=Style();zoom=0;tell("Đã đặt lại giao diện")
    }
}
