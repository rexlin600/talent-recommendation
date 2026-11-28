import Foundation
import PDFKit
let a=CommandLine.arguments
let pdf=PDFDocument(url:URL(fileURLWithPath:a[1]))!
let t=try String(contentsOfFile:a[2],encoding:.utf8)
print("page\tkind\ttop\tbottom\tserial\temployer\trole\tqty\ttext")
for ln in t.split(separator:"\n").dropFirst() {
 let c=ln.split(separator:"\t")
 let p=pdf.page(at:Int(c[0])!-1)!
 let h=Double(p.bounds(for:.mediaBox).height)
 let width=Double(p.bounds(for:.mediaBox).width)
 let top=Double(c[2])!, b=Double(c[3])!
 func txt(_ x0:Double,_ x1:Double)->String {
   let box=CGRect(x:width*x0/842,y:h*(1-b/595)+0.7,width:width*(x1-x0)/842,height:h*(b-top)/595-1.4)
   return (p.selection(for:box)?.string ?? "").split(whereSeparator:{$0.isWhitespace}).joined(separator:" ")
 }
 let parts = c[1]=="employer" ? [txt(55,86),txt(86,118),"","",""] : ["","",txt(281,316),txt(316,343),txt(411,651)]
 print(ln+"\t"+parts.joined(separator:"\t"))
}
