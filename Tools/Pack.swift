import Foundation
import JavaScriptCore

// Index the pinned Highlight.js build once. The app only loads requested grammars.
let arguments=CommandLine.arguments
let source=try String(contentsOfFile:arguments[1],encoding:.utf8)
let marker="/*! `"
let parts=source.components(separatedBy:marker)
guard parts.count==193,let js=JSContext() else { fatalError("Unexpected grammar bundle") }
js.evaluateScript(source)
let index=js.evaluateScript("hljs.listLanguages().map(k=>[k,hljs.getLanguage(k).name||k,...(hljs.getLanguage(k).aliases||[])])")!.toArray() as! [[String]]
let pattern=try NSRegularExpression(pattern:#"subLanguage:\s*("[^"]+"|\[[^\]]*\])"#)
func compressed(_ text:String)throws -> Data {
    try (Data(text.utf8) as NSData).compressed(using:.zlib) as Data
}
var entries=["core":try compressed(parts[0])]
var imports=[String:[String]]()
for part in parts.dropFirst(){
    let name=String(part.prefix(while:{$0 != "`"}))
    guard part.contains("hljs.registerLanguage(\""+name+"\""),entries[name]==nil else { fatalError("Invalid module "+name) }
    entries[name]=try compressed(marker+part)
    var deps=Set<String>()
    for match in pattern.matches(in:part,range:NSRange(part.startIndex...,in:part)){
        let value=(part as NSString).substring(with:match.range(at:1))
        for dep in value.split(separator:"\"") where entries[String(dep)] != nil || index.contains(where:{$0[0]==dep}) {
            if dep != name {deps.insert(String(dep))}
        }
    }
    if !deps.isEmpty { imports[name]=deps.sorted() }
}
guard index.count==192,index.allSatisfy({entries[$0[0]] != nil}) else{fatalError("Incomplete language index")}
let archive=try PropertyListSerialization.data(fromPropertyList:["index":index,"entries":entries,"imports":imports],format:.binary,options:0)
try archive.write(to:URL(fileURLWithPath:arguments[2]),options:.atomic)
