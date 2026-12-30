import Cocoa
import JavaScriptCore

struct Language:Identifiable {
    let id:String
    let label:String
    let aliases:[String]
    func matches(_ q:String)->Bool {
        q.isEmpty || ([id,label]+aliases).contains{$0.localizedCaseInsensitiveContains(q)}
    }
}
struct Token { let range:NSRange; let index:Int }

final class Syntax {
    static let shared = Syntax()
    let js = JSContext()!
    private(set) var languages:[Language]=[]
    var cache:(String,String,[Token])?
    private var entries=[String:Data]()
    private var imports=[String:[String]]()
    private(set) var loaded=Set<String>()
    private func register(_ name:String) {
        guard !loaded.contains(name),let data=entries[name],
              let plain=try? (data as NSData).decompressed(using:.zlib) as Data,
              let script=String(data:plain,encoding:.utf8) else{return}
        loaded.insert(name)
        js.evaluateScript(script)
        for child in imports[name] ?? [] {register(child)}
    }
    init() {
        guard let url=Bundle.main.url(forResource:"Syntax",withExtension:"bin"),
              let data=try? Data(contentsOf:url,options:.mappedIfSafe),
              let archive=try? PropertyListSerialization.propertyList(from:data,format:nil) as? [String:Any],
              let table=archive["entries"] as? [String:Data],
              let deps=archive["imports"] as? [String:[String]],
              let meta=archive["index"] as? [[String]] else {return}
        entries=table
        imports=deps
        register("core")
        // Pass snippet text as a value. It is never evaluated as JavaScript.
        js.evaluateScript("""
        function paintSnippet(s,language) {
          let m=hljs.highlight(s,{language:language,ignoreIllegals:true}), p=0, out=[];
          function visit(n,t) {
            if(typeof n==='string') {
              if(t>1 && n.length) out.push([p,n.length,t]);
              p+=n.length; return;
            }
            let scope=(n.scope||'').split('.')[0];
            let i=({keyword:2,meta:2,selector:2,'selector-tag':2,'selector-id':4,'selector-class':3,
                string:3,regexp:3,addition:3,link:3,quote:3,symbol:3,bullet:3,
                title:4,function:4,built_in:4,section:4,attribute:4,number:5,literal:5,
                type:6,class:6,variable:6,attr:6,property:6,name:6,
                comment:7,doctag:7,operator:8,deletion:8,tag:8,subst:1,params:1})[scope] || t;
            if((n.scope||'').startsWith('title.class')) i=6;
            n.children.forEach(c=>visit(c,i));
          }
          visit(m._emitter.rootNode,1);
          return out;
        }
        """)
        languages=meta.map{Language(id:$0[0],label:$0[0]=="xml" ? "HTML / XML" : $0[1],aliases:Array($0.dropFirst(2)))}.sorted{$0.label.localizedCaseInsensitiveCompare($1.label) == .orderedAscending}
    }
    var popular:[String] { ["swift","javascript","typescript","python","java","sql","cpp","csharp","css","xml","json","go","rust","bash","php","kotlin","plaintext"] }
    func forFile(_ filename:String)->String? {
        let name=filename.lowercased()
        let ext=(name as NSString).pathExtension
        let key=ext.isEmpty ? name : ext
        if let preferred=["html":"xml","svg":"xml","m":"objectivec","tsx":"typescript","jsx":"javascript","sh":"bash","zsh":"bash","rs":"rust","h":"c","txt":"plaintext","md":"markdown","vue":"xml","kt":"kotlin","py":"python","cs":"csharp","ps1":"powershell","rb":"ruby","ipynb":"json","ts":"typescript","js":"javascript","yml":"yaml","cxx":"cpp","hpp":"cpp","dax":"excel"][key] {return preferred}
        return languages.first{$0.id==key || $0.aliases.contains(key)}?.id
    }
    func detect(_ code:String)->String {
        let candidates=popular+["ruby","c","yaml","dart","markdown","r","dockerfile"]
        candidates.forEach(register)
        let h=js.objectForKeyedSubscript("hljs")
        let s=h?.invokeMethod("highlightAuto",withArguments:[String(code.prefix(3000)),candidates])
        return s?.objectForKeyedSubscript("language")?.toString().flatMap{v in v=="undefined" ? nil:v} ?? "plaintext"
    }
    func tokens(_ code:String,_ lang:String)->[Token] {
        if let c=cache, c.1==lang,c.0.utf8.elementsEqual(code.utf8){return c.2}
        register(lang)
        let n=code.utf16.count
        let result=js.objectForKeyedSubscript("paintSnippet")?.call(withArguments:[code,lang])?.toArray() as? [[Int]] ?? []
        let tokens=result.compactMap{ a -> Token? in
            guard a.count==3,a[2]>1,a[2]<9,a[0]>=0,a[0]+a[1]<=n else{return nil}
            return Token(range:NSRange(location:a[0],length:a[1]),index:a[2])
        }
        cache=(code,lang,tokens)
        return tokens
    }
    func rich(_ code:String,_ lang:String,_ style:Style)->NSAttributedString {
        let para=NSMutableParagraphStyle()
        para.lineBreakMode = .byCharWrapping
        para.minimumLineHeight = ceil(style.fontSize*style.spacing)
        para.maximumLineHeight = para.minimumLineHeight
        para.tabStops=[]
        para.defaultTabInterval=ceil((" " as NSString).size(withAttributes:[.font:style.font]).width*4)
        let colors=style.theme.colors.map{ NSColor(hex:$0) }
        let rich=NSMutableAttributedString(string:code, attributes:[.foregroundColor:colors[1],.font:style.font,.paragraphStyle:para,.ligature:0])
        for t in tokens(code,lang) {rich.addAttribute(.foregroundColor,value:colors[t.index],range:t.range)}
        return rich
    }
}
struct Snippet {
    var code=demo,lang="swift",title="Greeting.swift"
    var style=Style()
    var photo:Photo?=nil
}
extension String {
    var clean:String { replacingOccurrences(of:"\r\n",with:"\n").replacingOccurrences(of:"\r",with:"\n") }
    var escaped:String {
        replacingOccurrences(of:"&",with:"&amp;").replacingOccurrences(of:"<",with:"&lt;").replacingOccurrences(of:">",with:"&gt;").replacingOccurrences(of:"\"",with:"&quot;").replacingOccurrences(of:"'",with:"&#39;")
    }
}
