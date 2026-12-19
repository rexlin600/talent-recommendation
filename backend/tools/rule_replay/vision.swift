import Foundation
import Vision
let data = FileHandle.standardInput.readDataToEndOfFile()
let request = VNRecognizeTextRequest()
request.recognitionLevel = .accurate
request.recognitionLanguages = ["zh-Hans", "en-US"]
request.usesLanguageCorrection = true
try VNImageRequestHandler(data:data).perform([request])
for observation in request.results ?? [] {
    if let line = observation.topCandidates(1).first {
        print(line.string)
    }
}
