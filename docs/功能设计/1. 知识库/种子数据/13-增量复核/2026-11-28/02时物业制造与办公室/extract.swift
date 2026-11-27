import Foundation
import PDFKit
let d=PDFDocument(url: URL(fileURLWithPath:CommandLine.arguments[1]))!
for pageNo in 0..<d.pageCount {
  let p=d.page(at:pageNo)!
  if let s=p.selection(for:p.bounds(for:.mediaBox)) {
    for l in s.selectionsByLine() {
      let r=l.bounds(for:p)
      print("\(pageNo+1)\t\(Int(r.minX))\t\(Int(r.maxX))\t\(Int(r.minY))\t\(l.string ?? "")")
    }
  }
}
