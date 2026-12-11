import GarageDesign
import GarageDomain
import GarageGraphics
import GarageMotion
import SwiftUI

/// CA08, add service. The stamp appears only after the record is durably stored (plan 5.7).
struct ServiceSheet: View {
  var model: GarageModel
  var vehicleID: UUID
  var preselected: UUID?

  @State private var form: ServiceForm?
  @State private var saved: Saved?
  @State private var failure: LocalizedStringKey?
  @State private var isSaving = false
  @State private var showsProblems = false
  @State private var confirmsDiscard = false
  @Environment(\.dismiss) private var dismiss

  struct Saved {
    var record: ServiceRecord
    var before: HeroReadout
    var after: HeroReadout
    var snapshot: GarageSnapshot
    var areas: Set<MaintenanceArea>
  }

  /// The optional values start the sheet in a given state, for snapshot tests (plan 16.6).
  init(
    model: GarageModel, vehicleID: UUID, preselected: UUID?, form: ServiceForm? = nil, saved: Saved? = nil,
    failure: LocalizedStringKey? = nil, showsProblems: Bool = false
  ) {
    self.model = model
    self.vehicleID = vehicleID
    self.preselected = preselected
    _form = State(initialValue: form)
    _saved = State(initialValue: saved)
    _failure = State(initialValue: failure)
    _showsProblems = State(initialValue: showsProblems)
  }

  var body: some View {
    NavigationStack {
      Group {
        if let saved {
          ServiceSaved(saved: saved, today: saved.snapshot.today(at: model.now()))
        } else if let form {
          fields(form)
        } else if let failure {
          Text(failure).padding(Spacing.inset)
        } else {
          Color.clear
        }
      }
      .frame(maxWidth: .infinity, maxHeight: .infinity)
      .background(.garageBackground)
      .navigationTitle(saved == nil ? "Add service" : "Service saved")
      .toolbarTitleDisplayMode(.inline)
      .toolbar {
        if saved == nil {
          ToolbarItem(placement: .cancellationAction) {
            Button("Cancel") {
              if form?.hasChanges == true { confirmsDiscard = true } else { dismiss() }
            }
            .tint(.ink)  // orange text on bar glass fails the contrast audit
            .confirmationDialog("Discard this service?", isPresented: $confirmsDiscard) {
              Button("Discard service", role: .destructive) { dismiss() }
              Button("Keep editing", role: .cancel) {}
            }
          }
          ToolbarItem(placement: .confirmationAction) {
            Button(failure == nil ? "Save" : "Retry") { Task { form == nil ? await load() : await save() } }
              .disabled(form == nil ? failure == nil : isSaving)
              .accessibilityIdentifier("service.save")
              .tint(.ink)
          }
        } else {
          ToolbarItem(placement: .confirmationAction) {
            Button("Done") { dismiss() }.accessibilityIdentifier("service.done").tint(.ink)
          }
        }
      }
    }
    .interactiveDismissDisabled(saved == nil && form?.hasChanges == true)
    .task { await load() }
  }

  private func load() async {
    guard form == nil, let vehicle = model.snapshots.first(where: { $0.vehicleID == vehicleID }) else { return }
    do {
      form = ServiceForm(
        vehicle: vehicle, state: try await model.state(for: vehicleID), now: model.now(), preselected: preselected,
        currency: Locale.current.currency?.identifier ?? "USD")
      failure = nil
    } catch {
      failure = "The service history could not be read. Nothing was changed."
    }
  }

  private func fields(_ form: ServiceForm) -> some View {
    Form {
      Group {
        problemSections(form)
        readingSection(form)
        if !form.tasks.isEmpty { taskSection(form) }
        costSection(form)
        notesSection(form)
      }
      .listRowBackground(Color.surface)
    }
    .scrollContentBackground(.hidden)
  }

  @ViewBuilder
  private func problemSections(_ form: ServiceForm) -> some View {
    if let failure {
      Section {
        Label(failure, systemImage: "exclamationmark.triangle.fill")
          .foregroundStyle(.statusCritical)
          .accessibilityIdentifier("service.failure")
      }
    }
    if showsProblems, !form.problems.isEmpty {
      Section {
        ForEach(form.problems, id: \.self) { problem in
          Label(message(problem), systemImage: "exclamationmark.triangle.fill").foregroundStyle(.statusCritical)
        }
      } header: {
        header("Fix before saving")
      }
    }
  }

  private func readingSection(_ form: ServiceForm) -> some View {
    @Bindable var form = form
    return Section {
      DatePicker("Date", selection: $form.date, in: ...form.openedAt, displayedComponents: .date)
      LabeledContent("Odometer (\(form.vehicle.info.distanceUnit.symbol))") {
        TextField("Not recorded", text: $form.odometerText)
          .keyboardType(.decimalPad)
          .multilineTextAlignment(.trailing)
          .accessibilityIdentifier("service.odometer")
      }
      if form.isLargeJump {
        Label(
          "That is more than 1,500 km a day since the last reading. Check it before saving.",
          systemImage: "exclamationmark.circle"
        )
        .foregroundStyle(.statusWarning)
      }
    }
  }

