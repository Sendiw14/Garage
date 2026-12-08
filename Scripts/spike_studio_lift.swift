// M00 Studio-Lift spike (plan 17.2): runs Vision foreground instance masking over a folder of photos.
// Usage: swift Scripts/spike_studio_lift.swift <photo folder> <output folder>
// Pass condition needs a human to judge each cut-out: at least 30 of 40 acceptable.
import AppKit
import CoreImage
import Foundation
import Vision

let arguments = CommandLine.arguments
guard arguments.count == 3 else {
  print("usage: swift spike_studio_lift.swift <photos> <output>")
  exit(64)
}
let input = URL(filePath: arguments[1])
let output = URL(filePath: arguments[2])
try FileManager.default.createDirectory(at: output, withIntermediateDirectories: true)
let photos = try FileManager.default.contentsOfDirectory(at: input, includingPropertiesForKeys: nil)
  .filter { ["jpg", "jpeg", "png", "heic"].contains($0.pathExtension.lowercased()) }
  .sorted { $0.lastPathComponent < $1.lastPathComponent }

var lifted = 0
for photo in photos {
  let start = Date()
  let request = VNGenerateForegroundInstanceMaskRequest()
  let handler = VNImageRequestHandler(url: photo)
  do {
    try handler.perform([request])
    guard let result = request.results?.first, !result.allInstances.isEmpty else {
      print("\(photo.lastPathComponent): no subject (clean failure)")
      continue
    }
    let buffer = try result.generateMaskedImage(
      ofInstances: result.allInstances, from: handler, croppedToInstancesExtent: true)
    let image = CIImage(cvPixelBuffer: buffer)
    try CIContext().writePNGRepresentation(
      of: image, to: output.appending(path: photo.deletingPathExtension().lastPathComponent + ".png"),
      format: .RGBA8, colorSpace: CGColorSpace(name: CGColorSpace.sRGB)!)
    lifted += 1
    print(
      "\(photo.lastPathComponent): \(result.allInstances.count) subject(s), "
        + "\(Int(image.extent.width))x\(Int(image.extent.height)), \(Int(Date().timeIntervalSince(start) * 1000)) ms")
  } catch {
    print("\(photo.lastPathComponent): failed: \(error.localizedDescription)")
  }
}
print("lifted \(lifted) of \(photos.count)")
