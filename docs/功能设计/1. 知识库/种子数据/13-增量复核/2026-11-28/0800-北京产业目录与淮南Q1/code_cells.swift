import Foundation
import PDFKit
let args=CommandLine.arguments
let d3=PDFDocument(url:URL(fileURLWithPath:args[2]))!
let d4=PDFDocument(url:URL(fileURLWithPath:args[3]))!
let t=try String(contentsOfFile:args[1],encoding:.utf8)
for row in t.split(separator:"\n").dropFirst(){
 let c=row.split(separator:"\t")
 guard c[0]=="3" || c[0]=="4" else{continue}
 let p=(c[0]=="3" ? d3 : d4).page(at:Int(c[2])!-1)!
 let h=Double(p.bounds(for:.mediaBox).height)
 let top=Double(c[4])!, b=Double(c[5])!
 let x:Double=c[0]=="3" ? 206:693
 let w:Double=c[0]=="3" ? 54:81
 let box=CGRect(x:x,y:h*(1-b/595)+1,width:w,height:h*(b-top)/595-2)
 let s=(p.selection(for:box)?.string ?? "").split(whereSeparator:{$0.isWhitespace}).joined()
 print("\(c[0])\t\(c[1])\t\(c[2])\t\(s.isEmpty ? "-" : s)")
}
