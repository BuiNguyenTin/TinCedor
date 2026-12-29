import AppKit
import SwiftUI
final class CodeText:NSTextView,NSTextViewDelegate {
    weak var studio:Studio?
    var changing=false
    var ownerLayout:Layout?
    init(){
        let storage=NSTextStorage()
        let manager=NSLayoutManager()
        let container=NSTextContainer(size:NSSize(width:640,height:CGFloat.greatestFiniteMagnitude))
        manager.usesFontLeading=false
        manager.addTextContainer(container)
        storage.addLayoutManager(manager)
        super.init(frame:.zero,textContainer:container)
        isRichText=false;importsGraphics=false;usesFindBar=true
        drawsBackground=false;allowsUndo=true
        isAutomaticTextReplacementEnabled=false
        isAutomaticQuoteSubstitutionEnabled=false
        isAutomaticDashSubstitutionEnabled=false
        isAutomaticSpellingCorrectionEnabled=false
        isContinuousSpellCheckingEnabled=false
        isAutomaticLinkDetectionEnabled=false
        isAutomaticDataDetectionEnabled=false
        isGrammarCheckingEnabled=false
        smartInsertDeleteEnabled=false
        textContainerInset = .zero
        isHorizontallyResizable=false;isVerticallyResizable=false
        container.lineFragmentPadding=0;container.lineBreakMode = .byCharWrapping
        container.widthTracksTextView=false;container.heightTracksTextView=false
        delegate=self
        setAccessibilityLabel("Source code. Type or paste your code here.")
    }
    required init?(coder:NSCoder){fatalError()}
    override func insertTab(_ sender:Any?) {insertText("    ",replacementRange:selectedRange())}
    override func paste(_ sender:Any?){if let s=NSPasteboard.general.string(forType:.string) { insertText(s.clean,replacementRange:selectedRange()) }}
    override func performDragOperation(_ sender:NSDraggingInfo)->Bool{
        if let files=sender.draggingPasteboard.readObjects(forClasses:[NSURL.self],options:[.urlReadingFileURLsOnly:true]) as? [URL],let url=files.first {studio?.read(url);return true}
        return super.performDragOperation(sender)
    }
    func textView(_ textView:NSTextView,shouldChangeTextIn range:NSRange,replacementString str:String?)->Bool {
        guard let str=str,!str.isEmpty,!changing else{return true}
        if str.utf16.count>maxCharacters || range.location==NSNotFound {studio?.tell("This snippet is too long.");return false}
        do{try validate((string as NSString).replacingCharacters(in:range,with:str));return true}
        catch{studio?.tell(error.localizedDescription);return false}
    }
    func textDidChange(_ notification:Notification){
        if !changing && !hasMarkedText(){ studio?.doc.code=string }
    }
    func configure(_ l:Layout){
        guard !hasMarkedText(),l !== ownerLayout else{return}
        changing=true
        defer{changing=false}
        let a=l.rich
        let extendedFrame=NSRect(origin:l.content.origin,size:NSSize(width:l.content.width,height:l.content.height+2))
        let replaced = !string.utf8.elementsEqual(a.string.utf8)
        if replaced {
            string=a.string
            setSelectedRange(NSRange(location:0,length:0))
        }
        textContainer?.size=NSSize(width:l.content.width,height:CGFloat.greatestFiniteMagnitude)
        frame=extendedFrame
        if let st=textStorage{
            st.beginEditing()
            a.enumerateAttributes(in:NSRange(location:0,length:a.length)) { attrs,r,_ in st.setAttributes(attrs,range:r)}
            st.endEditing()
        }
        let s=l.doc.style
        let ps=NSMutableParagraphStyle()
        ps.minimumLineHeight=l.step;ps.maximumLineHeight=l.step;ps.lineBreakMode = .byCharWrapping
        typingAttributes=[.font:s.font,.foregroundColor:s.theme.fg,.paragraphStyle:ps,.ligature:0]
        insertionPointColor=s.theme.fg
        selectedTextAttributes=[.backgroundColor:NSColor(hex:s.theme.colors[4]).withAlphaComponent(0.30)]
        ownerLayout=l
        needsDisplay=true
    }
}
final class PanelView:NSView {
    override var isFlipped:Bool{true}
    let editor=CodeText()
    var composition:Layout?
    override init(frame:NSRect){
        super.init(frame:frame)
        addSubview(editor)
    }
    required init?(coder:NSCoder){fatalError()}
    override func draw(_ dirtyRect:NSRect){
        if composition?.doc.style.background == nil{
            NSColor(hex:"484951").setFill();bounds.fill()
            let d:CGFloat=12
            NSColor(hex:"5F616B").setFill()
            for y in Int(dirtyRect.minY/d)...Int(dirtyRect.maxY/d) {
                for x in Int(dirtyRect.minX/d)...Int(dirtyRect.maxX/d) where (x+y)%2==0{
                    NSRect(x:CGFloat(x)*d,y:CGFloat(y)*d,width:d,height:d).fill()
                }
            }
        }
        composition?.draw(includeText:false,dirty:dirtyRect)
    }
    override func mouseDown(with event:NSEvent){
        window?.makeFirstResponder(editor)
        let pos=convert(event.locationInWindow,from:nil)
        let index = pos.y<editor.frame.minY ? 0:editor.string.utf16.count
        editor.setSelectedRange(NSRange(location:index,length:0))
    }
}
final class Board:NSView{
    override var isFlipped:Bool{true}
    weak var studio:Studio?
    override init(frame:NSRect){
        super.init(frame:frame)
        registerForDraggedTypes([.fileURL])
    }
    required init?(coder:NSCoder){fatalError()}
    override func draggingEntered(_ sender:NSDraggingInfo)->NSDragOperation{.copy}
    override func performDragOperation(_ sender:NSDraggingInfo)->Bool{
        if let files=sender.draggingPasteboard.readObjects(forClasses:[NSURL.self],options:[.urlReadingFileURLsOnly:true]) as? [URL],let url=files.first {studio?.read(url);return true}
        return false
    }
}
final class StageScroll:NSScrollView {
    let board=Board()
    let panel=PanelView()
    weak var studio:Studio?
    var lastZoom:CGFloat=0
    override init(frame:NSRect){
        super.init(frame:frame)
        drawsBackground=false;contentView.drawsBackground=false
        hasHorizontalScroller=true;hasVerticalScroller=true;autohidesScrollers=true
        scrollerStyle = .overlay;horizontalScrollElasticity = .none;verticalScrollElasticity = .none
        board.addSubview(panel);documentView=board
    }
    required init?(coder:NSCoder){fatalError()}
    func render(_ studio:Studio){
        self.studio=studio;board.studio=studio;studio.editor=panel.editor;panel.editor.studio=studio
        if panel.composition !== studio.layout {
            panel.composition=studio.layout
            panel.editor.configure(studio.layout)
            panel.needsDisplay=true
        }
        resize()
    }
    override func layout(){ super.layout();resize() }
    func resize(){
        guard let st=studio, let l=panel.composition,contentSize.width>20,contentSize.height>20 else{return}
        let area=contentSize
        let size=l.size
        let fit=min((area.width-68)/size.width,(area.height-48)/size.height,1.45)
        let z=st.zoom>0 ? st.zoom : max(min(0.60,(area.width-68)/size.width),fit,0.1)
        let w=size.width*z,h=size.height*z
        let b=NSSize(width:max(area.width,ceil(w)+48),height:max(area.height,ceil(h)+48))
        if board.frame.size != b {board.setFrameSize(b)}
        let f=NSRect(x:floor((b.width-w)/2),y:floor((b.height-h)/2),width:w,height:h)
        if panel.frame != f || panel.bounds.size != size {
            panel.frame=f;panel.bounds=NSRect(origin:.zero,size:size)
            panel.needsDisplay=true
        }
        if lastZoom != z {
            lastZoom=z
            DispatchQueue.main.async{[weak self] in
                guard let self=self,let st=self.studio else{return}
                if st.actualZoom != self.lastZoom{st.actualZoom=self.lastZoom}
            }
        }
    }
}
struct Stage:NSViewRepresentable {
    @ObservedObject var studio:Studio
    func makeNSView(context:Context)->StageScroll {StageScroll()}
    func updateNSView(_ view:StageScroll,context:Context){view.render(studio)}
}