  private func taskSection(_ form: ServiceForm) -> some View {
    Section {
      ForEach(form.tasks, id: \.taskID) { task in
        Toggle(task.name, isOn: Binding(
          get: { form.selectedTasks.contains(task.taskID) },
          set: { on in
            if on { form.selectedTasks.insert(task.taskID) } else { form.selectedTasks.remove(task.taskID) }
          }))
          .tint(.statusSuccess)
      }
    } header: {
      header("Completed tasks")
    }
  }

  private func costSection(_ form: ServiceForm) -> some View {
    @Bindable var form = form
    return Section {
      TextField("Amount", text: $form.costText)
        .keyboardType(.decimalPad)
        .accessibilityLabel("Cost amount")
        .accessibilityIdentifier("service.cost")
      Picker("Currency", selection: $form.currency) {
        ForEach(Locale.commonISOCurrencyCodes, id: \.self) { Text($0).tag($0) }
      }
      .pickerStyle(.navigationLink)
    } header: {
      header("Cost")
    }
  }

  private func notesSection(_ form: ServiceForm) -> some View {
    @Bindable var form = form
    return Section {
      TextField("What was done", text: $form.notes, axis: .vertical)
        .lineLimit(3...8)
        .accessibilityIdentifier("service.notes")
    } header: {
      header("Notes")
    }
  }

  private func header(_ title: LocalizedStringKey) -> some View {
    Text(title).foregroundStyle(.ink)
  }

  private func message(_ problem: ServiceForm.Problem) -> LocalizedStringKey {
    switch problem {
    case .nothingRecorded: "Choose a task or write a note."
    case .odometerNotANumber: "The odometer must be a number."
    case .odometerLower(let reading):
      "The odometer is lower than \(Format.distance(reading.value)) recorded earlier. Use Update odometer to correct it."
    case .odometerHigher(let reading):
      "The odometer is higher than \(Format.distance(reading.value)) recorded later."
    case .costNotANumber: "The cost must be a number."
    }
  }

  private func save() async {
    guard let form else { return }
    guard form.problems.isEmpty else {
      showsProblems = true
      let count = String(localized: "\(form.problems.count) problems to fix before saving")
      AccessibilityNotification.Announcement(count).post()
      return
    }
    isSaving = true
    defer { isSaving = false }
    let today = form.vehicle.today(at: model.now())
    let before = HeroReadout(snapshot: form.vehicle, today: today)
    do {
      let event = try await model.save(form.draft())
      let state = try await model.state(for: vehicleID)
      guard let snapshot = state.snapshot, let record = state.serviceRecords.first(where: { $0.id == event.id }) else {
        dismiss()
        return
      }
      let areas = Set(form.tasks.filter { form.selectedTasks.contains($0.taskID) }.map(\.area))
      saved = Saved(
        record: record, before: before, after: HeroReadout(snapshot: snapshot, today: today), snapshot: snapshot,
        areas: areas)
    } catch {
      failure = "The service was not saved. Your entry is still here; try again."
      AccessibilityNotification.Announcement(String(localized: "The service was not saved")).post()
      UINotificationFeedbackGenerator().notificationOccurred(.error)
    }
  }
}

/// The success state: stamp, relight, then the numeral rolls to its new value.
private struct ServiceSaved: View {
  var saved: ServiceSheet.Saved
  var today: CalendarDay

  @State private var pressed = false
  @State private var relight = 0
  @State private var showsNewValue = false
  @Environment(\.reducesMotion) private var reducesMotion

  var body: some View {
    ScrollView {
      VStack(spacing: Spacing.l) {
        Card {
          VStack(spacing: Spacing.m) {
            Text(saved.record.title).font(.title3.weight(.semibold)).foregroundStyle(.ink)
            StampMark(day: saved.record.day, odometer: saved.record.odometer, large: true)
              .scaleEffect(pressed || reducesMotion ? 1 : 1.35)
              .opacity(pressed ? 1 : 0)
              .accessibilityIdentifier("service.stamp")
          }
          .frame(maxWidth: .infinity)
        }
        PosterCar(
          bodyType: saved.snapshot.info.bodyType, paint: saved.snapshot.info.paint,
          markers: Markers.states(for: saved.snapshot.evaluations(today: today)), relit: saved.areas,
          relightTrigger: relight, showsLabels: false
        )
        .frame(height: 170)
        .accessibilityHidden(true)
        VStack(alignment: .leading, spacing: Spacing.xs) {
          Text("Next").font(.headline).foregroundStyle(.inkSecondary)
          HeroNumeral(readout: showsNewValue ? saved.after : saved.before)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(saved.after.spoken)
        }
      }
      .padding(Spacing.inset)
    }
    .task {
      // Only reached after a successful write.
      Feedback.shared.stamp()
      AccessibilityNotification.Announcement(String(localized: "Service saved. Next: \(saved.after.spoken)")).post()
      withAnimation(MotionToken.settle.animation(reduceMotion: reducesMotion)) { pressed = true }
      relight += 1
      showsNewValue = true
    }
  }
}
