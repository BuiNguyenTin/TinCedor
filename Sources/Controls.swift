import SwiftUI
import AppKit
let brandAccent=Color("61EBED")
let surface=Color("1B1D23")
let field=Color("272A32")
let muted=Color("ADB1BC")
let ink=Color("ECEEF4")
let rule=Color.white.opacity(0.085)
let inkBlack=Color("092342")

struct Symbol:View {
    let name:String
    let size:CGFloat
    init(_ name:String,_ size:CGFloat=13){self.name=name;self.size=size}
    var body:some View { Image(systemName:name).font(.system(size:size,weight:.medium)) }
}
struct Key:ButtonStyle {
    var prominent=false
    var flat=false
    func makeBody(configuration:Configuration)->some View {
        Face(value:configuration,prominent:prominent,flat:flat)
    }
    struct Face:View{
        let value:ButtonStyle.Configuration
        var prominent:Bool;var flat:Bool
        @LocalState private var hover=false
        var body:some View{
            value.label.font(.system(size:13,weight:.medium))
                .foregroundStyle(prominent ? inkBlack:ink)
                .padding(.horizontal,flat ? 8:13).frame(height:34)
                .background(prominent ? brandAccent:(flat ? Color.clear:field),in:RoundedRectangle(cornerRadius:9))
                .overlay(RoundedRectangle(cornerRadius:9).stroke(prominent || flat ? .clear:rule))
                .overlay(RoundedRectangle(cornerRadius:9).fill(.white.opacity(hover ? 0.09:0)))
                .opacity(value.isPressed ? 0.68:1).contentShape(Rectangle()).onHover{hover=$0}
        }
    }
}
struct Line:View {var body:some View{Rectangle().fill(rule).frame(height:1)}}
struct Heading:View{
    var text:String
    init(_ t:String){text=t}
    var body:some View{Text(text).font(.system(size:14,weight:.semibold)).foregroundStyle(ink)}
}
struct ChipRow:View{
    var t:Theme
    var body:some View{
        HStack(spacing:4){ForEach([2,4,3,5,8],id:\.self){i in Circle().fill(Color(t.colors[i])).frame(width:10,height:10)}}
    }
}
struct MenuBox<Content:View>:View{
    @ViewBuilder var content:()->Content
    var body:some View {
        HStack(spacing:8){ content();Spacer(minLength:3);Symbol("chevron.down",10).foregroundStyle(muted)}
            .padding(.horizontal,10).frame(height:34).background(field,in:RoundedRectangle(cornerRadius:8))
            .overlay(RoundedRectangle(cornerRadius:8).stroke(rule))
            .contentShape(Rectangle())
    }
}
struct ColorWell:View{
    @Binding var value:String
    var body:some View{
        ColorPicker("",selection:Binding(get:{Color(value)},set:{value=NSColor($0).hex}),supportsOpacity:false).labelsHidden().frame(width:32)
    }
}
struct LanguageList:View{
    @Environment(\.dismiss) var dismiss
    @ObservedObject var m:Studio
    @LocalState var query=""
    let sy=Syntax.shared
    var body:some View {
        VStack(spacing:8){
            TextField("Search \(sy.languages.count) languages",text:$query).textFieldStyle(.roundedBorder)
            Button{m.doc.lang=sy.detect(m.doc.code);dismiss()}label:{
                HStack{Symbol("wand.and.stars");Text("Detect Language");Spacer()}.contentShape(Rectangle())
            }.foregroundStyle(brandAccent).buttonStyle(.plain).padding(5)
            ScrollView{
                LazyVStack(alignment:.leading,spacing:1){
                    if query.isEmpty{
                        Text("Popular").font(.caption).foregroundStyle(muted).padding(.vertical,4)
                        ForEach(sy.popular,id:\.self){id in
                            if let lang=sy.languages.first(where:{$0.id==id}){row(lang)}
                        }
                        Line()
                    }
                    ForEach(sy.languages.filter{$0.matches(query)}){lang in row(lang)}
                }
            }
        }.padding(14).frame(width:280,height:410)
    }
    func row(_ lang:Language)->some View {
        Button{m.doc.lang=lang.id;dismiss()}label:{
            HStack{Text(lang.label);Spacer();if m.doc.lang==lang.id {Symbol("checkmark").foregroundStyle(brandAccent)}}
            .padding(.vertical,6).padding(.horizontal,7).background(m.doc.lang==lang.id ? field:.clear,in:RoundedRectangle(cornerRadius:6)).contentShape(Rectangle())
        }.buttonStyle(.plain)
    }
}
struct Themes:View{
    @ObservedObject var m:Studio
    @LocalState var query=""
    @LocalState var form=0
    @Environment(\.dismiss) var dismiss
    var body:some View{
        VStack(spacing:12){
            Picker("Color scheme",selection:$form){Text("Themes").tag(0);Text("Custom").tag(1)}.pickerStyle(.segmented).labelsHidden()
            if form==0{
                TextField("Search \(Theme.all.count) themes",text:$query).textFieldStyle(.roundedBorder)
                ScrollView {
                    LazyVStack(spacing:5){
                        ForEach(Theme.all.filter{query.isEmpty || $0.id.localizedCaseInsensitiveContains(query)}){t in
                            Button{
                                var s=m.doc.style;s.overrides=nil;s.themeName=t.id;m.doc.style=s;dismiss()
                            }label:{
                                HStack{Text(t.id).fontWeight(.medium);Spacer();ChipRow(t:t)}
                                    .padding(.horizontal,12).frame(height:37).foregroundStyle(Color(t.colors[1]))
                                    .background(Color(t.colors[0]),in:RoundedRectangle(cornerRadius:8))
                                    .overlay(RoundedRectangle(cornerRadius:8).stroke(t.id==m.doc.style.theme.id ? brandAccent:rule,lineWidth:1.5))
                            }.buttonStyle(.plain).padding(1)
                        }
                    }
                }
            }else{
                ForEach(0..<Theme.roles.count,id:\.self){i in
                    HStack{Text(Theme.roles[i]);Spacer();Text("#"+m.doc.style.theme.colors[i]).font(.system(size:11,design:.monospaced)).foregroundStyle(muted)
                        ColorWell(value:Binding(get:{m.doc.style.theme.colors[i]},set:{v in
                            var a=m.doc.style.theme.colors;a[i]=v;m.doc.style.overrides=a
                        }))
                    }
                }
                Spacer()
                Button("Reset Theme"){m.doc.style.overrides=nil}
            }
        }.padding(16).frame(width:306,height:430)
    }
}
struct SavePanel:View{
    @ObservedObject var m:Studio
    @Environment(\.dismiss) var dismiss
    var body:some View{
        VStack(alignment:.leading,spacing:13){
            Heading("Export Format")
            Picker("",selection:$m.doc.style.kind){ForEach(FileKind.allCases,id:\.self){k in Text(k.rawValue).tag(k)}}.labelsHidden().pickerStyle(.segmented)
            if m.doc.style.kind.image {
                HStack {
                    Text("Resolution")
                    Spacer()
                    Text(resolution(m)).foregroundStyle(brandAccent).monospacedDigit()
                }
                Picker("",selection:$m.doc.style.scale){ForEach(1...4,id:\.self){i in Text("\(i)×").tag(i)}}.labelsHidden().pickerStyle(.segmented)
                if m.doc.style.kind == .jpg {
                    HStack {
                        Text("Quality")
                        Slider(value:$m.doc.style.jpegQuality,in:0.4...1)
                        Text("\(Int(m.doc.style.jpegQuality*100))%").foregroundStyle(brandAccent).monospacedDigit()
                    }
                    if m.doc.style.backdrop == -1 {Text("JPEG replaces transparency with white.").foregroundStyle(muted)}
                }
            } else if m.doc.style.kind == .pdf {
                let n=m.layout.pages().count
                Text(n == 1 ? "One page with selectable code, sized to the frame.":"\(n) pages with selectable code. Long snippets break between lines.")
                    .fixedSize(horizontal:false,vertical:true).foregroundStyle(muted)
            } else{
                Text(m.doc.style.kind == .html ? "Standalone HTML with inline CSS and selectable code. Custom photos are omitted.":"Rich text with syntax colors for Word, Pages, or Keynote.").fixedSize(horizontal:false,vertical:true).foregroundStyle(muted)
            }
            HStack{
                if !m.doc.style.kind.image { Button("Copy"){dismiss();m.copy(m.doc.style.kind)}.buttonStyle(Key()) }
                Spacer()
                Button("Export "+m.doc.style.kind.rawValue+"…"){dismiss();DispatchQueue.main.async{m.export()}}.buttonStyle(Key(prominent:true))
            }
        }
        // The popover inherits the dark text of the turquoise Export button.
        .foregroundStyle(ink)
        .padding(18).frame(width:334)
    }
}
func resolution(_ m:Studio)->String {
    if m.doc.style.kind == .pdf {return "PDF"}
    if !m.doc.style.kind.image {return m.doc.style.kind.rawValue}
    let n=m.doc.style.scale
    return "\(Int(m.layout.size.width)*n) × \(Int(m.layout.size.height)*n) px"
}

struct RangeRow:View{
    let title:String
    @Binding var value:CGFloat
    var range:ClosedRange<CGFloat>
    var step:CGFloat=1
    var suffix=" px"
    var body:some View{
        HStack(spacing:10){
            Text(title).lineLimit(1).frame(width:77,alignment:.leading)
            Slider(value:$value,in:range,step:step).controlSize(.small)
            Text((step<1 ? String(format:"%.2f",value):String(Int(value)))+suffix).font(.system(size:11,weight:.medium)).monospacedDigit().frame(width:56,height:24).background(field,in:RoundedRectangle(cornerRadius:6))
        }
    }
}
struct SwitchRow:View{
    let icon:String
    let label:String
    @Binding var value:Bool
    var body:some View{
        HStack(spacing:8){Symbol(icon,12).frame(width:16).foregroundStyle(muted);Text(label);Spacer();Toggle(label,isOn:$value).toggleStyle(.switch).labelsHidden().controlSize(.small)}
    }
}
typealias LocalState<V> = SwiftUI.State<V>
