import Foundation
import GarageDomain
import Testing

@Suite struct Odometer {
  @Test func normalIncrement() throws {
    var garage = try Garage()
    try garage.read(1000, on: date(2026, 1, 1))
    try garage.read(1000, on: date(2026, 1, 2))
    try garage.read(1200, on: date(2026, 1, 3))
    #expect(garage.state.latestReading?.value == km(1200))
  }

  @Test func lowerReadingIsBlocked() throws {
    var garage = try Garage()
    try garage.read(5000, on: date(2026, 1, 1))
    #expect(throws: OdometerIssue.self) { try garage.read(4000, on: date(2026, 1, 2)) }
    #expect(garage.state.readings.count == 1)
  }

  @Test func backdatedReadingMustFitBetweenItsNeighbours() throws {
    var garage = try Garage()
    try garage.read(1000, on: date(2026, 1, 1))
    try garage.read(3000, on: date(2026, 3, 1))
    #expect(throws: OdometerIssue.self) { try garage.read(3500, on: date(2026, 2, 1)) }
    #expect(throws: OdometerIssue.self) { try garage.read(900, on: date(2026, 2, 1)) }
    try garage.read(2000, on: date(2026, 2, 1))
    #expect(garage.state.readings.map(\.value) == [km(1000), km(2000), km(3000)])
  }

  @Test func correctionRewritesThePreviousReadingAndKeepsTheReason() throws {
    var garage = try Garage()
    try garage.read(1000, on: date(2026, 1, 1))
    let typo = try garage.read(9000, on: date(2026, 1, 2))
    try garage.read(2000, on: date(2026, 1, 3), resolution: .correctPrevious(reason: "Typo"))
    #expect(garage.state.readings.map(\.value) == [km(1000), km(2000), km(2000)])
    #expect(garage.state.readings[1].eventID == typo.id)
    #expect(garage.events.contains { $0.id == typo.id }, "the original event stays in the ledger")
  }

  @Test func correctionNeedsAReasonAndCannotGoBelowAnEarlierReading() throws {
    var garage = try Garage()
    try garage.read(3000, on: date(2026, 1, 1))
    try garage.read(9000, on: date(2026, 1, 2))
    #expect(throws: OdometerIssue.reasonRequired) {
      try garage.read(4000, on: date(2026, 1, 3), resolution: .correctPrevious(reason: "  "))
    }
    #expect(throws: OdometerIssue.self) {
      try garage.read(2000, on: date(2026, 1, 3), resolution: .correctPrevious(reason: "Typo"))
    }
  }

  @Test func replacementStartsASegmentAndLifetimeDistanceContinues() throws {
    var garage = try Garage()
    try garage.read(100_000, on: date(2026, 1, 1))
    try garage.read(100_500, on: date(2026, 2, 1))
    try garage.read(10, on: date(2026, 3, 1), resolution: .odometerReplaced(reason: "New cluster"))
    try garage.read(260, on: date(2026, 4, 1))
    let readings = garage.state.readings
    #expect(readings.map(\.segment) == [0, 0, 1, 1])
    #expect(readings.map(\.continuousMeters) == [100_000_000, 100_500_000, 100_500_000, 100_750_000])
  }

  @Test func largeJumpWarnsButNeverBlocks() throws {
    var garage = try Garage()
    try garage.read(1000, on: date(2026, 1, 1))
    #expect(!garage.state.isLargeJump(km(2500), takenAt: date(2026, 1, 2), eventID: UUID()))
    #expect(garage.state.isLargeJump(km(2501), takenAt: date(2026, 1, 2), eventID: UUID()))
    try garage.read(50_000, on: date(2026, 1, 2))
  }

  @Test func estimateIsSeparateFromReadings() throws {
    var garage = try Garage()
    try garage.read(1000, on: date(2026, 1, 1))
    #expect(garage.state.estimate(drivenSinceMeters: 0) == nil)
    #expect(garage.state.estimate(drivenSinceMeters: 5000)?.meters == 1_005_000)
    #expect(garage.state.readings.count == 1)
  }
}
