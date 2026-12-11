import GarageDesign
import GarageDomain
import SwiftUI

/// Loads a vehicle's full state for the history screens, and reloads it whenever the garage changes.
private enum HistoryLoad<Value> {
  case loading, loaded(Value), failed
}

/// CA06, every service a vehicle has had, newest first and grouped by year.
struct ServiceHistoryScreen: View {
  var model: GarageModel
  var vehicleID: UUID
  @State private var load = HistoryLoad<[ServiceRecord]>.loading
  @State private var addsService = false

  var body: some View {
    Group {
      switch load {
      case .loading:
        ProgressView().frame(maxWidth: .infinity, maxHeight: .infinity)
      case .failed:
        ContentUnavailableView(
          "History could not be read", systemImage: "exclamationmark.triangle",
          description: Text("Your records are safe. Close this screen and open it again."))
      case .loaded(let records) where records.isEmpty:
        ContentUnavailableView {
          Label("No services yet", systemImage: "book.closed")
        } description: {
          Text("Every service you save is kept here with its date, reading and cost.")
        } actions: {
          Button("Add service") { addsService = true }
            .buttonStyle(.borderedProminent)
            .tint(.ink)
        }
      case .loaded(let records):
        list(records)
      }
    }
    .background(.garageBackground)
    .navigationTitle("Service history")
    .toolbar {
      ToolbarItem(placement: .primaryAction) {
        Button("Add service", systemImage: "plus") { addsService = true }
          .tint(.ink)
          .accessibilityIdentifier("history.addService")
      }
    }
    .sheet(isPresented: $addsService) { ServiceSheet(model: model, vehicleID: vehicleID, preselected: nil) }
    .task(id: model.snapshots) { await reload() }
  }

  private func list(_ records: [ServiceRecord]) -> some View {
    let years = Dictionary(grouping: records, by: \.day.year)
    return List {
      Section {
        summary(records)
      }
      ForEach(years.keys.sorted(by: >), id: \.self) { year in
        Section {
          ForEach(years[year] ?? []) { record in
            NavigationLink {
              ServiceDetailScreen(model: model, vehicleID: vehicleID, record: record)
            } label: {
              RecordRow(record: record)
            }
          }
        } header: {
          Text(verbatim: String(year))
        }
      }
    }
    .scrollContentBackground(.hidden)
  }

  private func summary(_ records: [ServiceRecord]) -> some View {
    let totals = Money.totalsByCurrency(records.compactMap(\.cost))
    return VStack(alignment: .leading, spacing: Spacing.xxs) {
      Text("^[\(records.count) service](inflect: true)")
        .font(.title2.weight(.bold))
        .foregroundStyle(.ink)
      if totals.isEmpty {
        Text("No costs recorded").font(.subheadline).foregroundStyle(.inkSecondary)
      } else {
        // Totals are shown per currency, never combined.
        ForEach(totals.keys.sorted(), id: \.self) { currency in
          Text("\(Format.money(Money(totals[currency] ?? 0, currency))) spent")
            .font(.subheadline.monospacedDigit())
            .foregroundStyle(.inkSecondary)
        }
      }
    }
    .accessibilityElement(children: .combine)
  }

  private func reload() async {
    do {
      load = .loaded(try await model.state(for: vehicleID).serviceRecords)
    } catch {
      if !Task.isCancelled { load = .failed }
    }
  }
}

/// CA07, one saved service. Deleting it adds a removal record; the original stays in the ledger.
struct ServiceDetailScreen: View {
  var model: GarageModel
  var vehicleID: UUID
  var record: ServiceRecord
  @State private var confirmsDelete = false
  @State private var isDeleting = false
  @State private var failed = false
  @Environment(\.dismiss) private var dismiss

  var body: some View {
    ScrollView {
      VStack(alignment: .leading, spacing: Spacing.l) {
        StampMark(day: record.day, odometer: record.odometer, large: true)
          .frame(maxWidth: .infinity)
          .padding(.vertical, Spacing.l)
        Text(record.title)
          .font(.largeTitle.weight(.bold))
          .foregroundStyle(.ink)
        Card {
          VStack(alignment: .leading, spacing: Spacing.s) {
            row("Date", Format.day(record.day))
            if let odometer = record.odometer {
              Divider()
              row("Odometer", Format.distance(odometer))
            }
            if let cost = record.cost {
              Divider()
              row("Cost", Format.money(cost))
            }
            Divider()
            row(
              "Tasks done",
              record.taskNames.isEmpty
                ? String(localized: "None linked") : record.taskNames.formatted(.list(type: .and)))
          }
        }
        if !record.notes.isEmpty {
          VStack(alignment: .leading, spacing: Spacing.xs) {
            Text("Notes").eyebrowStyle()
            Text(record.notes).font(.body).foregroundStyle(.ink)
          }
        }
        if failed {
          Label("The record could not be deleted. Nothing was changed.", systemImage: "exclamationmark.triangle.fill")
            .foregroundStyle(.statusCritical)
        }
        Button(role: .destructive) {
          confirmsDelete = true
        } label: {
          Text("Delete record").frame(maxWidth: .infinity, minHeight: Touch.minimum)
        }
        .buttonStyle(.bordered)
        .disabled(isDeleting)
        .accessibilityIdentifier("service.delete")
        .confirmationDialog(
          "Delete this service?", isPresented: $confirmsDelete, titleVisibility: .visible
        ) {
          Button("Delete record", role: .destructive) { Task { await delete() } }
          Button("Keep it", role: .cancel) {}
        } message: {
          Text("Tasks it completed go back to their earlier state. The deletion is kept in the history log.")
        }
      }
      .padding(Spacing.inset)
    }
    .background(.garageBackground)
    .navigationTitle("Service")
    .toolbarTitleDisplayMode(.inline)
  }

