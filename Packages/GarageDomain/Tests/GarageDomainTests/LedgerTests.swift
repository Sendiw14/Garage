import Foundation
import GarageDomain
import Testing

private func busyGarage() throws -> Garage {
  var garage = try Garage()
  let oil = TaskDefinition(name: "Oil", distanceInterval: km(10_000))
  try garage.record(.taskDefined(oil), at: date(2025, 1, 1))
  try garage.read(1000, on: date(2026, 1, 1))
  let typo = try garage.read(9000, on: date(2026, 1, 2))
  try garage.read(1500, on: date(2026, 1, 3), resolution: .correctPrevious(reason: "Typo"))
  try garage.record(.service(ServiceEntry(completedTaskIDs: [oil.taskID], odometer: km(1600))), at: date(2026, 1, 4))
  try garage.record(.tombstone(Tombstone()), at: date(2026, 1, 5), supersedes: typo.id)
  return garage
}

@Suite struct Ledger {
  @Test func rebuildEqualsIncrementalInAnyOrder() throws {
    let garage = try busyGarage()
    #expect(try VehicleState(vehicleID: garage.vehicleID, events: garage.events) == garage.state)
    #expect(try VehicleState(vehicleID: garage.vehicleID, events: garage.events.reversed()) == garage.state)
    #expect(try VehicleState(vehicleID: garage.vehicleID, events: garage.events.shuffled()) == garage.state)
  }

  @Test func cleanChainVerifies() throws {
    #expect(ChainProblem.verify(try busyGarage().events).isEmpty)
  }

  @Test func editingAnEventIsDetected() throws {
    var events = try busyGarage().events
    events[2].occurredAtMillis += 1
    #expect(ChainProblem.verify(events) == [.hashMismatch(events[2].id)])
  }

  @Test func rehashingAnEditedEventBreaksTheNextLink() throws {
    var events = try busyGarage().events
    events[2].payload = Data("{}".utf8)
    events[2].hash = events[2].computedHash()
    #expect(ChainProblem.verify(events) == [.brokenLink(events[3].id)])
  }

  @Test func removingAMiddleEventIsDetected() throws {
    var events = try busyGarage().events
    events.remove(at: 3)
    #expect(ChainProblem.verify(events).contains(.sequenceGap(events[3].id)))
  }

  @Test func truncatingTheTailIsNotDetected() throws {
    // Documented limit: nothing later refers to the newest event.
    var events = try busyGarage().events
    events.removeLast()
    #expect(ChainProblem.verify(events).isEmpty)
  }

  @Test func appendingTheSameDraftMatchesAndADifferentOneDoesNot() throws {
    let id = UUID()
    var draft = EventDraft(
      id: id, vehicleID: UUID(), payload: .odometer(OdometerEntry(reading: km(5))), occurredAt: date(2026, 1, 1),
      zoneID: zone)
    let event = try LedgerEvent.seal(draft, after: nil, deviceID: UUID(), recordedAt: date(2026, 1, 1))
    #expect(try event.matches(draft))
    draft.payload = .odometer(OdometerEntry(reading: km(6)))
    #expect(try !event.matches(draft))
  }

  @Test func tombstoneNeedsATarget() throws {
    let draft = EventDraft(vehicleID: UUID(), payload: .tombstone(Tombstone()), occurredAt: .now, zoneID: zone)
    #expect(throws: LedgerError.tombstoneWithoutTarget) {
      try LedgerEvent.seal(draft, after: nil, deviceID: UUID(), recordedAt: .now)
    }
  }

  @Test func unknownPayloadKindIsReportedNotGuessed() {
    #expect(throws: LedgerError.unsupportedPayload(kind: "future", version: 1)) {
      try EventPayload(kind: "future", version: 1, data: Data())
    }
  }

  @Test func snapshotHoldsTheThreeNewestServices() throws {
    var garage = try Garage()
    for month in 1...5 {
      try garage.record(
        .service(ServiceEntry(completedTaskIDs: [], odometer: km(month * 100), notes: "\(month)")),
        at: date(2026, month, 1))
    }
    let snapshot = try #require(garage.state.snapshot)
    #expect(snapshot.recentServices.map(\.notes) == ["5", "4", "3"])
    #expect(snapshot.latestReading?.value == km(500))
  }
}
