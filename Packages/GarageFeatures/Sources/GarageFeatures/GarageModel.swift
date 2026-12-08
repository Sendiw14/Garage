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

  private static let selectionKey = "garage.selectedVehicle"

  public init(
    openStore: @escaping @Sendable () async throws -> any LedgerStore,
    now: @escaping () -> Date = { Date() }, defaults: UserDefaults = .standard
  ) {
    self.openStore = openStore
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

  private func currentStore() async throws -> any LedgerStore {
    if let store { return store }
    let opened = try await openStore()
    store = opened
    return opened
  }
}
