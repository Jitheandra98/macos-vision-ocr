import Foundation
import Vision
import ImageIO
let args = CommandLine.arguments
if args.count != 3 { fatalError("usage: vision_ocr inputs.txt output_dir") }
let paths = try String(contentsOfFile: args[1], encoding: .utf8).split(separator: "\n").map(String.init)
let destination = URL(fileURLWithPath: args[2], isDirectory: true)
let work = DispatchQueue(label: "zone.ocr2", attributes: .concurrent)
let group = DispatchGroup()
let limit = DispatchSemaphore(value: Int(ProcessInfo.processInfo.environment["OCR_PAR"] ?? "6")!)
let lock = NSLock()
var completed = 0
let started = Date()
for path in paths {
    limit.wait(); group.enter()
    work.async {
        defer { limit.signal(); group.leave() }
        autoreleasepool {
            let url = URL(fileURLWithPath: path)
            let output = destination.appendingPathComponent(url.deletingPathExtension().lastPathComponent + ".json")
            if FileManager.default.fileExists(atPath: output.path) {
                lock.lock(); completed += 1; lock.unlock(); return
            }
            do {
                guard let src = CGImageSourceCreateWithURL(url as CFURL, nil), let img = CGImageSourceCreateImageAtIndex(src, 0, nil) else { throw NSError(domain:"image",code:1) }
                let request = VNRecognizeTextRequest()
                request.recognitionLevel = (ProcessInfo.processInfo.environment["OCR_FAST"] != nil) ? .fast : .accurate
                request.usesLanguageCorrection = false
                request.recognitionLanguages = ["en-US"]
                request.minimumTextHeight = 0.003
                let handler = VNImageRequestHandler(cgImage: img, options: [:])
                try handler.perform([request])
                var items = [[String:Any]]()
                for obs in request.results ?? [] {
                    guard let candidate = obs.topCandidates(1).first else { continue }
                    let b = obs.boundingBox
                    items.append(["text":candidate.string,"confidence":candidate.confidence,
                      "x":b.minX*Double(img.width),"y":(1-b.maxY)*Double(img.height),
                      "w":b.width*Double(img.width),"h":b.height*Double(img.height)])
                }
                let object: [String:Any] = ["path":path,"width":img.width,"height":img.height,"items":items]
                let data = try JSONSerialization.data(withJSONObject:object,options:[.sortedKeys])
                try data.write(to:output,options:.withoutOverwriting)
            } catch {
                let obj:[String:Any] = ["path":path,"error":String(describing:error)]
                if let data = try? JSONSerialization.data(withJSONObject:obj) { try? data.write(to:output,options:.withoutOverwriting) }
            }
            lock.lock(); completed += 1
            if completed % 200 == 0 { print("OCR \(completed)/\(paths.count) in \(Int(Date().timeIntervalSince(started)))s"); fflush(stdout) }
            lock.unlock()
        }
    }
}
group.wait()
print("OCR COMPLETE \(completed)/\(paths.count)")
