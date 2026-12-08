import CryptoKit
import Foundation

public enum LedgerError: Error, Equatable {
  /// The identifier already exists with different content.
  case identifierConflict(UUID)
  case unknownSupersededEvent(UUID)
  case alreadySuperseded(UUID)
  case tombstoneWithoutTarget
  case unsupportedPayload(kind: String, version: Int)
}

/// What a caller wants recorded. The ledger adds the device, sequence and hashes.
public struct EventDraft: Hashable, Sendable {
  /// Chosen by the caller so a repeated save produces one record.
  public var id: UUID
  public var vehicleID: UUID
  public var payload: EventPayload
  public var occurredAt: Date
  public var zoneID: String
  public var supersedes: UUID?

  public init(
    id: UUID = UUID(), vehicleID: UUID, payload: EventPayload,
    occurredAt: Date, zoneID: String, supersedes: UUID? = nil
  ) {
    self.id = id
    self.vehicleID = vehicleID
    self.payload = payload
    self.occurredAt = occurredAt
    self.zoneID = zoneID
    self.supersedes = supersedes
  }
}

/// An immutable record. Each device keeps its own hash chain per vehicle.
public struct LedgerEvent: Codable, Hashable, Sendable, Identifiable {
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
  /// Empty for the first event of a chain.
  public var previousHash: Data
  public var hash: Data

  public init(
    id: UUID, vehicleID: UUID, kind: String, version: Int, payload: Data,
    occurredAtMillis: Int64, zoneID: String, recordedAtMillis: Int64, deviceID: UUID,
    supersedes: UUID?, sequence: Int, previousHash: Data, hash: Data = Data()
  ) {
    self.id = id
    self.vehicleID = vehicleID
    self.kind = kind
    self.version = version
    self.payload = payload
    self.occurredAtMillis = occurredAtMillis
    self.zoneID = zoneID
    self.recordedAtMillis = recordedAtMillis
    self.deviceID = deviceID
    self.supersedes = supersedes
    self.sequence = sequence
    self.previousHash = previousHash
    self.hash = hash
  }

  /// Seals `draft` as the next link after `previous`, which must belong to the same device and vehicle.
  public static func seal(
    _ draft: EventDraft, after previous: LedgerEvent?, deviceID: UUID, recordedAt: Date
  ) throws -> LedgerEvent {
    if case .tombstone = draft.payload, draft.supersedes == nil { throw LedgerError.tombstoneWithoutTarget }
    var event = LedgerEvent(
      id: draft.id, vehicleID: draft.vehicleID, kind: draft.payload.kind, version: draft.payload.version,
      payload: try draft.payload.encoded(), occurredAtMillis: draft.occurredAt.millis, zoneID: draft.zoneID,
      recordedAtMillis: recordedAt.millis, deviceID: deviceID, supersedes: draft.supersedes,
      sequence: previous.map { $0.sequence + 1 } ?? 0, previousHash: previous?.hash ?? Data())
    event.hash = event.computedHash()
    return event
  }

  /// True when `draft` describes this same record, so appending it again is a no-op.
  public func matches(_ draft: EventDraft) throws -> Bool {
    try vehicleID == draft.vehicleID && kind == draft.payload.kind && payload == draft.payload.encoded()
      && occurredAtMillis == draft.occurredAt.millis && zoneID == draft.zoneID && supersedes == draft.supersedes
  }

  public func decodedPayload() throws -> EventPayload {
    try EventPayload(kind: kind, version: version, data: payload)
  }

  /// SHA-256 over the previous hash and every field, each length-prefixed so that moving bytes
  /// between neighbouring fields changes the result.
  public func computedHash() -> Data {
    var hasher = SHA256()
    func add(_ data: Data) {
      withUnsafeBytes(of: UInt64(data.count).bigEndian) { hasher.update(bufferPointer: $0) }
      hasher.update(data: data)
    }
    func add(_ string: String) { add(Data(string.utf8)) }
    add(previousHash)
    add(id.uuidString)
    add(vehicleID.uuidString)
    add(kind)
    add(String(version))
    add(payload)
    add(String(occurredAtMillis))
    add(zoneID)
    add(String(recordedAtMillis))
    add(deviceID.uuidString)
    add(supersedes?.uuidString ?? "")
    add(String(sequence))
    return Data(hasher.finalize())
  }
}

/// Verification finds edits, insertions and deletions inside a chain. Removing the newest
/// events cannot be detected, because nothing after them refers to them. The ledger is
/// tamper-evident, not tamper-proof.
public enum ChainProblem: Hashable, Sendable {
  case hashMismatch(UUID)
  case brokenLink(UUID)
  case sequenceGap(UUID)

  public static func verify(_ events: [LedgerEvent]) -> [ChainProblem] {
    var problems: [ChainProblem] = []
    let chains = Dictionary(grouping: events) { "\($0.deviceID)|\($0.vehicleID)" }
    for key in chains.keys.sorted() {
      var previous: LedgerEvent?
      for event in chains[key]!.sorted(by: { $0.sequence < $1.sequence }) {
        if event.hash != event.computedHash() { problems.append(.hashMismatch(event.id)) }
        if event.sequence != (previous.map { $0.sequence + 1 } ?? 0) { problems.append(.sequenceGap(event.id)) }
        if event.previousHash != (previous?.hash ?? Data()) { problems.append(.brokenLink(event.id)) }
        previous = event
      }
    }
    return problems
  }
}

extension Date {
  public var millis: Int64 { Int64((timeIntervalSince1970 * 1000).rounded()) }

  public init(millis: Int64) {
    self.init(timeIntervalSince1970: Double(millis) / 1000)
  }
}
