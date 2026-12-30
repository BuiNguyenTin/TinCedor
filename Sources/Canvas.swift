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
        if !replaced && a === ownerLayout?.rich && ownerLayout?.content == l.content {
            ownerLayout=l
            return
        }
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
// Only the zoom controls subscribe to this state. Pinching never relays out the code.
final class PreviewZoom:ObservableObject {
    static let limits:ClosedRange<CGFloat> = 0.05...4
    weak var stage:StageScroll?
    @Published private(set) var manual:CGFloat?
    @Published private(set) var fitScale:CGFloat=1
    var scale:CGFloat {manual ?? stage?.drawnScale ?? fitScale}
    func fit(){manual=nil;stage?.resize()}
    func displayFit(_ z:CGFloat){
        if fitScale != z {fitScale=z}
    }
    func set(_ requested:CGFloat,at point:NSPoint?=nil) {
        guard requested.isFinite else{return}
        let bounded=min(Self.limits.upperBound,max(Self.limits.lowerBound,requested))
        if manual != bounded {
            manual=bounded
            stage?.resize(anchor:point)
        }
    }
    func step(_ direction:Int) {
        set((scale*100+CGFloat(direction)*10).rounded()/100)
    }
    func pinch(from initial:CGFloat, magnification:CGFloat, at point:NSPoint) {
        set(initial*(1+magnification),at:point)
    }
}

final class StageScroll:NSScrollView {
    let board=Board()
    let panel=PanelView()
    weak var studio:Studio?
    private(set) var drawnScale:CGFloat?
    private var initialPinch:CGFloat=1
    private var resizing=false
    override init(frame:NSRect){
        super.init(frame:frame)
        drawsBackground=false;contentView.drawsBackground=false
        hasHorizontalScroller=true;hasVerticalScroller=true;autohidesScrollers=true
        scrollerStyle = .overlay;horizontalScrollElasticity = .none;verticalScrollElasticity = .none
        board.addSubview(panel);documentView=board
        // The document is manually scaled so that Fit and the gesture use identical bounds.
        allowsMagnification=false
        addGestureRecognizer(NSMagnificationGestureRecognizer(target:self,action:#selector(magnifyPreview(_:))))
    }
    required init?(coder:NSCoder){fatalError()}
    @objc private func magnifyPreview(_ recognizer:NSMagnificationGestureRecognizer){
        guard let zoom=studio?.preview else{return}
        switch recognizer.state {
        case .began:initialPinch=drawnScale ?? zoom.scale
        case .changed,.ended:break
        default:return
        }
        let loc=recognizer.location(in:contentView)
        let point=NSPoint(x:loc.x-contentView.bounds.minX,y:loc.y-contentView.bounds.minY)
        zoom.pinch(from:initialPinch,magnification:recognizer.magnification,at:point)
    }
    func render(_ studio:Studio){
        self.studio=studio;studio.preview.stage=self
        board.studio=studio;studio.editor=panel.editor;panel.editor.studio=studio
        if panel.composition !== studio.layout {
            panel.composition=studio.layout
            panel.editor.configure(studio.layout)
            panel.needsDisplay=true
        }
        resize()
    }
    override func layout(){ super.layout();resize() }
    func resize(anchor:NSPoint?=nil){
        guard !resizing,let st=studio,let l=panel.composition,contentSize.width>20,contentSize.height>20 else{return}
        resizing=true
        defer {resizing=false}
        let area=contentSize
        let size=l.size
        let widthFit=(area.width-56)/size.width
        let fit=max(0.05,min(widthFit,1.45,(area.height-40)/size.height))
        let z=st.preview.manual ?? fit
        let w=size.width*z,h=size.height*z
        let b=NSSize(width:max(area.width,ceil(w)+40),height:max(area.height,ceil(h)+40))
        let point=anchor ?? NSPoint(x:area.width/2,y:area.height/2)
        let old=drawnScale
        let origin=contentView.bounds.origin
        let before=panel.frame
        let f=NSRect(x:floor((b.width-w)/2),y:floor((b.height-h)/2),width:w,height:h)
        if board.frame.size != b {board.setFrameSize(b)}
        if panel.frame != f || panel.bounds.size != size {
            panel.frame=f;panel.bounds=NSRect(origin:.zero,size:size)
            panel.needsDisplay=true
        }
        if let old=old,old != z,old>0 {
            // Keep the same point of the snippet under the pointer, clamped at the edges.
            var next=NSPoint(x:f.minX+(origin.x+point.x-before.minX)*z/old-point.x,
                             y:f.minY+(origin.y+point.y-before.minY)*z/old-point.y)
            if st.preview.manual==nil {next = .zero}
            next.x=min(max(0,next.x),max(0,b.width-area.width))
            next.y=min(max(0,next.y),max(0,b.height-area.height))
            contentView.scroll(to:next)
            reflectScrolledClipView(contentView)
        }
        drawnScale=z
        if st.preview.manual == nil && st.preview.fitScale != z {
            DispatchQueue.main.async{[weak self] in
                guard let self=self,let st=self.studio,st.preview.manual==nil,let z=self.drawnScale else{return}
                st.preview.displayFit(z)
            }
        }
    }
}
struct Stage:NSViewRepresentable {
    @ObservedObject var studio:Studio
    func makeNSView(context:Context)->StageScroll {StageScroll()}
    func updateNSView(_ view:StageScroll,context:Context){view.render(studio)}
}

// Limit window dragging to unused toolbar space, outside buttons and text fields.
struct DragSpace:NSViewRepresentable {
    class Handle:NSView {
        override func mouseDown(with event:NSEvent) {window?.performDrag(with:event)}
    }
    func makeNSView(context:Context)->NSView {Handle()}
    func updateNSView(_ view:NSView,context:Context){}
}
