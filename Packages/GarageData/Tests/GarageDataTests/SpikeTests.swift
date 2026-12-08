import Foundation
import GarageDomain
import SwiftData
import Testing

@testable import GarageData

/// M00 persistence spike (plan 17.2, 11.4). Timings are printed for docs/SPIKES_M00.md.
@Suite(.serialized) struct PersistenceSpike {
  private static let vehicles = 5
  private static let eventsPerVehicle = 10_000

  private static func seed(_ container: ModelContainer, device: UUID) throws -> [UUID] {
    let context = ModelContext(container)
    context.autosaveEnabled = false
    let start = Date(timeIntervalSince1970: 1_500_000_000)
    return try (0..<vehicles).map { index in
      let car = UUID()
      var previous: LedgerEvent?
      var tasks: [UUID] = []
      for n in 0..<eventsPerVehicle {
        let at = start + Double(n) * 3600
        let payload: EventPayload
        if n == 0 {
          payload = .vehicleAdded(
            VehicleInfo(name: "Car \(index)", bodyType: .sedan, distanceUnit: .kilometers, homeZoneID: "UTC"))
        } else if n <= 10 {
          let task = TaskDefinition(
            name: "Task \(n)", distanceInterval: DistanceValue(10_000, .kilometers), monthInterval: 12)
          tasks.append(task.taskID)
          payload = .taskDefined(task)
        } else if n % 20 == 0 {
          payload = .service(
            ServiceEntry(completedTaskIDs: [tasks[n % 10]], odometer: DistanceValue(Decimal(n), .kilometers)))
        } else {
          payload = .odometer(OdometerEntry(reading: DistanceValue(Decimal(n), .kilometers)))
        }
        let draft = EventDraft(vehicleID: car, payload: payload, occurredAt: at, zoneID: "UTC")
        let event = try LedgerEvent.seal(draft, after: previous, deviceID: device, recordedAt: at)
        context.insert(StoredEvent(event))
        previous = event
        if n % 2000 == 1999 { try context.save() }
      }
      try context.save()
      return car
    }
  }

  private func milliseconds(_ body: () async throws -> Void) async rethrows -> Double {
    let start = ContinuousClock.now
    try await body()
    return (ContinuousClock.now - start) / .milliseconds(1)
  }

  @Test func fiftyThousandEvents() async throws {
    let directory = URL.temporaryDirectory.appending(path: "garage-spike-\(UUID().uuidString)")
    defer { try? FileManager.default.removeItem(at: directory) }
    let location = GarageStoreLocation.file(directory.appending(path: "ledger.store"))
    let device = UUID()
    let cars = try Self.seed(try location.makeContainer(), device: device)

    let store = try await SwiftDataLedgerStore.open(location, deviceID: device)
    var rebuilds: [Double] = []
    for car in cars { rebuilds.append(try await milliseconds { try await store.rebuild(car) }) }

    var reads: [Double] = []
    for _ in 0..<100 {
      reads.append(
        try await milliseconds {
          let snapshots = try await store.snapshots()
          for snapshot in snapshots { _ = snapshot.evaluations(today: snapshot.today(at: .now)) }
        })
    }
    reads.sort()

    var appends: [Double] = []
    for n in 0..<20 {
      let draft = EventDraft(
        vehicleID: cars[0], payload: .odometer(OdometerEntry(reading: DistanceValue(Decimal(20_000 + n), .kilometers))),
        occurredAt: Date(timeIntervalSince1970: 1_600_000_000 + Double(n)), zoneID: "UTC")
      appends.append(try await milliseconds { try await store.append(draft) })
    }
    appends.sort()

    var events: [LedgerEvent] = []
    let verify = try await milliseconds {
      events = try await store.events(for: cars[0])
      #expect(ChainProblem.verify(events).isEmpty)
    }

    print(
      "SPIKE events=\(Self.vehicles * Self.eventsPerVehicle) rebuildMaxMs=\(Int(rebuilds.max()!)) "
        + "derivedReadP95Ms=\(reads[94]) appendMedianMs=\(Int(appends[10])) appendMaxMs=\(Int(appends[19])) "
        + "verifyOneVehicleMs=\(Int(verify))")
    #expect(reads[94] < 50, "plan 15.3: derived read p95 under 50 ms")
    #expect(rebuilds.max()! < 5000, "plan 15.3: one-vehicle rebuild under 5 s")
  }

