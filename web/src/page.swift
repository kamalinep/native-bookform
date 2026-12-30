import AppKit
// cuts the app's property page into the part that scrolls and the bar at the bottom, without the prototype's version button
let a=CommandLine.arguments,s=NSBitmapImageRep(data:try!Data(contentsOf:URL(fileURLWithPath:a[1])))!.cgImage!
let w=s.width,h=s.height
func ctx(_ w:Int,_ h:Int)->CGContext{CGContext(data:nil,width:w,height:h,bitsPerComponent:8,bytesPerRow:0,space:CGColorSpace(name:CGColorSpace.sRGB)!,bitmapInfo:CGImageAlphaInfo.noneSkipLast.rawValue)!}
let c=ctx(w,h);c.draw(s,in:CGRect(x:0,y:0,width:w,height:h))
let strip=s.cropping(to:CGRect(x:1138,y:1860,width:w-1138,height:4))!
c.draw(strip,in:CGRect(x:1138,y:h-2080,width:w-1138,height:200))
let all=c.makeImage()!
func save(_ y:Int,_ hh:Int,_ f:String){let W=1000,H=Int((Double(hh)*1000/Double(w)).rounded()),d=ctx(W,H);d.interpolationQuality = .high;d.draw(all.cropping(to:CGRect(x:0,y:y,width:w,height:hh))!,in:CGRect(x:0,y:0,width:W,height:H))
 try!NSBitmapImageRep(cgImage:d.makeImage()!).representation(using:.jpeg,properties:[.compressionFactor:0.74])!.write(to:URL(fileURLWithPath:f));print(f,W,H)}
save(0,2206,a[2]);save(2206,h-2206,a[3])
