import Foundation
import GarageDomain
import Testing

@Suite struct VehiclePaintEncoding {
  private let zone = "Asia/Colombo"

  /// Records written before paint existed must keep their exact bytes, or every stored hash breaks.
  @Test func aVehicleWithoutPaintEncodesExactlyAsBefore() throws {
    let info = VehicleInfo(name: "Daily", bodyType: .hatchback, distanceUnit: .kilometers, homeZoneID: zone)
    let bytes = try EventPayload.vehicleAdded(info).encoded()
    let text = String(decoding: bytes, as: UTF8.self)
    let expected =
      #"{"bodyType":"hatchback","distanceUnit":"kilometers","#
      + #""homeZoneID":"Asia\/Colombo","isSample":false,"name":"Daily"}"#
    #expect(text == expected)
  }

  @Test func oldBytesDecodeWithNoPaint() throws {
    let old = Data(
      #"{"bodyType":"sedan","distanceUnit":"miles","homeZoneID":"UTC","isSample":true,"name":"Weekend"}"#.utf8)
    guard case .vehicleAdded(let info) = try EventPayload(kind: "vehicleAdded", version: 1, data: old) else {
      Issue.record("wrong payload kind")
      return
    }
    #expect(info.paint == nil)
    #expect(info.name == "Weekend")
  }

  @Test func paintRoundTrips() throws {
    for paint in VehiclePaint.allCases {
      let info = VehicleInfo(name: "Car", bodyType: .sedan, distanceUnit: .miles, homeZoneID: zone, paint: paint)
      let bytes = try EventPayload.vehicleAdded(info).encoded()
      #expect(try EventPayload(kind: "vehicleAdded", version: 1, data: bytes) == .vehicleAdded(info))
    }
  }
}
