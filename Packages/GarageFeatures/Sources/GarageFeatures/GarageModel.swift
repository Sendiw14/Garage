import Foundation
import GarageDomain
import Observation

/// State of the garage: the derived snapshots, the active vehicle and the one write path.
@Observable
public final class GarageModel {
  public enum Phase: Equatable, Sendable {
    case loading, ready, failed
  }

  public private(set) var phase = Phase.loading
  public private(set) var snapshots: [GarageSnapshot] = []
  public private(set) var selectedID: UUID?

  @ObservationIgnored private var store: (any LedgerStore)?
  @ObservationIgnored private let openStore: @Sendable () async throws -> any LedgerStore
  @ObservationIgnored private let defaults: UserDefaults
  @ObservationIgnored public let now: () -> Date
  /// The owner's cut-out photos, kept on the device beside the ledger.
  @ObservationIgnored public let photos: VehiclePhotos

  private static let selectionKey = "garage.selectedVehicle"

  public init(
    openStore: @escaping @Sendable () async throws -> any LedgerStore,
    now: @escaping () -> Date = { Date() }, defaults: UserDefaults = .standard,
    photos: VehiclePhotos = VehiclePhotos()
  ) {
    self.openStore = openStore
    self.photos = photos
    self.now = now
    self.defaults = defaults
  }

  public var selected: GarageSnapshot? {
    snapshots.first { $0.vehicleID == selectedID } ?? snapshots.first
  }

  public var selectedIndex: Int {
    snapshots.firstIndex { $0.vehicleID == selected?.vehicleID } ?? 0
  }

  public func load() async {
    do {
      let store = try await currentStore()
      snapshots = try await store.snapshots()
      if selectedID == nil {
        selectedID = defaults.string(forKey: Self.selectionKey).flatMap(UUID.init(uuidString:))
      }
      phase = .ready
    } catch {
      // A cancelled load is not a store that cannot open.
      if !Task.isCancelled { phase = .failed }
    }
  }

  public func select(_ vehicleID: UUID) {
    selectedID = vehicleID
    defaults.set(vehicleID.uuidString, forKey: Self.selectionKey)
  }

  /// Moves to a neighbouring vehicle. Returns false at either end.
  @discardableResult
  public func selectNeighbour(_ step: Int) -> Bool {
    let index = selectedIndex + step
    guard snapshots.indices.contains(index) else { return false }
    select(snapshots[index].vehicleID)
    return true
  }

  public func state(for vehicleID: UUID) async throws -> VehicleState {
    try await currentStore().state(for: vehicleID)
  }

  /// Returns only after the record is durably stored; the screens then refresh from the store.
  @discardableResult
  public func save(_ draft: EventDraft) async throws -> LedgerEvent {
    let store = try await currentStore()
    let event = try await store.append(draft)
    snapshots = try await store.snapshots()
    return event
  }

  /// Saves several records in order, such as a new vehicle with its first reading and tasks.
  /// Each draft has a fixed identifier, so running this again after a failure skips what was already stored.
  public func saveAll(_ drafts: [EventDraft]) async throws {
    for draft in drafts { try await save(draft) }
  }

  /// Pauses, stops or resumes tracking a task. History stays as it is.
  public func change(_ taskID: UUID, to change: TaskStatusChange.Change, for vehicleID: UUID) async throws {
    try await save(draft(vehicleID, .taskStatus(TaskStatusChange(taskID: taskID, change: change))))
  }

  /// Removes a record from every view by appending a tombstone that supersedes it. The record itself
  /// stays in the ledger, so the hash chain is unbroken.
  public func remove(_ eventID: UUID, for vehicleID: UUID, reason: String = "") async throws {
    var tombstone = draft(vehicleID, .tombstone(Tombstone(reason: reason)))
    tombstone.supersedes = eventID
    try await save(tombstone)
  }

  private func draft(_ vehicleID: UUID, _ payload: EventPayload) -> EventDraft {
    let zone = snapshots.first { $0.vehicleID == vehicleID }?.info.homeZoneID ?? TimeZone.current.identifier
    return EventDraft(vehicleID: vehicleID, payload: payload, occurredAt: now(), zoneID: zone)
  }

  private func currentStore() async throws -> any LedgerStore {
    if let store { return store }
    let opened = try await openStore()
    store = opened
    return opened
  }
}
