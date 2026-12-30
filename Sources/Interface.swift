import SwiftUI
import AppKit

let allFonts:[String]={
    let list=NSFontManager.shared.availableFontNames(with:.fixedPitchFontMask) ?? []
    let first=["Menlo","SFMono-Regular","Monaco","CourierNewPSMT","Courier","AndaleMono","PTMono-Regular"]
    return first.filter{NSFont(name:$0,size:14) != nil}+list.filter{!first.contains($0) && !$0.hasPrefix(".")}.sorted()
}()
struct Inspector:View{
    @ObservedObject var m:Studio
    @LocalState var themes=false
    @LocalState var advanced=false
    private static let swatches=Backdrop.all.map(swatch)
    var s:Style {m.doc.style}
    var body:some View{
        VStack(spacing:0){
            ScrollView{
                VStack(alignment:.leading,spacing:15){
                    colors
                    Line()
                    formatting
                    Line()
                    layout
                    Line()
                    extra
                }.padding(18)
            }
        }.frame(width:286).background(surface)
    }
    var colors:some View{
        VStack(alignment:.leading,spacing:12){
            HStack{
                Heading("Syntax Theme");Spacer()
                Button{m.reset()}label:{Symbol("arrow.counterclockwise",13).foregroundStyle(muted)}.buttonStyle(.plain).help("Reset Appearance")
            }
            Button{themes=true}label:{
                MenuBox{ChipRow(t:s.theme);Text(s.theme.id).lineLimit(1)}
            }.buttonStyle(.plain).popover(isPresented:$themes,arrowEdge:.leading){Themes(m:m)}
            HStack{
                Heading("Background");Spacer()
                Menu{
                    Button("Presets"){m.doc.style.backdrop=0}
                    Button("Solid Color"){m.doc.style.backdrop = -2}
                    Button("Gradient"){m.doc.style.backdrop = -3}
                    Button("Transparent"){m.doc.style.backdrop = -1}
                    Divider()
                    Button("Choose Image…"){m.openBackground()}
                    if m.doc.photo != nil {Button("Last Image"){m.doc.style.backdrop = -4}}
                }label:{
                    HStack(spacing:4){Text(s.backdrop == -4 ? "Custom Image" : (s.background?.id ?? "Transparent")).font(.system(size:12));Symbol("chevron.down",10)}.foregroundStyle(muted)
                }.menuStyle(.borderlessButton).menuIndicator(.hidden).fixedSize()
            }.padding(.top,4)
            LazyVGrid(columns:Array(repeating:GridItem(.flexible(),spacing:8),count:6),spacing:8){
                ForEach(Backdrop.all.indices,id:\.self){i in
                    Button{m.doc.style.backdrop=i} label:{
                        Image(nsImage:Self.swatches[i]).resizable().frame(height:30).clipShape(RoundedRectangle(cornerRadius:6))
                            .overlay{if s.backdrop==i{Symbol("checkmark",12).foregroundStyle(.white).shadow(color:.black.opacity(0.7),radius:2)}}
                            .overlay(RoundedRectangle(cornerRadius:7.5).inset(by:-2).stroke(s.backdrop==i ? brandAccent:Color.clear,lineWidth:1.5))
                    }.buttonStyle(.plain).help(Backdrop.all[i].id).accessibilityLabel(Backdrop.all[i].id)
                }
            }
            if s.backdrop == -4 {
                RangeRow(title:"Blur",value:$m.doc.style.blur,range:0...40,step:2)
                RangeRow(title:"Darken",value:$m.doc.style.shade,range:0...90,step:5,suffix:"%")
            }
            if s.backdrop == -2 || s.backdrop == -3 {
                HStack{Text("Custom");Spacer();ColorWell(value:$m.doc.style.customA)
                    if s.backdrop == -3 {ColorWell(value:$m.doc.style.customB)}
                }
            }
        }
    }
    var formatting:some View{
        VStack(alignment:.leading,spacing:12){
            Heading("Typography")
            HStack(spacing:8){
                Menu{
                    ForEach(allFonts,id:\.self){a in
                        Button(NSFont(name:a,size:14)?.displayName ?? a){m.doc.style.fontName=a}
                    }
                } label:{Text(s.fontName).lineLimit(1).truncationMode(.middle).font(.system(size:13,design:.monospaced))}
                    .menuStyle(.borderlessButton).menuIndicator(.visible).padding(.horizontal,8).frame(maxWidth:.infinity).frame(height:34)
                    .background(field,in:RoundedRectangle(cornerRadius:8)).overlay(RoundedRectangle(cornerRadius:8).stroke(rule))
                HStack(spacing:0){
                    StepButton(icon:"minus",label:"Decrease Font Size",enabled:s.fontSize>10){m.doc.style.fontSize=max(10,m.doc.style.fontSize-1)}
                    Text(String(Int(s.fontSize))).fontWeight(.medium).monospacedDigit().frame(width:22)
                    StepButton(icon:"plus",label:"Increase Font Size",enabled:s.fontSize<46){m.doc.style.fontSize=min(46,m.doc.style.fontSize+1)}
                }.frame(width:90,height:34).background(field,in:RoundedRectangle(cornerRadius:8)).overlay(RoundedRectangle(cornerRadius:8).stroke(rule))
            }
            RangeRow(title:"Line height",value:$m.doc.style.spacing,range:1.25...2.15,step:0.05,suffix:"×")
        }
    }
    var layout:some View{
        VStack(alignment:.leading,spacing:12){
            HStack{Heading("Frame");Spacer()
                Toggle("Auto width",isOn:$m.doc.style.automatic).toggleStyle(.checkbox).controlSize(.small).foregroundStyle(muted)
            }
            if !s.automatic {RangeRow(title:"Width",value:$m.doc.style.width,range:500...1800,step:10)}
            RangeRow(title:"Padding",value:$m.doc.style.padding,range:0...140,step:2)
            RangeRow(title:"Radius",value:$m.doc.style.radius,range:0...42)
            SwitchRow(icon:"number",label:"Line numbers",value:$m.doc.style.numbers)
        }
    }
    var extra:some View{
        VStack(alignment:.leading,spacing:12){
            Button{advanced.toggle()}label:{
                HStack{Heading("More Settings");Spacer(); Symbol(advanced ? "chevron.up":"chevron.down",11).foregroundStyle(muted)}.contentShape(Rectangle())
            }.buttonStyle(.plain)
            if advanced{
                SwitchRow(icon:"ellipsis.rectangle",label:"Window controls",value:$m.doc.style.dots)
                SwitchRow(icon:"textformat",label:"Filename",value:$m.doc.style.caption)
                SwitchRow(icon:"square.on.square",label:"Shadow",value:$m.doc.style.shadow)
                Stepper("Start at line \(s.start)",value:$m.doc.style.start,in:1...9999)
                TextField("Highlight lines, e.g. 2, 4-6",text:$m.doc.style.lines).textFieldStyle(.roundedBorder)
            }
        }
    }
}
struct Interface:View {
    @ObservedObject var m:Studio
    @LocalState var showLanguages=false
    @LocalState var output=false
    var lang:String {Syntax.shared.languages.first{$0.id==m.doc.lang}?.label ?? m.doc.lang}
    var body:some View {
        VStack(spacing:0){
            bar
            Line()
            HStack(spacing:0){
                VStack(spacing:0){
                    subBar
                    Stage(studio:m)
                    footer
                }.background(Color("111319"))
                if m.inspectorVisible {
                    Rectangle().fill(rule).frame(width:1)
                    Inspector(m:m)
                }
            }
        }.overlay(alignment:.bottom){
            if let note=m.notice {
                Text(note).fontWeight(.medium).padding(.horizontal,18).padding(.vertical,10).background(field,in:Capsule()).padding(.bottom,48).allowsHitTesting(false)
            }
        }.font(.system(size:13)).foregroundStyle(ink).tint(brandAccent).accentColor(brandAccent)
            .environment(\.locale,Locale(identifier:"en")).environment(\.colorScheme,.dark).background(surface).ignoresSafeArea()
    }
    var bar:some View{
        HStack(spacing:10){
            if let mark=Bundle.main.image(forResource:"Mark") { Image(nsImage:mark).resizable().frame(width:26,height:26) }
            Text("TinCedor").font(.system(size:18,weight:.bold,design:.rounded)).tracking(-0.4)
            Rectangle().fill(rule).frame(width:1,height:23).padding(.horizontal,9)
            Button{m.open()}label:{Symbol("folder",15)}.buttonStyle(Key(flat:true)).accessibilityLabel("Open File").help("Open a source file  ⌘O")
            Button{m.paste()}label:{HStack{Symbol("doc.on.clipboard");Text("Paste Code")}}.buttonStyle(Key(flat:true)).help("Replace all code from the clipboard  ⇧⌘V")
            DragSpace().frame(minWidth:8,maxWidth:.infinity,maxHeight:46)
            Button{m.inspectorVisible.toggle()}label:{Symbol("sidebar.right",16).foregroundStyle(m.inspectorVisible ? brandAccent:muted)}
                .buttonStyle(Key(flat:true)).accessibilityLabel(m.inspectorVisible ? "Hide Inspector":"Show Inspector")
                .help("Toggle inspector  ⌥⌘I")
            Button{m.copy(.png)}label:{HStack{Symbol("square.on.square");Text("Copy Image")}}.buttonStyle(Key()).help("Copy PNG  ⇧⌘C")
            HStack(spacing:0){
                Button{m.export()} label:{
                    HStack(spacing:7){Symbol("arrow.up.from.square",13);Text("Export "+m.doc.style.kind.rawValue)}
                        .padding(.horizontal,13).frame(height:34).contentShape(Rectangle())
                }.help("Export file  ⌘E")
                Rectangle().fill(Color.black.opacity(0.18)).frame(width:1,height:19)
                Button{output=true}label:{Symbol("chevron.down",11).frame(width:32,height:34).contentShape(Rectangle())}
                    .help("Format and resolution").popover(isPresented:$output){SavePanel(m:m)}
            }.buttonStyle(.plain).foregroundStyle(inkBlack).font(.system(size:13,weight:.semibold)).background(brandAccent,in:RoundedRectangle(cornerRadius:9))
        }.padding(.leading,92).padding(.trailing,20).frame(height:54).background(surface)
    }
    var subBar:some View{
        HStack(spacing:12){
            Button{showLanguages=true}label:{
                HStack(spacing:7){Symbol("chevron.left.forwardslash.chevron.right",12).foregroundStyle(brandAccent);Text(lang).lineLimit(1).fontWeight(.medium);Symbol("chevron.down",10).foregroundStyle(muted)}
                    .padding(.horizontal,10).frame(height:30).background(field,in:RoundedRectangle(cornerRadius:8))
            }.buttonStyle(.plain).popover(isPresented:$showLanguages){LanguageList(m:m)}
            Rectangle().fill(rule).frame(width:1,height:16)
            Symbol("doc",12).foregroundStyle(muted)
            TextField("Filename",text:$m.doc.title).textFieldStyle(.plain).lineLimit(1).foregroundStyle(muted).help("Change the filename shown in the image")
            Spacer(minLength:8)
            Button{m.load("",title:nil)}label:{HStack(spacing:5){Symbol("plus",12);Text("New")}.foregroundStyle(muted)}.buttonStyle(.plain).help("New snippet  ⌘N")
        }.padding(.horizontal,22).frame(height:46)
    }
    var footer:some View{
        HStack(spacing:10){
            Symbol("text.alignleft",12);Text(m.layout.rows.count == 1 ? "1 line" : "\(m.layout.rows.count) lines")
            Text("·");Text(resolution(m)).monospacedDigit()
            Spacer()
            ZoomBar(zoom:m.preview)
        }.buttonStyle(.plain).font(.system(size:12)).foregroundStyle(muted).padding(.horizontal,18).frame(height:40)
    }
}

