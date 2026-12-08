import Foundation
import GarageDomain
import SwiftData

public enum GarageSchemaV1: VersionedSchema {
  public static var versionIdentifier: Schema.Version { Schema.Version(1, 0, 0) }
  public static var models: [any PersistentModel.Type] { [StoredEvent.self, StoredSnapshot.self] }

  @Model public final class StoredEvent {
    #Index<StoredEvent>([\.id], [\.vehicleID], [\.vehicleID, \.deviceID, \.sequence])

    public var id: UUID
    public var vehicleID: UUID
    public var kind: String
    public var version: Int
    public var payload: Data
    public var occurredAtMillis: Int64
    public var zoneID: String
    public var recordedAtMillis: Int64
    public var deviceID: UUID
    public var supersedes: UUID?
    public var sequence: Int
    public var previousHash: Data
    public var digest: Data

    public init(_ event: LedgerEvent) {
      id = event.id
      vehicleID = event.vehicleID
      kind = event.kind
      version = event.version
      payload = event.payload
      occurredAtMillis = event.occurredAtMillis
      zoneID = event.zoneID
      recordedAtMillis = event.recordedAtMillis
      deviceID = event.deviceID
      supersedes = event.supersedes
      sequence = event.sequence
      previousHash = event.previousHash
      digest = event.hash
    }

    public var event: LedgerEvent {
      LedgerEvent(
        id: id, vehicleID: vehicleID, kind: kind, version: version, payload: payload,
        occurredAtMillis: occurredAtMillis, zoneID: zoneID, recordedAtMillis: recordedAtMillis,
        deviceID: deviceID, supersedes: supersedes, sequence: sequence, previousHash: previousHash, hash: digest)
    }
  }

  /// Derived data only: it can always be rebuilt from the events.
  @Model public final class StoredSnapshot {
    #Unique<StoredSnapshot>([\.vehicleID])

    public var vehicleID: UUID
    public var addedAtMillis: Int64
    public var data: Data

    public init(vehicleID: UUID, addedAtMillis: Int64, data: Data) {
      self.vehicleID = vehicleID
      self.addedAtMillis = addedAtMillis
      self.data = data
    }
  }
}

typealias StoredEvent = GarageSchemaV1.StoredEvent
typealias StoredSnapshot = GarageSchemaV1.StoredSnapshot

public enum GarageMigrationPlan: SchemaMigrationPlan {
  public static var schemas: [any VersionedSchema.Type] { [GarageSchemaV1.self] }
  public static var stages: [MigrationStage] { [] }
}

public enum GarageStoreLocation: Sendable {
  case file(URL)
  case memory

  public static var standard: GarageStoreLocation {
    .file(URL.applicationSupportDirectory.appending(path: "Garage/ledger.store"))
  }

  public func makeContainer(readOnly: Bool = false) throws -> ModelContainer {
    let schema = Schema(versionedSchema: GarageSchemaV1.self)
    let configuration: ModelConfiguration
    switch self {
    case .file(let url):
      try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
      configuration = ModelConfiguration(schema: schema, url: url, allowsSave: !readOnly, cloudKitDatabase: .none)
    case .memory:
      configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true, cloudKitDatabase: .none)
    }
    return try ModelContainer(for: schema, migrationPlan: GarageMigrationPlan.self, configurations: [configuration])
  }
}
