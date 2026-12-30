import AppKit
import ImageIO
import CoreImage
import UniformTypeIdentifiers

// Keep the imported photo in this document only. Limit decoding to a useful size.
final class Photo {
    private let source:CGImageSource
    private static let context=CIContext(options:[.cacheIntermediates:false])
    private var cached:(size:Int,blur:CGFloat,image:CGImage)?
    init(_ url:URL)throws{
        guard let src=CGImageSourceCreateWithURL(url as CFURL,[kCGImageSourceShouldCache:false] as CFDictionary) else {
            throw TinCedorError.message("Couldn’t open this photo.")
        }
        source=src
        guard image(0,maxPixels:1440) != nil else{
            throw TinCedorError.message("Couldn’t open this image. Try a JPEG or PNG file.")
        }
    }
    func releaseCache(){cached=nil}
    func image(_ blur:CGFloat,maxPixels:Int)->CGImage? {
        let limit=min(3200,max(1,maxPixels))
        if let last=cached,last.size>=limit,last.blur==blur{return last.image}
        let opts:[CFString:Any]=[kCGImageSourceCreateThumbnailFromImageAlways:true,kCGImageSourceCreateThumbnailWithTransform:true,kCGImageSourceThumbnailMaxPixelSize:limit,kCGImageSourceShouldCache:false]
        guard let original=CGImageSourceCreateThumbnailAtIndex(source,0,opts as CFDictionary) else{return cached?.image}
        var result=original
        if blur>0 {
            let ci=CIImage(cgImage:original)
            let radius=blur*CGFloat(max(original.width,original.height))/1200
            let f=ci.clampedToExtent().applyingGaussianBlur(sigma:radius).cropped(to:ci.extent)
            result=Photo.context.createCGImage(f,from:ci.extent) ?? original
        }
        // Larger export buffers belong to the current page only.
        if limit<=1440 {cached=(limit,blur,result)}
        return result
    }
    func draw(in rect:NSRect,style:Style,maxPixels:Int){
        guard let cg=image(style.blur,maxPixels:maxPixels) else{return}
        let w=CGFloat(cg.width),h=CGFloat(cg.height)
        let img=NSImage(cgImage:cg,size:NSSize(width:w,height:h))
        let zoom=max(rect.width/w,rect.height/h)
        let src=NSRect(x:(w-rect.width/zoom)/2,y:(h-rect.height/zoom)/2,width:rect.width/zoom,height:rect.height/zoom)
        img.draw(in:rect,from:src,operation:.sourceOver,fraction:1,respectFlipped:true,hints:[.interpolation:NSImageInterpolation.high])
        NSColor.black.withAlphaComponent(style.shade/100).setFill()
        rect.fill()
    }
}
extension Studio {
    func openBackground(){
        let panel=NSOpenPanel()
        panel.prompt="Choose Background"
        panel.allowedContentTypes=[.png,.jpeg,.heic,.tiff,.webP]
        if panel.runModal() == .OK,let url=panel.url{
            do{ var value=doc;value.photo=try Photo(url);value.style.backdrop = -4;doc=value }
            catch{self.error(error)}
        }
    }
}
