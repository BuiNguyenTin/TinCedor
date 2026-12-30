import Cocoa
import SwiftUI

class Delegate:NSObject,NSApplicationDelegate,NSWindowDelegate {
    let testing=CommandLine.arguments.contains("--check")
    lazy var studio=Studio(testing:testing)
    var window:NSWindow!
    var menus=NSMenu()
    var host:NSHostingView<Interface>!
    func applicationDidFinishLaunching(_ notification:Notification){
        // Carry over only the saved appearance when upgrading from the previous bundle.
        let defaults = UserDefaults.standard
        if !testing, defaults.object(forKey:"appearance1") == nil,
           let data = defaults.persistentDomain(forName:"dev.tin.tincode.mac")?["appearance1"] as? Data,
           (try? JSONDecoder().decode(Style.self, from:data)) != nil {
            defaults.set(data, forKey:"appearance1")
        }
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
        let w=NSWindow(contentRect:rect,styleMask:[.titled,.closable,.resizable,.miniaturizable,.fullSizeContentView],backing:.buffered,defer:false)
        window=w;studio.window=w
        w.title="TinCedor";w.titleVisibility = .hidden;w.titlebarAppearsTransparent=true
        w.isMovableByWindowBackground=false
        w.isReleasedWhenClosed=false
        w.backgroundColor=NSColor(hex:"1B1D23")
        w.minSize=NSSize(width:820,height:540)
        w.delegate=self
        let host=NSHostingView(rootView:Interface(m:studio))
        self.host=host;host.sizingOptions=[];host.frame=NSRect(origin:.zero,size:w.frame.size)
        w.contentView=host
        w.center()
        if !testing {w.setFrameAutosaveName("TinCedorWorkspace")}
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
    @objc func exportPDF(){studio.export(as:.pdf)}
    @objc func save(){studio.saveSource()}
    @objc func copyImage(){studio.copy(.png)}
    @objc func copyRTF(){studio.copy(.rtf)}
    @objc func copyHTML(){studio.copy(.html)}
    @objc func reset(){studio.reset()}
    @objc func fit(){studio.preview.fit()}
    @objc func actual(){studio.preview.set(1)}
    @objc func toggleInspector(){studio.inspectorVisible.toggle()}
    @objc func bigger(){studio.preview.step(1)}
    @objc func smaller(){studio.preview.step(-1)}
    @objc func sample(){studio.load(demo,title:"Greeting.swift",lang:"swift")}
    @objc func help(){
        if let url=Bundle.main.url(forResource:"Help",withExtension:"txt"){NSWorkspace.shared.open(url)}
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
        let app=menu("TinCedor")
        sys(app,"About TinCedor","orderFrontStandardAboutPanel:")
        app.addItem(.separator())
        sys(app,"Hide TinCedor","hide:","h");sys(app,"Hide Others","hideOtherApplications:","h",[.option,.command])
        sys(app,"Show All","unhideAllApplications:")
        app.addItem(.separator());sys(app,"Quit TinCedor","terminate:","q")
        let file=menu("File")
        put(file,"New Snippet",#selector(newDoc),"n")
        put(file,"Open File…",#selector(openDoc),"o")
        put(file,"Save Source Code…",#selector(save),"s")
        file.addItem(.separator());put(file,"Export…",#selector(export),"e")
        put(file,"Export PDF…",#selector(exportPDF),"e",[.command,.shift])
        put(file,"Load Example",#selector(sample))
        file.addItem(.separator());sys(file,"Close","performClose:","w")
        let edit=menu("Edit")
        sys(edit,"Undo","undo:","z");sys(edit,"Redo","redo:","z",[.shift,.command])
        edit.addItem(.separator())
        sys(edit,"Cut","cut:","x");sys(edit,"Copy","copy:","c");sys(edit,"Paste","paste:","v")
        sys(edit,"Select All","selectAll:","a")
        edit.addItem(.separator())
        put(edit,"Paste and Replace All Code",#selector(pasteAll),"v",[.shift,.command])
        put(edit,"Copy Image",#selector(copyImage),"c",[.shift,.command])
        put(edit,"Copy RTF",#selector(copyRTF),"r",[.shift,.command])
        put(edit,"Copy HTML",#selector(copyHTML),"h",[.shift,.command])
        let view=menu("View")
        put(view,"Toggle Inspector",#selector(toggleInspector),"i",[.option,.command])
        put(view,"Actual Size",#selector(actual),"1")
        put(view,"Zoom In",#selector(bigger),"=")
        put(view,"Zoom Out",#selector(smaller),"-")
        put(view,"Fit to Window",#selector(fit),"0")
        put(view,"Reset Appearance",#selector(reset))
        sys(view,"Toggle Full Screen","toggleFullScreen:","f",[.control,.command])
        let win=menu("Window");NSApp.windowsMenu=win
        sys(win,"Minimize","performMiniaturize:","m")
        sys(win,"Zoom","performZoom:")
        let helpMenu=menu("Help")
        put(helpMenu,"TinCedor Help",#selector(help),"/",[.shift,.command])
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
            print("UI",host.frame,studio.editor?.frame as Any,studio.preview.scale)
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