struct ZoomBar:View {
    @ObservedObject var zoom:PreviewZoom
    var body:some View {
        HStack(spacing:2) {
            StepButton(icon:"minus",label:"Zoom Out",enabled:zoom.scale>PreviewZoom.limits.lowerBound){zoom.step(-1)}
            Button{zoom.set(1)}label:{
                Text("\(Int(round(zoom.scale*100)))%").monospacedDigit().frame(width:46,height:30).contentShape(Rectangle())
            }.help("Actual size  ⌘1")
            StepButton(icon:"plus",label:"Zoom In",enabled:zoom.scale<PreviewZoom.limits.upperBound){zoom.step(1)}
            Rectangle().fill(rule).frame(width:1,height:14).padding(.horizontal,5)
            Button{zoom.fit()}label:{
                HStack(spacing:5){Symbol("arrow.up.left.and.arrow.down.right",11);Text("Fit")}
                    .frame(width:48,height:32).contentShape(Rectangle()).foregroundStyle(zoom.manual==nil ? brandAccent:muted)
            }.help("Fit to window  ⌘0")
        }
    }
}

struct StepButton:View {
    let icon:String
    let label:String
    let enabled:Bool
    let action:()->Void
    var body:some View {
        Button(action:action) {
            Symbol(icon,12).frame(width:32,height:32).contentShape(Rectangle())
        }
        .buttonStyle(StepStyle()).disabled(!enabled).opacity(enabled ? 1:0.38)
        .accessibilityLabel(label).help(label)
    }
    struct StepStyle:ButtonStyle {
        func makeBody(configuration:Configuration)->some View{
            configuration.label.background(configuration.isPressed ? Color.white.opacity(0.18):Color.clear,in:RoundedRectangle(cornerRadius:6))
        }
    }
}
