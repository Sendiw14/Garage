import Foundation
import GarageDomain
import SwiftData

/// Points around the single save, so tests can fail or kill a write.
public struct StoreHooks: Sendable {
  public var beforeSave: @Sendable () throws -> Void
  public var afterSave: @Sendable () -> Void

  public init(
    beforeSave: @escaping @Sendable () throws -> Void = {}, afterSave: @escaping @Sendable () -> Void = {}
  ) {
    self.beforeSave = beforeSave
    self.afterSave = afterSave
  }
}

public actor SwiftDataLedgerStore: LedgerStore, ModelActor {
  public nonisolated let modelContainer: ModelContainer
  public nonisolated let modelExecutor: any ModelExecutor
  private let deviceID: UUID
  private let now: @Sendable () -> Date
  private let hooks: StoreHooks
  private var states: [UUID: VehicleState] = [:]

  init(
    container: ModelContainer, deviceID: UUID, now: @escaping @Sendable () -> Date, hooks: StoreHooks
  ) {
    let context = ModelContext(container)
    context.autosaveEnabled = false
    modelContainer = container
    modelExecutor = DefaultSerialModelExecutor(modelContext: context)
    self.deviceID = deviceID
    self.now = now
    self.hooks = hooks
  }

  /// Opens off the main thread: SwiftData runs an actor's work where its context was created.
  @concurrent
  public static func open(
    _ location: GarageStoreLocation, deviceID: UUID,
    now: @escaping @Sendable () -> Date = { Date() }, hooks: StoreHooks = StoreHooks()
  ) async throws -> SwiftDataLedgerStore {
    SwiftDataLedgerStore(container: try location.makeContainer(), deviceID: deviceID, now: now, hooks: hooks)
  }

  @discardableResult
  public func append(_ draft: EventDraft) throws -> LedgerEvent {
    if let existing = try storedEvent(draft.id)?.event {
      guard try existing.matches(draft) else { throw LedgerError.identifierConflict(draft.id) }
      return existing
    }
    var state = try state(for: draft.vehicleID)
    if let target = draft.supersedes {
      guard try storedEvent(target)?.vehicleID == draft.vehicleID else {
        throw LedgerError.unknownSupersededEvent(target)
      }
      guard !state.supersededIDs.contains(target) else { throw LedgerError.alreadySuperseded(target) }
    }
    let event = try LedgerEvent.seal(
      draft, after: try chainTail(of: draft.vehicleID), deviceID: deviceID, recordedAt: now())
    try state.apply(event)

    do {
      modelContext.insert(StoredEvent(event))
      try write(state)
      try hooks.beforeSave()
      try modelContext.save()
    } catch {
      modelContext.rollback()
      throw error
    }
    hooks.afterSave()
    states[draft.vehicleID] = state
    return event
  }

  public func state(for vehicleID: UUID) throws -> VehicleState {
    if let cached = states[vehicleID] { return cached }
    let state = try VehicleState(vehicleID: vehicleID, events: events(for: vehicleID))
    states[vehicleID] = state
    return state
  }

  public func events(for vehicleID: UUID) throws -> [LedgerEvent] {
    let descriptor = FetchDescriptor<StoredEvent>(
      predicate: #Predicate { $0.vehicleID == vehicleID }, sortBy: [SortDescriptor(\.sequence)])
    return try modelContext.fetch(descriptor).map(\.event)
  }

  public func snapshots() throws -> [GarageSnapshot] {
    let descriptor = FetchDescriptor<StoredSnapshot>(sortBy: [SortDescriptor(\.addedAtMillis)])
    let decoder = JSONDecoder()
    return try modelContext.fetch(descriptor).compactMap { stored in
      // An unreadable snapshot is only a stale cache: derive it again from the events.
      if let snapshot = try? decoder.decode(GarageSnapshot.self, from: stored.data) { return snapshot }
      return try state(for: stored.vehicleID).snapshot
    }
  }

  public func rebuild(_ vehicleID: UUID) throws {
    states[vehicleID] = nil
    let state = try state(for: vehicleID)
    do {
      try write(state)
      try modelContext.save()
    } catch {
      modelContext.rollback()
      throw error
    }
  }

  private func write(_ state: VehicleState) throws {
    guard let snapshot = state.snapshot else { return }
    let data = try JSONEncoder().encode(snapshot)
    let id = state.vehicleID
    var descriptor = FetchDescriptor<StoredSnapshot>(predicate: #Predicate { $0.vehicleID == id })
    descriptor.fetchLimit = 1
    if let stored = try modelContext.fetch(descriptor).first {
      stored.data = data
      stored.addedAtMillis = snapshot.addedAtMillis
    } else {
      modelContext.insert(StoredSnapshot(vehicleID: id, addedAtMillis: snapshot.addedAtMillis, data: data))
    }
  }

  private func storedEvent(_ id: UUID) throws -> StoredEvent? {
    var descriptor = FetchDescriptor<StoredEvent>(predicate: #Predicate { $0.id == id })
    descriptor.fetchLimit = 1
    return try modelContext.fetch(descriptor).first
  }

  private func chainTail(of vehicleID: UUID) throws -> LedgerEvent? {
    let device = deviceID
    var descriptor = FetchDescriptor<StoredEvent>(
      predicate: #Predicate { $0.vehicleID == vehicleID && $0.deviceID == device },
      sortBy: [SortDescriptor(\.sequence, order: .reverse)])
    descriptor.fetchLimit = 1
    return try modelContext.fetch(descriptor).first?.event
  }
}
