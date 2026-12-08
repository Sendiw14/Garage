import Foundation

public struct ServiceRecord: Codable, Hashable, Sendable, Identifiable {
  public var id: UUID
  public var day: CalendarDay
  public var occurredAtMillis: Int64
  /// Names of the completed tasks, in the order they were chosen.
  public var taskNames: [String]
  public var odometer: DistanceValue?
  public var cost: Money?
  public var notes: String
}

/// The small derived view the garage screen (and later widgets) reads. Task statuses and the hero
/// numeral are computed from it and today's date, so they never go stale in storage.
public struct GarageSnapshot: Codable, Hashable, Sendable, Identifiable {
  public var vehicleID: UUID
  public var info: VehicleInfo
  public var addedAtMillis: Int64
  public var latestReading: OdometerReading?
  public var tasks: [TaskSnapshot]
  public var recentServices: [ServiceRecord]

  public var id: UUID { vehicleID }

  public func evaluations(today: CalendarDay) -> [TaskEvaluation] {
    MaintenanceEngine.ranked(
      tasks.map {
        MaintenanceEngine.evaluate($0, currentContinuousMeters: latestReading?.continuousMeters, today: today)
      })
  }

  public func today(at date: Date) -> CalendarDay {
    CalendarDay(date, in: TimeZone(identifier: info.homeZoneID) ?? .gmt)
  }
}

extension VehicleState {
  public static let recentServiceCount = 3

  public var taskSnapshots: [TaskSnapshot] {
    taskSnapshots(readings: readings, services: services)
  }

  private func taskSnapshots(readings: [OdometerReading], services: [Stamped<ServiceEntry>]) -> [TaskSnapshot] {
    tasks.map { definition in
      let id = definition.taskID
      let completion = services.first { $0.value.completedTaskIDs.contains(id) }
      var snapshot = TaskSnapshot(definition: definition)
      if let completion {
        snapshot.baselineDay = completion.stamp.day
        snapshot.baselineContinuousMeters =
          readings.first { $0.eventID == completion.stamp.eventID }?.continuousMeters
      } else if let baseline = definition.baseline {
        snapshot.baselineDay = baseline.day
        // shortcut: a stated starting odometer is read against the first segment; revisit when
        // CA05 lets owners set a baseline after replacing an odometer (M04).
        snapshot.baselineContinuousMeters = baseline.odometer?.meters
      }
      if let change = statusChange(for: id) {
        let completedSince = completion.map { $0.stamp.recordedAfter(change.stamp) } ?? false
        switch change.value.change {
        case .notApplicable: snapshot.isNotApplicable = true
        case .deferred(let day, let odometer) where !completedSince:
          snapshot.deferral = DeferralLimit(day: day, odometer: odometer)
        case .deferred, .active: break
        }
      }
      return snapshot
    }
  }

  public var serviceRecords: [ServiceRecord] { records(services) }

  private func records(_ services: [Stamped<ServiceEntry>]) -> [ServiceRecord] {
    let names = Dictionary(tasks.map { ($0.taskID, $0.name) }, uniquingKeysWith: { first, _ in first })
    return services.map { entry in
      ServiceRecord(
        id: entry.stamp.eventID, day: entry.stamp.day, occurredAtMillis: entry.stamp.occurredAtMillis,
        taskNames: entry.value.completedTaskIDs.compactMap { names[$0] }, odometer: entry.value.odometer,
        cost: entry.value.cost, notes: entry.value.notes)
    }
  }

  /// Nil until the vehicle has been added.
  public var snapshot: GarageSnapshot? {
    guard let info, let added = vehicles.values.map(\.stamp.occurredAtMillis).min() else { return nil }
    // Sorting years of history is the expensive part, so do it once.
    let readings = readings
    let services = services
    return GarageSnapshot(
      vehicleID: vehicleID, info: info, addedAtMillis: added, latestReading: readings.last,
      tasks: taskSnapshots(readings: readings, services: services),
      recentServices: records(Array(services.prefix(Self.recentServiceCount))))
  }
}