  @Test func schemaMigrationKeepsTheChainVerifiable() async throws {
    let directory = URL.temporaryDirectory.appending(path: "garage-migrate-\(UUID().uuidString)")
    defer { try? FileManager.default.removeItem(at: directory) }
    let url = directory.appending(path: "ledger.store")
    let car = UUID()
    do {
      let store = try await SwiftDataLedgerStore.open(.file(url), deviceID: UUID())
      try await store.append(
        EventDraft(
          vehicleID: car,
          payload: .vehicleAdded(VehicleInfo(name: "Old", bodyType: .sedan, distanceUnit: .miles, homeZoneID: "UTC")),
          occurredAt: .now, zoneID: "UTC"))
    }
    let schema = Schema(versionedSchema: SchemaV2.self)
    let container = try ModelContainer(
      for: schema, migrationPlan: PlanV1toV2.self,
      configurations: [ModelConfiguration(schema: schema, url: url, cloudKitDatabase: .none)])
    let rows = try ModelContext(container).fetch(FetchDescriptor<SchemaV2.StoredEvent>())
    #expect(rows.count == 1)
    #expect(rows.first?.importBatch == nil)
    let events = rows.map {
      LedgerEvent(
        id: $0.id, vehicleID: $0.vehicleID, kind: $0.kind, version: $0.version, payload: $0.payload,
        occurredAtMillis: $0.occurredAtMillis, zoneID: $0.zoneID, recordedAtMillis: $0.recordedAtMillis,
        deviceID: $0.deviceID, supersedes: $0.supersedes, sequence: $0.sequence, previousHash: $0.previousHash,
        hash: $0.digest)
    }
    #expect(ChainProblem.verify(events).isEmpty)
  }

  /// Extensions read snapshots through a second, read-only container. A real extension is a
  /// separate process in an App Group, so this is only partial evidence.
  @Test func aReadOnlyContainerSeesCommittedSnapshots() async throws {
    let directory = URL.temporaryDirectory.appending(path: "garage-readonly-\(UUID().uuidString)")
    defer { try? FileManager.default.removeItem(at: directory) }
    let location = GarageStoreLocation.file(directory.appending(path: "ledger.store"))
    let store = try await SwiftDataLedgerStore.open(location, deviceID: UUID())
    let car = UUID()
    try await store.append(
      EventDraft(
        vehicleID: car,
        payload: .vehicleAdded(VehicleInfo(name: "Shared", bodyType: .sedan, distanceUnit: .miles, homeZoneID: "UTC")),
        occurredAt: .now, zoneID: "UTC"))
    let reader = ModelContext(try location.makeContainer(readOnly: true))
    #expect(try reader.fetchCount(FetchDescriptor<StoredSnapshot>()) == 1)
    reader.insert(StoredSnapshot(vehicleID: UUID(), addedAtMillis: 0, data: Data()))
    #expect(throws: (any Error).self) { try reader.save() }
  }
}

/// A made-up next schema: one new optional column.
private enum SchemaV2: VersionedSchema {
  static var versionIdentifier: Schema.Version { Schema.Version(2, 0, 0) }
  static var models: [any PersistentModel.Type] { [StoredEvent.self, GarageSchemaV1.StoredSnapshot.self] }

  @Model final class StoredEvent {
    var id: UUID
    var vehicleID: UUID
    var kind: String
    var version: Int
    var payload: Data
    var occurredAtMillis: Int64
    var zoneID: String
    var recordedAtMillis: Int64
    var deviceID: UUID
    var supersedes: UUID?
    var sequence: Int
    var previousHash: Data
    var digest: Data
    var importBatch: UUID?

    init() { fatalError("migration target only") }
  }
}

private enum PlanV1toV2: SchemaMigrationPlan {
  static var schemas: [any VersionedSchema.Type] { [GarageSchemaV1.self, SchemaV2.self] }
  static var stages: [MigrationStage] { [.lightweight(fromVersion: GarageSchemaV1.self, toVersion: SchemaV2.self)] }
}
