import Foundation
import AppKit
import PDFKit
let args=CommandLine.arguments
let pdf=PDFDocument(url:URL(fileURLWithPath:args[1]))!
let out=URL(fileURLWithPath:args[2],isDirectory:true)
for nstr in args.dropFirst(3) {
  let n=Int(nstr)!
  let p=pdf.page(at:n-1)!
  let bounds=p.bounds(for:.mediaBox)
  let im=p.thumbnail(of:NSSize(width:842,height:600),for:.mediaBox)
  let b=NSBitmapImageRep(data:im.tiffRepresentation!)!
  print("\(n)\t\(bounds.width)\t\(bounds.height)")
  try! b.representation(using:.png,properties:[:])!.write(to:out.appendingPathComponent("\(n).png"))
}
