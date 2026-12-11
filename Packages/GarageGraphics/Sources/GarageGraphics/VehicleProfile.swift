import GarageDomain
import SwiftUI

/// Side profile of a body type, nose to the right, in a 400 by 150 space with the ground at y = 132.
/// Generic by design: it says "a sedan", never a particular model (plan 5.1).
nonisolated struct VehicleProfile {
  static let size = CGSize(width: 400, height: 150)
  static let ground: CGFloat = 132

  var rearEnd: CGFloat
  var frontEnd: CGFloat
  var rearAxle: CGFloat
  var frontAxle: CGFloat
  var wheelRadius: CGFloat
  var beltline: CGFloat
  var roof: CGFloat
  var roofRear: CGFloat
  var roofFront: CGFloat
  var windscreenBase: CGFloat
  var rearGlassBase: CGFloat
  /// Height of the tail where it meets the rear glass: a boot lid for a sedan, a hatch lip otherwise.
  var tailTop: CGFloat

  init(_ bodyType: BodyType) {
    switch bodyType {
    case .sedan:
      (rearEnd, frontEnd, rearAxle, frontAxle, wheelRadius) = (18, 384, 92, 308, 25)
      (beltline, roof, roofRear, roofFront, windscreenBase, rearGlassBase, tailTop) = (72, 32, 150, 224, 276, 94, 71)
    case .hatchback:
      (rearEnd, frontEnd, rearAxle, frontAxle, wheelRadius) = (52, 360, 104, 296, 25)
      (beltline, roof, roofRear, roofFront, windscreenBase, rearGlassBase, tailTop) = (72, 30, 92, 214, 268, 68, 76)
    case .suv:
      (rearEnd, frontEnd, rearAxle, frontAxle, wheelRadius) = (24, 380, 96, 306, 29)
      (beltline, roof, roofRear, roofFront, windscreenBase, rearGlassBase, tailTop) = (66, 18, 60, 222, 276, 40, 58)
    case .wagon:
      (rearEnd, frontEnd, rearAxle, frontAxle, wheelRadius) = (16, 384, 92, 306, 25)
      (beltline, roof, roofRear, roofFront, windscreenBase, rearGlassBase, tailTop) = (72, 32, 44, 222, 276, 30, 60)
    case .coupe:
      (rearEnd, frontEnd, rearAxle, frontAxle, wheelRadius) = (30, 380, 100, 306, 25)
      (beltline, roof, roofRear, roofFront, windscreenBase, rearGlassBase, tailTop) = (74, 40, 148, 226, 282, 64, 74)
    case .pickup:
      // The tail line runs flat to the cab: that is the load bed.
      (rearEnd, frontEnd, rearAxle, frontAxle, wheelRadius) = (14, 388, 84, 318, 28)
      (beltline, roof, roofRear, roofFront, windscreenBase, rearGlassBase, tailTop) = (68, 22, 170, 236, 284, 166, 70)
    case .van:
      (rearEnd, frontEnd, rearAxle, frontAxle, wheelRadius) = (20, 382, 86, 316, 26)
      (beltline, roof, roofRear, roofFront, windscreenBase, rearGlassBase, tailTop) = (70, 12, 44, 264, 322, 34, 24)
    }
  }

  private var axleY: CGFloat { Self.ground - wheelRadius }
  private var sill: CGFloat { Self.ground - 18 }
  private var arch: CGFloat { wheelRadius + 6 }

  var body: Path {
    var path = Path()
    path.move(to: CGPoint(x: rearEnd + 6, y: sill))
    path.addLine(to: CGPoint(x: rearEnd, y: tailTop + 18))
    path.addQuadCurve(to: CGPoint(x: rearEnd + 10, y: tailTop), control: CGPoint(x: rearEnd, y: tailTop + 3))
    path.addLine(to: CGPoint(x: rearGlassBase, y: tailTop - 2))
    path.addQuadCurve(
      to: CGPoint(x: roofRear, y: roof + 2), control: CGPoint(x: (rearGlassBase + roofRear) / 2 - 4, y: roof + 6))
    path.addQuadCurve(to: CGPoint(x: roofFront, y: roof), control: CGPoint(x: (roofRear + roofFront) / 2, y: roof - 6))
    path.addLine(to: CGPoint(x: windscreenBase, y: beltline))
    path.addQuadCurve(to: CGPoint(x: frontEnd - 8, y: beltline + 18), control: CGPoint(x: frontEnd - 44, y: beltline + 3))
    path.addQuadCurve(to: CGPoint(x: frontEnd, y: sill - 8), control: CGPoint(x: frontEnd + 1, y: beltline + 24))
    path.addQuadCurve(to: CGPoint(x: frontEnd - 12, y: sill), control: CGPoint(x: frontEnd - 1, y: sill))
    for axle in [frontAxle, rearAxle] {
      path.addLine(to: CGPoint(x: axle + arch, y: sill))
      path.addArc(
        center: CGPoint(x: axle, y: sill), radius: arch, startAngle: .degrees(0), endAngle: .degrees(180),
        clockwise: true)
    }
    path.closeSubpath()
    return path
  }

  var glass: Path {
    var path = Path()
    let base = beltline - 3
    path.move(to: CGPoint(x: rearGlassBase + 16, y: base))
    path.addQuadCurve(
      to: CGPoint(x: roofRear + 4, y: roof + 9), control: CGPoint(x: (rearGlassBase + roofRear) / 2 + 6, y: roof + 14))
    path.addQuadCurve(
      to: CGPoint(x: roofFront - 3, y: roof + 7), control: CGPoint(x: (roofRear + roofFront) / 2, y: roof + 2))
    path.addLine(to: CGPoint(x: windscreenBase - 12, y: base))
    path.closeSubpath()
    let pillar = (roofRear + roofFront) / 2
    path.move(to: CGPoint(x: pillar, y: roof + 5))
    path.addLine(to: CGPoint(x: pillar + 6, y: base))
    return path
  }

  var details: Path {
    var path = Path()
    // Door shut line, door handle and the character line along the flank.
    let pillar = (roofRear + roofFront) / 2 + 6
    path.move(to: CGPoint(x: pillar, y: beltline - 3))
    path.addLine(to: CGPoint(x: pillar - 2, y: sill))
    path.move(to: CGPoint(x: pillar - 26, y: beltline + 9))
    path.addLine(to: CGPoint(x: pillar - 12, y: beltline + 9))
    path.move(to: CGPoint(x: rearEnd + 6, y: beltline + 14))
    path.addLine(to: CGPoint(x: rearAxle - arch - 2, y: beltline + 14))
    path.move(to: CGPoint(x: frontEnd - 24, y: beltline + 17))
    path.addLine(to: CGPoint(x: frontEnd - 8, y: beltline + 20))
    return path
  }

  var wheels: Path {
    var path = Path()
    for axle in [rearAxle, frontAxle] {
      for radius in [wheelRadius, wheelRadius * 0.55, wheelRadius * 0.14] {
        path.addEllipse(
          in: CGRect(x: axle - radius, y: axleY - radius, width: radius * 2, height: radius * 2))
      }
    }
    return path
  }

  /// The post between the side windows, drawn in paint on the poster car.
  var pillar: Path {
    var path = Path()
    let pillar = (roofRear + roofFront) / 2
    path.move(to: CGPoint(x: pillar, y: roof + 5))
    path.addLine(to: CGPoint(x: pillar + 6, y: beltline - 3))
    return path
  }

  /// Both wheels as filled discs, at a fraction of the tyre radius: 1 for the tyre, less for rim and hub.
  func wheelDiscs(_ fraction: CGFloat) -> Path {
    var path = Path()
    let radius = wheelRadius * fraction
    for axle in [rearAxle, frontAxle] {
      path.addEllipse(in: CGRect(x: axle - radius, y: axleY - radius, width: radius * 2, height: radius * 2))
    }
    return path
  }

  /// Head lamp at the nose and tail lamp at the back, as small rounded slots.
  var headLamp: Path {
    Path(roundedRect: CGRect(x: frontEnd - 22, y: beltline + 11, width: 16, height: 6), cornerRadius: 3)
  }

  var tailLamp: Path {
    Path(roundedRect: CGRect(x: rearEnd + 2, y: tailTop + 6, width: 8, height: 10), cornerRadius: 3)
  }

  /// The lower part of the flank, shaded on the poster car so the body reads as a solid.
  var lowerFlank: CGRect {
    CGRect(x: 0, y: beltline + 24, width: Self.size.width, height: Self.ground - beltline - 24)
  }

  var groundLine: Path {
    var path = Path()
    path.move(to: CGPoint(x: 6, y: Self.ground + 1))
    path.addLine(to: CGPoint(x: 394, y: Self.ground + 1))
    return path
  }

  /// Where a component sits on the drawing, and where its label goes.
  func marker(_ area: MaintenanceArea) -> (point: CGPoint, label: CGPoint)? {
    switch area {
    case .tires: (CGPoint(x: rearAxle, y: Self.ground), CGPoint(x: rearAxle, y: Self.ground + 11))
    case .brakes: (CGPoint(x: frontAxle, y: axleY), CGPoint(x: frontAxle, y: Self.ground + 11))
    case .battery: (CGPoint(x: windscreenBase + 22, y: beltline + 14), CGPoint(x: windscreenBase + 12, y: roof + 6))
    case .fluids: (CGPoint(x: frontEnd - 34, y: beltline + 22), CGPoint(x: frontEnd - 14, y: beltline - 14))
    case .other: nil
    }
  }
}
