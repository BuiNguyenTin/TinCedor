import Cocoa
import SwiftUI

extension NSColor {
    convenience init(hex: String) {
        let n = Int(hex.trimmingCharacters(in: CharacterSet(charactersIn:"#")), radix:16) ?? 0
        self.init(srgbRed:CGFloat(n >> 16 & 255)/255,green:CGFloat(n >> 8 & 255)/255,blue:CGFloat(n & 255)/255,alpha:1)
    }
    var hex: String {
        let c = usingColorSpace(.sRGB) ?? .black
        return String(format:"%02X%02X%02X", Int(round(c.redComponent*255)),Int(round(c.greenComponent*255)),Int(round(c.blueComponent*255)))
    }
    func mix(_ hex:String,_ a:CGFloat) -> NSColor {
        blended(withFraction:a,of:NSColor(hex:hex)) ?? self
    }
}
extension Color { init(_ hex:String) { self.init(nsColor:NSColor(hex:hex)) } }

struct Theme:Identifiable {
    let id:String
    let colors:[String]
    var bg:NSColor { NSColor(hex:colors[0]) }
    var fg:NSColor { NSColor(hex:colors[1]) }
    var light:Bool { bg.brightnessComponent > 0.7 }
    static let roles = ["Code background","Text","Keywords","Strings","Functions","Numbers","Types","Comments","Operators"]
    static let bases:[Theme] = [
        ("Midnight","131525 EDF0FF C69BFF 94E6BF 7DC5FF F5B980 F6CE82 8993B1 FF8DA8"),
        ("Ember","201B1A FFEFDB FF9179 D4E68A FFC87B EBA6FB 85D9CC B49C91 F6AF8D"),
        ("Lagoon","09252D D5F4F4 62DDD6 FDE29E 90CBFF FF9B84 98F2B6 79A2A7 D1AEFF"),
        ("Orchid","231831 F3EBFF F99DD6 92EFDC BDACFF FFBB8B 80CCFF A38EB7 FADF92"),
        ("Nordic","283241 E5EBF4 96B3E5 B5DB9B 8EDBEB C7A0D9 E9C18C 97A4B9 E69599"),
        ("Tokyo","191F31 C5D1FB B499FF A0DA77 74B9FF FF9D68 6EDAD8 7D8AB1 FF829D"),
        ("Rosé","211E30 EBE5FA D1AFF8 F4C68C 94D7E5 EF9FAF 7FCAC7 9690AE F07BA1"),
        ("Forest","112820 E1F3DD 91EDAC FFE294 78DFDC FAAE93 BBABFF 85AD95 F69BBC"),
        ("Espresso","28221F F2E6CA F1A57C B9D58E DED18F DB9FB9 8BD5CD A99C88 EF9B77"),
        ("Cobalt","082246 E1F2FF FFD165 93E799 74D6FC FF989F C3A6F8 85A4CC F3AC69"),
        ("Mono Blue","171A20 E3E8F1 9CC5FF B4E9EE 84DCFF ADB4FF C4DDFC 828DA7 A5B7CD"),
        ("Black Gold","101010 FFEFCD F3BF57 DED39B FCE3AE FF997B B1D6D5 99968B EDB365"),
        ("Paper","FCFBF8 2C303C 8B36AE 237549 1C5CB0 A6450A 00687A 707986 B13260"),
        ("Porcelain","F6F8FF 253047 8144C0 087257 194BB5 A24111 985203 657187 B3255F"),
        ("Mint","F0FCF5 203737 0B6867 487209 1058AE 9733B3 8A4708 5C7A71 B82A52"),
        ("Sakura","FFF4F6 482F4C A83172 09755B 5E46AC B74D28 1A5D96 8D6979 AF3940"),
        ("Solar","FFF7DD 414E51 8B5900 087370 0D63A8 BD3838 737000 6D786C 9C439C"),
        ("Glacier","ECF7FF 18334B 264FB1 126A59 7B3F98 B04115 006D86 5B7488 922459"),
        ("Sandstone","F8EFE4 433529 994329 3E6913 73449A 006273 9B394F 7C7060 8E5210"),
        ("Chalk","F7F7F7 293442 A3203F 225692 6845A3 914303 006960 676D75 854054")
    ].map{Theme(id:$0.0,colors:$0.1.components(separatedBy:" "))}
    static let all:[Theme] = {
        var themes=bases
        // Each set changes both the surface and the syntax palette.
        for (name,dark,light,accent,amount) in [("Ink","000000","FFFFFF","77AAFF",0.62),("Dusk","351937","FFDCDD","FF879E",0.40),("Tide","003946","C9F9F4","42CFC2",0.42),("Honey","432D18","FFE4B4","FFC566",0.38),("Iris","271650","E0DAFF","B589FE",0.5)] {
            for x in bases {
                var a=x.colors
                a[0]=x.bg.mix(x.light ? light:dark,amount).hex
                for i in 2..<a.count {
                    let c=NSColor(hex:a[i])
                    let tone=c.mix(accent,0.21).mix(x.light ? "000000":"FFFFFF",x.light ? 0.21:0.08)
                    a[i]=tone.hex
                }
                themes.append(Theme(id:x.id+" · "+name,colors:a))
            }
        }
        return themes
    }()
}
struct Backdrop:Identifiable {
    let id:String
    let stops:[String]
    let silk:Bool
    init(_ name:String,_ colors:String,_ waves:Bool=false){
        id=name; stops=colors.components(separatedBy:" "); silk=waves
    }
    static let all=[
        Backdrop("Sunset","292075 7662EE CF86F3 FFA38B FFDE99",true),
        Backdrop("Ocean","0D2F77 246DE5 41B5FF 48E4DF C3FBFC",true),
        Backdrop("Cherry Blossom","852453 E24672 FF8698 FFB983 FFE6D0",true),
        Backdrop("Jade","042F35 00867B 42C99B B4E282 F2F6BB",true),
        Backdrop("Amber","251B20 83471E E88536 FFB839 FFE491",true),
        Backdrop("Silver","161821 42475B 858DA3 CDD3DC FDFDFF",true),
        Backdrop("Twilight","111D4F 484BA5 AE80DE"),
        Backdrop("Iceberg","0A687B 50B7E6 C2F5F1"),
        Backdrop("Lavender","A99AF6 F1ACE1 F9D7DB"),
        Backdrop("Sunrise","FB6578 FFA36C FFE7B1"),
        Backdrop("Green Tea","50B2A2 A9E6B5 F1F6C8"),
        Backdrop("Graphite","0F1116 272C36 3B4250")
    ]
}
enum FileKind:String,Codable,CaseIterable {
    case png="PNG",jpg="JPEG",pdf="PDF",html="HTML",rtf="RTF"
    var ext:String { self == .jpg ? "jpg" : rawValue.lowercased() }
    var image:Bool { self == .jpg || self == .png }
}
struct Style:Codable,Equatable {
    var themeName="Midnight"
    var overrides:[String]?
    var backdrop=0
    var customA="8363E8",customB="FFAF91"
    var fontName="Menlo"
    var fontSize:CGFloat=20
    var spacing:CGFloat=1.55
    var padding:CGFloat=64
    var radius:CGFloat=18
    var width:CGFloat=860
    var automatic=false
    var numbers=true
    var dots=true
    var caption=true
    var shadow=true
    var start=1
    var scale=2
    var kind=FileKind.png
    var jpegQuality:CGFloat=0.94
    var blur:CGFloat=0,shade:CGFloat=0
    var lines=""
    var theme:Theme {
        if let a=overrides,a.count==Theme.roles.count { return Theme(id:"Custom",colors:a) }
        return Theme.all.first(where:{$0.id==themeName}) ?? Theme.all[0]
    }
    var background:Backdrop? {
        if backdrop == -1 {return nil}
        if backdrop == -2 {return Backdrop("Solid Color", customA+" "+customA)}
        if backdrop == -3 {return Backdrop("Gradient",customA+" "+customB)}
        return Backdrop.all.indices.contains(backdrop) ? Backdrop.all[backdrop] : Backdrop.all[0]
    }
    var font:NSFont { NSFont(name:fontName,size:fontSize) ?? .monospacedSystemFont(ofSize:fontSize,weight:.regular) }
    func emphasized(_ n:Int) -> Bool {
        lines.split(separator:",").contains { item in
            let range=item.split(separator:"-").compactMap{ Int($0.trimmingCharacters(in:.whitespaces)) }
            guard let a=range.first,let b=range.last else{return false}
            return a<=n && n<=b
        }
    }
}
let demo = #"""
func greeting(for name: String) -> String {
    let hour = Calendar.current.component(
        .hour, from: Date()
    )
    let day = (6..<18).contains(hour)
    let icon = day ? "☀️" : "🌙"
    return "\(icon)  Hello, \(name)!"
}

print(greeting(for: "Tin"))
"""#
