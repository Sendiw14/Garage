#if DEBUG
  import Foundation
  import GarageData
  import GarageDomain
  import Synchronization

  /// Launch arguments for tests and screenshots. None of this is compiled into release builds.
  nonisolated enum DebugLaunch {
    private final class Switch: Sendable {
      private let on = Mutex(false)
      var isOn: Bool { on.withLock { $0 } }
      func turnOn() { on.withLock { $0 = true } }
    }

    struct WriteFailure: Error {}

    static func openStore(deviceID: UUID) async throws -> any LedgerStore {
      let arguments = Set(ProcessInfo.processInfo.arguments)
      let location: GarageStoreLocation = arguments.contains("-GarageInMemory") ? .memory : .standard
      if arguments.contains("-GarageResetStore"), case .file(let url) = location {
        try? FileManager.default.removeItem(at: url.deletingLastPathComponent())
      }

      // Write faults stay off while the sample data is created.
      let armed = Switch()
      let hooks = StoreHooks(
        beforeSave: {
          guard armed.isOn else { return }
          if arguments.contains("-GarageFailWrites") { throw WriteFailure() }
          if arguments.contains("-GarageCrashBeforeSave") { exit(1) }
        },
        afterSave: {
          if armed.isOn, arguments.contains("-GarageCrashAfterSave") { exit(1) }
        })
      let store = try await SwiftDataLedgerStore.open(location, deviceID: deviceID, hooks: hooks)
      if !arguments.contains("-GarageNoSeed"), try await store.snapshots().isEmpty {
        try await SampleGarage.seed(store, now: .now)
      }
      armed.turnOn()
      return store
    }
  }

  /// Fixture vehicles, always labeled "Sample data" on screen.
  nonisolated enum SampleGarage {
    static func seed(_ store: any LedgerStore, now: Date) async throws {
      let zone = TimeZone.current
      func daysAgo(_ days: Int) -> Date { now.addingTimeInterval(-Double(days) * 86_400) }
      func day(_ days: Int) -> CalendarDay { CalendarDay(daysAgo(days), in: zone) }
      func add(_ vehicle: UUID, _ payload: EventPayload, _ daysBefore: Int) async throws {
        try await store.append(
          EventDraft(vehicleID: vehicle, payload: payload, occurredAt: daysAgo(daysBefore), zoneID: zone.identifier))
      }
      func km(_ value: Int) -> DistanceValue { DistanceValue(Decimal(value), .kilometers) }
      func mi(_ value: Decimal) -> DistanceValue { DistanceValue(value, .miles) }

      let daily = UUID()
      try await add(
        daily,
        .vehicleAdded(
          VehicleInfo(
            name: "Daily", bodyType: .hatchback, distanceUnit: .kilometers, homeZoneID: zone.identifier, isSample: true,
            paint: .signal)),
        400)
      let oil = TaskDefinition(name: "Oil change", area: .fluids, distanceInterval: km(10_000), monthInterval: 12)
      let tires = TaskDefinition(name: "Tire rotation", area: .tires, distanceInterval: km(10_000))
      let brakes = TaskDefinition(name: "Brake inspection", area: .brakes, distanceInterval: km(20_000), monthInterval: 24)
      let battery = TaskDefinition(name: "Battery check", area: .battery, monthInterval: 12)
      for task in [oil, tires, brakes, battery] { try await add(daily, .taskDefined(task), 399) }
      try await add(
        daily,
        .service(
          ServiceEntry(
            completedTaskIDs: [oil.taskID, battery.taskID], odometer: km(36_410), cost: Money(Decimal(8250) / 100, "USD"),
            notes: "Oil and filter")),
        200)
      try await add(
        daily, .service(ServiceEntry(completedTaskIDs: [tires.taskID], odometer: km(41_000), cost: Money(35, "USD"))), 90)
      try await add(daily, .service(ServiceEntry(completedTaskIDs: [brakes.taskID], odometer: km(43_100))), 45)
      try await add(daily, .odometer(OdometerEntry(reading: km(45_610))), 2)

      let weekend = UUID()
      try await add(
        weekend,
        .vehicleAdded(
          VehicleInfo(
            name: "Weekend", bodyType: .sedan, distanceUnit: .miles, homeZoneID: zone.identifier, isSample: true,
            paint: .cobalt)),
        398)
      let inspection = TaskDefinition(
        name: "Annual inspection", monthInterval: 12, baseline: TaskBaseline(day: day(380)))
      let weekendOil = TaskDefinition(name: "Oil change", area: .fluids, distanceInterval: mi(5000))
      let weekendBattery = TaskDefinition(name: "Battery check", area: .battery, monthInterval: 12)
      for task in [inspection, weekendOil, weekendBattery] { try await add(weekend, .taskDefined(task), 397) }
      try await add(
        weekend, .service(ServiceEntry(completedTaskIDs: [weekendOil.taskID], odometer: mi(12_000))), 120)
      try await add(weekend, .odometer(OdometerEntry(reading: mi(Decimal(134_506) / 10))), 5)
    }
  }
#endif
