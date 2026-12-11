import Foundation
import GarageDomain
import GarageFeatures
import Testing
import UIKit

@Suite("Redesign stage 2")
struct StageTwoTests {
  private func tinyPNG() -> Data {
    UIGraphicsImageRenderer(size: CGSize(width: 4, height: 2)).pngData { context in
      UIColor.red.setFill()
      context.fill(CGRect(x: 0, y: 0, width: 4, height: 2))
    }
  }

  private func temporaryPhotos() -> VehiclePhotos {
    VehiclePhotos(folder: URL.temporaryDirectory.appending(path: "photos-\(UUID().uuidString)"))
  }

  @Test func photoIsKeptReplacedAndRemoved() throws {
    let photos = temporaryPhotos()
    let vehicle = UUID()
    #expect(photos.image(for: vehicle) == nil)

    try photos.save(tinyPNG(), for: vehicle)
    let afterSave = photos.revision
    #expect(photos.image(for: vehicle) != nil)

    try photos.save(tinyPNG(), for: vehicle)
    #expect(photos.revision > afterSave)

    try photos.remove(for: vehicle)
    #expect(photos.image(for: vehicle) == nil)
    #expect(photos.hasPhoto(for: vehicle) == false)
  }

  @Test func photosBelongToOneVehicleEach() throws {
    let photos = temporaryPhotos()
    let first = UUID()
    let second = UUID()
    try photos.save(tinyPNG(), for: first)
    #expect(photos.hasPhoto(for: first))
    #expect(photos.hasPhoto(for: second) == false)
  }

  @Test func removingAMissingPhotoIsHarmless() throws {
    try temporaryPhotos().remove(for: UUID())
  }

  /// Older records only ever stored the first two values, so they must keep decoding the same way.
  @Test func bodyTypesKeepTheirStoredValues() throws {
    #expect(BodyType.allCases.map(\.rawValue) == ["sedan", "hatchback", "suv", "wagon", "coupe", "pickup", "van"])
    let old = try JSONDecoder().decode([BodyType].self, from: Data(#"["sedan","hatchback"]"#.utf8))
    #expect(old == [.sedan, .hatchback])
  }
}
