import AppKit
import ImageIO
import CoreImage
import UniformTypeIdentifiers

// Keep the imported photo in this document only. Limit decoding to a useful size.
final class Photo {
    private let original:CGImage
    private static let context=CIContext(options:[.cacheIntermediates:false])
    private var last:(CGFloat,CGImage)?
    init(_ url:URL)throws{
        let opts:[CFString:Any]=[kCGImageSourceCreateThumbnailFromImageAlways:true,kCGImageSourceCreateThumbnailWithTransform:true,kCGImageSourceThumbnailMaxPixelSize:3200]
        guard let source=CGImageSourceCreateWithURL(url as CFURL,nil),
              let img=CGImageSourceCreateThumbnailAtIndex(source,0,opts as CFDictionary) else{
            throw TinCodeError.message("Couldn’t open this image. Try a JPEG or PNG file.")
        }
        original=img
    }
    func image(_ blur:CGFloat)->CGImage {
        if blur==0{return original}
        if let (amount,img)=last,amount==blur{return img}
        let ci=CIImage(cgImage:original)
        let radius=blur*CGFloat(max(original.width,original.height))/1200
        let f=ci.clampedToExtent().applyingGaussianBlur(sigma:radius).cropped(to:ci.extent)
        let result=Photo.context.createCGImage(f,from:ci.extent) ?? original
        last=(blur,result)
        return result
    }
    func draw(in rect:NSRect,style:Style){
        let cg=image(style.blur)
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
