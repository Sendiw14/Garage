import CoreImage
import Foundation
import GarageDesign
import Observation
import SwiftUI
import UIKit
import Vision

/// The owner's own photo of each vehicle, already cut out of its background. Nothing leaves the device.
/// Kept as files beside the ledger, not in it: a photo is decoration, and the ledger stays small and hashable.
@Observable
public final class VehiclePhotos {
  /// Bumped on every change, so a view that shows a photo draws the new one.
  public private(set) var revision = 0
  @ObservationIgnored private let folder: URL
  @ObservationIgnored private var cache: [UUID: UIImage] = [:]
  @ObservationIgnored private var missing: Set<UUID> = []

  public init(folder: URL = .applicationSupportDirectory.appending(path: "Garage/VehiclePhotos")) {
    self.folder = folder
  }

  public func image(for vehicleID: UUID) -> UIImage? {
    _ = revision
    if let cached = cache[vehicleID] { return cached }
    if missing.contains(vehicleID) { return nil }
    guard let image = UIImage(contentsOfFile: url(for: vehicleID).path(percentEncoded: false)) else {
      missing.insert(vehicleID)
      return nil
    }
    cache[vehicleID] = image
    return image
  }

  public func hasPhoto(for vehicleID: UUID) -> Bool { image(for: vehicleID) != nil }

  /// Stores a cut-out, replacing any earlier photo of the same vehicle.
  public func save(_ png: Data, for vehicleID: UUID) throws {
    try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
    try png.write(to: url(for: vehicleID), options: [.atomic, .completeFileProtection])
    forget(vehicleID)
  }

  public func remove(for vehicleID: UUID) throws {
    let file = url(for: vehicleID)
    if FileManager.default.fileExists(atPath: file.path(percentEncoded: false)) {
      try FileManager.default.removeItem(at: file)
    }
    forget(vehicleID)
  }

  private func forget(_ vehicleID: UUID) {
    cache[vehicleID] = nil
    missing.remove(vehicleID)
    revision += 1
  }

  private func url(for vehicleID: UUID) -> URL {
    folder.appending(path: "\(vehicleID.uuidString).png")
  }
}

/// Studio-Lift: lifts the vehicle out of a photo with Vision's subject masking, on the device.
nonisolated enum StudioLift {
  enum Failure: Error {
    case unreadable, noSubject
  }

  /// Runs away from the main actor, because a large photo takes a moment. Returns a PNG with a clear background.
  @concurrent static func cutOut(_ data: Data, longestSide: CGFloat = 2048) async throws -> Data {
    guard let photo = UIImage(data: data), let upright = upright(photo, longestSide: longestSide) else {
      throw Failure.unreadable
    }
    let request = VNGenerateForegroundInstanceMaskRequest()
    let handler = VNImageRequestHandler(cgImage: upright, options: [:])
    try handler.perform([request])
    guard let result = request.results?.first, !result.allInstances.isEmpty else { throw Failure.noSubject }
    let buffer = try result.generateMaskedImage(
      ofInstances: result.allInstances, from: handler, croppedToInstancesExtent: true)
    guard let sRGB = CGColorSpace(name: CGColorSpace.sRGB),
      let png = CIContext().pngRepresentation(of: CIImage(cvPixelBuffer: buffer), format: .RGBA8, colorSpace: sRGB)
    else { throw Failure.unreadable }
    return png
  }

  /// Draws the photo the right way up (camera photos often carry a rotation flag) and no larger than needed.
  private static func upright(_ photo: UIImage, longestSide: CGFloat) -> CGImage? {
    let longest = max(photo.size.width, photo.size.height)
    guard longest > 0 else { return nil }
    let scale = min(1, longestSide / longest)
    let size = CGSize(width: (photo.size.width * scale).rounded(), height: (photo.size.height * scale).rounded())
    let format = UIGraphicsImageRendererFormat()
    format.scale = 1
    return UIGraphicsImageRenderer(size: size, format: format)
      .image { _ in photo.draw(in: CGRect(origin: .zero, size: size)) }
      .cgImage
  }
}

/// A cut-out photo standing on a soft shadow, used in place of the drawing once the owner adds one.
struct LiftedPhoto: View {
  let image: UIImage

  var body: some View {
    Image(uiImage: image)
      .resizable()
      .scaledToFit()
      .background(alignment: .bottom) {
        Ellipse()
          .fill(.black.opacity(0.28))
          .frame(height: 14)
          .padding(.horizontal, Spacing.l)
          .blur(radius: 8)
          .offset(y: 6)
      }
  }
}
