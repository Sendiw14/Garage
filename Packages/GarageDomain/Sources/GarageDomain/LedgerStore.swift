import Foundation

/// Storage for the append-only ledger. Implementations write an event and the derived snapshot
/// in one transaction: both are saved or neither is.
public protocol LedgerStore: Sendable {
  /// Appending an identical draft again returns the stored event without writing.
  @discardableResult
  func append(_ draft: EventDraft) async throws -> LedgerEvent
  func state(for vehicleID: UUID) async throws -> VehicleState
  /// Oldest added first.
  func snapshots() async throws -> [GarageSnapshot]
  func events(for vehicleID: UUID) async throws -> [LedgerEvent]
  /// Recomputes derived data from the ledger (recovery path).
  func rebuild(_ vehicleID: UUID) async throws
}
