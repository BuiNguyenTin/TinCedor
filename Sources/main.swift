import Cocoa
import SwiftUI

final class MuseWindow:NSWindow {
    override func mouseDown(with event:NSEvent) {
        if event.locationInWindow.y>frame.height-62 { performDrag(with:event) }
        else{ super.mouseDown(with:event) }
    }
}
class Delegate:NSObject,NSApplicationDelegate,NSWindowDelegate {
    let testing=CommandLine.arguments.contains("--check")
    lazy var studio=Studio(testing:testing)
    var window:NSWindow!
    var menus=NSMenu()
    var host:NSHostingView<Interface>!
    func applicationDidFinishLaunching(_ notification:Notification){
        // Shortcuts can launch us in the background.
        if NSApp.activationPolicy() == .prohibited {return}
        if !NSRunningApplication.current.isHidden {show()}
    }
    func show(){
        if window==nil { setup() }
        if !testing {window.makeKeyAndOrderFront(nil);NSApp.activate(ignoringOtherApps:true)}
    }
    func setup(){
        NSApp.appearance=NSAppearance(named:.darkAqua)
        configureMenus()
        let screen=NSScreen.main?.visibleFrame ?? NSRect(x:0,y:0,width:1440,height:900)
        let rect=NSRect(x:0,y:0,width:min(1240,screen.width-32),height:min(800,screen.height-36))
        let w=MuseWindow(contentRect:rect,styleMask:[.titled,.closable,.resizable,.miniaturizable,.fullSizeContentView],backing:.buffered,defer:false)
        window=w;studio.window=w
        w.title="CodeMuse";w.titleVisibility = .hidden;w.titlebarAppearsTransparent=true
        w.isMovableByWindowBackground=false
        w.isReleasedWhenClosed=false
        w.backgroundColor=NSColor(hex:"1B1D23")
        w.minSize=NSSize(width:940,height:607)
        w.delegate=self
        let host=NSHostingView(rootView:Interface(m:studio))
        self.host=host;host.sizingOptions=[];host.frame=NSRect(origin:.zero,size:w.frame.size)
        w.contentView=host
        w.center()
        if !testing {w.setFrameAutosaveName("CodeMuseWorkspace")}
        for type in [NSWindow.ButtonType.closeButton,.miniaturizeButton,.zoomButton]{
            if let button=w.standardWindowButton(type){button.toolTip=nil}
        }
        DispatchQueue.main.async{[weak self] in
            guard let self=self,let e=self.studio.editor else{return}
            self.window.makeFirstResponder(e)
            if self.studio.doc.code == demo {e.setSelectedRange(NSRange(location:0,length:0))}
        }
    }
    func applicationShouldHandleReopen(_ sender:NSApplication,hasVisibleWindows flag:Bool)->Bool{show();return true}
    func application(_ sender:NSApplication,openFile filename:String)->Bool{
        show();studio.read(URL(fileURLWithPath:filename));return true
    }
    func windowShouldClose(_ sender:NSWindow)->Bool{
        if studio.allowReplace(){studio.original=studio.doc.code;return true};return false
    }
    func applicationShouldTerminateAfterLastWindowClosed(_ sender:NSApplication)->Bool{true}
    func applicationShouldTerminate(_ sender:NSApplication)->NSApplication.TerminateReply {
        if window==nil || studio.allowReplace(){return .terminateNow};return .terminateCancel
    }
    @objc func newDoc(){studio.load("",title:nil)}
    @objc func openDoc(){studio.open()}
    @objc func pasteAll(){studio.paste()}
    @objc func export(){studio.export()}
    @objc func save(){studio.saveSource()}
    @objc func copyImage(){studio.copy(.png)}
    @objc func copyRTF(){studio.copy(.rtf)}
    @objc func copyHTML(){studio.copy(.html)}
    @objc func reset(){studio.reset()}
    @objc func fit(){studio.zoom=0}
    @objc func bigger(){studio.zoom=min(3,studio.actualZoom+0.1)}
    @objc func smaller(){studio.zoom=max(0.15,studio.actualZoom-0.1)}
    @objc func sample(){studio.load(demo,title:"Greeting.swift",lang:"swift")}
    @objc func help(){
        if let url=Bundle.main.url(forResource:"Huong-dan",withExtension:"txt"){NSWorkspace.shared.open(url)}
    }
    func configureMenus(){
        func menu(_ name:String)->NSMenu{
            let i=NSMenuItem();menus.addItem(i)
            let m=NSMenu(title:name);i.submenu=m;return m
        }
        func put(_ m:NSMenu,_ title:String,_ selector:Selector,_ key:String="",_ mod:NSEvent.ModifierFlags = .command,_ mine:Bool=true){
            let item=m.addItem(withTitle:title,action:selector,keyEquivalent:key)
            item.keyEquivalentModifierMask=mod
            if mine{item.target=self}
        }
        func sys(_ m:NSMenu,_ title:String,_ action:String,_ k:String="",_ mod:NSEvent.ModifierFlags = .command){put(m,title,NSSelectorFromString(action),k,mod,false)}
        let app=menu("CodeMuse")
        sys(app,"Giới thiệu CodeMuse","orderFrontStandardAboutPanel:")
        app.addItem(.separator())
        sys(app,"Ẩn CodeMuse","hide:","h");sys(app,"Ẩn các ứng dụng khác","hideOtherApplications:","h",[.option,.command])
        sys(app,"Hiện tất cả","unhideAllApplications:")
        app.addItem(.separator());sys(app,"Thoát CodeMuse","terminate:","q")
        let file=menu("Tệp")
        put(file,"Đoạn mã mới",#selector(newDoc),"n")
        put(file,"Mở tệp…",#selector(openDoc),"o")
        put(file,"Lưu mã nguồn…",#selector(save),"s")
        file.addItem(.separator());put(file,"Xuất tệp…",#selector(export),"e")
        put(file,"Mở lại ví dụ",#selector(sample))
        file.addItem(.separator());sys(file,"Đóng","performClose:","w")
        let edit=menu("Sửa")
        sys(edit,"Hoàn tác","undo:","z");sys(edit,"Làm lại","redo:","z",[.shift,.command])
        edit.addItem(.separator())
        sys(edit,"Cắt","cut:","x");sys(edit,"Sao chép","copy:","c");sys(edit,"Dán","paste:","v")
        sys(edit,"Chọn tất cả","selectAll:","a")
        edit.addItem(.separator())
        put(edit,"Dán thay toàn bộ mã",#selector(pasteAll),"v",[.shift,.command])
        put(edit,"Sao chép ảnh",#selector(copyImage),"c",[.shift,.command])
        put(edit,"Sao chép RTF",#selector(copyRTF),"r",[.shift,.command])
        put(edit,"Sao chép HTML",#selector(copyHTML),"h",[.shift,.command])
        let view=menu("Hiển thị")
        put(view,"Phóng to",#selector(bigger),"=")
        put(view,"Thu nhỏ",#selector(smaller),"-")
        put(view,"Vừa khung",#selector(fit),"0")
        put(view,"Đặt lại giao diện",#selector(reset))
        sys(view,"Toàn màn hình","toggleFullScreen:","f",[.control,.command])
        let win=menu("Cửa sổ");NSApp.windowsMenu=win
        sys(win,"Thu nhỏ cửa sổ","performMiniaturize:","m")
        sys(win,"Thu phóng","performZoom:")
        let helpMenu=menu("Trợ giúp")
        put(helpMenu,"Hướng dẫn CodeMuse",#selector(help),"/",[.shift,.command])
        NSApp.mainMenu=menus
    }
    func check() throws {
        setup()
        for size in [NSSize(width:1240,height:800), NSSize(width:980,height:635)]{
            window.setFrame(NSRect(origin:.zero,size:size),display:true)
            host.layoutSubtreeIfNeeded()
            RunLoop.main.run(until:Date(timeIntervalSinceNow:0.38))
            host.layoutSubtreeIfNeeded()
            let rep=host.bitmapImageRepForCachingDisplay(in:host.bounds)!
            host.cacheDisplay(in:host.bounds,to:rep)
            print("UI",host.frame,studio.editor?.frame as Any,studio.actualZoom)
            try rep.representation(using:.png,properties:[:])!.write(to:URL(fileURLWithPath:"ui-\(Int(size.width)).png"))
        }
        let l=studio.layout
        for k in FileKind.allCases {try l.export(k).write(to:URL(fileURLWithPath:"example."+k.ext))}
    }
}
let app=NSApplication.shared
let delegate=Delegate()
if delegate.testing {
    do{try delegate.check();print("OK")}catch{print(error);exit(1)}
} else {
    app.setActivationPolicy(.regular)
    app.delegate=delegate
    app.run()
}