  private func row(_ label: LocalizedStringKey, _ value: String) -> some View {
    LabeledContent(label) {
      Text(value).font(.body.monospacedDigit()).foregroundStyle(.ink).multilineTextAlignment(.trailing)
    }
  }

  private func delete() async {
    isDeleting = true
    defer { isDeleting = false }
    do {
      try await model.remove(record.id, for: vehicleID)
      dismiss()
    } catch {
      failed = true
    }
  }
}

/// CA08, every odometer reading, newest first, with the average distance per day.
struct OdometerHistoryScreen: View {
  var model: GarageModel
  var vehicleID: UUID
  @State private var load = HistoryLoad<Loaded>.loading
  @State private var updates = false

  struct Loaded {
    var readings: [OdometerReading]
    var serviceIDs: Set<UUID>
    var unit: DistanceUnit
  }

  var body: some View {
    Group {
      switch load {
      case .loading:
        ProgressView().frame(maxWidth: .infinity, maxHeight: .infinity)
      case .failed:
        ContentUnavailableView(
          "Readings could not be read", systemImage: "exclamationmark.triangle",
          description: Text("Your records are safe. Close this screen and open it again."))
      case .loaded(let loaded) where loaded.readings.isEmpty:
        ContentUnavailableView {
          Label("No readings yet", systemImage: "gauge.with.needle")
        } description: {
          Text("Add what the odometer shows now. Readings saved with a service appear here too.")
        } actions: {
          Button("Update odometer") { updates = true }
            .buttonStyle(.borderedProminent)
            .tint(.ink)
        }
      case .loaded(let loaded):
        list(loaded)
      }
    }
    .background(.garageBackground)
    .navigationTitle("Odometer history")
    .toolbar {
      ToolbarItem(placement: .primaryAction) {
        Button("Update odometer", systemImage: "plus") { updates = true }
          .tint(.ink)
          .accessibilityIdentifier("history.updateOdometer")
      }
    }
    .sheet(isPresented: $updates) { OdometerSheet(model: model, vehicleID: vehicleID) }
    .task(id: model.snapshots) { await reload() }
  }

  private func list(_ loaded: Loaded) -> some View {
    List {
      if let average = averagePerDay(loaded.readings) {
        Section {
          VStack(alignment: .leading, spacing: Spacing.xxs) {
            Text("Average").eyebrowStyle()
            Text("\(Format.distance(meters: average, in: loaded.unit)) a day")
              .font(.title2.weight(.bold).monospacedDigit())
              .foregroundStyle(.ink)
            Text("Worked out from your readings, so it changes as you add more.")
              .font(.footnote)
              .foregroundStyle(.inkSecondary)
          }
          .accessibilityElement(children: .combine)
        }
      }
      Section {
        ForEach(Array(loaded.readings.enumerated().reversed()), id: \.element.eventID) { index, reading in
          let startsSegment = index > 0 && loaded.readings[index - 1].segment != reading.segment
          HStack(alignment: .firstTextBaseline) {
            VStack(alignment: .leading, spacing: 2) {
              Text(Format.distance(reading.value))
                .font(.body.weight(.semibold).monospacedDigit())
                .foregroundStyle(.ink)
              Text(reading.takenAt.formatted(date: .abbreviated, time: .omitted))
                .font(.footnote)
                .foregroundStyle(.inkSecondary)
            }
            Spacer()
            if startsSegment {
              Text("New odometer").font(.caption.weight(.semibold)).foregroundStyle(.statusWarning)
            } else if loaded.serviceIDs.contains(reading.eventID) {
              Text("From a service").font(.caption).foregroundStyle(.inkSecondary)
            }
          }
          .accessibilityElement(children: .combine)
          .accessibilityIdentifier("odometer.row")
        }
      } header: {
        Text("Readings")
      }
    }
    .scrollContentBackground(.hidden)
  }

  /// Nil until the readings span at least a week, so one early pair cannot give a wild figure.
  private func averagePerDay(_ readings: [OdometerReading]) -> Int? {
    guard let first = readings.first, let last = readings.last else { return nil }
    let days = last.takenAt.timeIntervalSince(first.takenAt) / 86_400
    guard days >= 7 else { return nil }
    let meters = last.continuousMeters - first.continuousMeters
    guard meters >= 0 else { return nil }
    return Int((Double(meters) / days).rounded())
  }

  private func reload() async {
    do {
      let state = try await model.state(for: vehicleID)
      let unit = model.snapshots.first { $0.vehicleID == vehicleID }?.info.distanceUnit ?? .kilometers
      load = .loaded(
        Loaded(readings: state.readings, serviceIDs: Set(state.services.map(\.stamp.eventID)), unit: unit))
    } catch {
      if !Task.isCancelled { load = .failed }
    }
  }
}
