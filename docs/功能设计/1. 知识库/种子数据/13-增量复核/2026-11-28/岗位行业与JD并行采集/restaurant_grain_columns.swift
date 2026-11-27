import Foundation
import PDFKit
let presets:[(String,[(Int,Int)],Double,Double,Double)]=[
("restaurant",[(8,5),(9,5),(10,4),(11,3),(12,2),(13,2),(14,1)],174,367,670),
("grain",[(8,5),(9,5),(10,4),(11,4),(12,3),(13,3),(14,2),(15,2),(16,1)],164,351,620)]
for (f,pages,x1,x2,firstY) in presets {
 let d=PDFDocument(url:URL(fileURLWithPath:f+".pdf"))!
 for (i,level) in pages {
  let p=d.page(at:i-1)!
  let s=(p.selection(for:CGRect(x:x1,y:37,width:x2-x1,height:(i==8 ? firstY: 774)-37))?.string ?? "")
  try! s.write(toFile:f+".column."+String(level)+"."+String(i)+".txt",atomically:true,encoding:.utf8)
 }
}
