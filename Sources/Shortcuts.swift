import AppIntents
import UniformTypeIdentifiers
import Foundation
struct MakeCodeImage:AppIntent {
    static let title: LocalizedStringResource = "Create Code Image"
    static let description = IntentDescription("Highlight a code snippet and return a PNG image using TinCedor.")
    static let openAppWhenRun = false
    @Parameter(title:"Source Code") var code:String
    @Parameter(title:"Language (e.g. swift, js, python, sql)") var language:String?
    @Parameter(title:"Filename") var filename:String?
    @MainActor func generate(_ text:String,_ syntax:String?,_ name:String?) throws ->Data {
        let code=text.clean
        try validate(code)
        let sy=Syntax.shared
        var s=Style()
        if let d=UserDefaults.standard.data(forKey:"appearance1"), let pref=try? JSONDecoder().decode(Style.self,from:d) {s=pref}
        s.lines="";s.start=1
        let lang=syntax.flatMap{sy.forFile($0)} ?? name.flatMap{sy.forFile($0)} ?? sy.detect(code)
        let doc=Snippet(code:code,lang:lang,title:name ?? "",style:s)
        return try Layout(doc).export(.png)
    }
    @MainActor func perform() async throws -> some IntentResult & ReturnsValue<IntentFile>{
        let data=try generate(code,language,filename)
        return .result(value:IntentFile(data:data,filename:"TinCedor.png",type:.png))
    }
}
