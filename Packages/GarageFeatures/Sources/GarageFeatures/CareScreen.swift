import GarageDesign
import GarageDomain
import GarageGraphics
import GarageMotion
import SwiftUI

private enum CareSheet: Identifiable {
  case addTask(GarageSnapshot)
  case addVehicle
  case editVehicle(GarageSnapshot)

  var id: String {
    switch self {
    case .addTask(let vehicle): "addTask-\(vehicle.vehicleID)"
    case .addVehicle: "addVehicle"
    case .editVehicle(let vehicle): "editVehicle-\(vehicle.vehicleID)"
    }
  }
}

/// CA01, the Care tab: every task grouped by what it needs, plus the vehicle's histories.
struct CareScreen: View {
  var model: GarageModel
  @State private var sheet: CareSheet?

  var body: some View {
    NavigationStack {
      Group {
        if let snapshot = model.selected {
          list(snapshot, today: snapshot.today(at: model.now()))
            .toolbar {
              ToolbarItem(placement: .topBarLeading) {
                VehiclePicker(
                  model: model, selection: selection, identifier: "care.vehicle.picker",
                  add: { sheet = .addVehicle }, edit: { sheet = .editVehicle(snapshot) })
              }
              ToolbarItem(placement: .primaryAction) {
                Button("Add task", systemImage: "plus") { sheet = .addTask(snapshot) }
                  .tint(.ink)
                  .accessibilityIdentifier("care.addTask")
              }
            }
        }
      }
      .navigationTitle("Care")
      .background(.garageBackground)
    }
    .sheet(item: $sheet) { sheet in
      switch sheet {
      case .addTask(let vehicle): TaskSheet(model: model, vehicle: vehicle)
      case .addVehicle: VehicleSheet(model: model)
      case .editVehicle(let vehicle): VehicleSheet(model: model, editing: vehicle)
      }
    }
  }

  private var selection: Binding<UUID> {
    Binding { model.selected?.vehicleID ?? UUID() } set: { model.select($0) }
  }

  private func list(_ snapshot: GarageSnapshot, today: CalendarDay) -> some View {
    let evaluations = snapshot.evaluations(today: today)
    return List {
      Section {
        NavigationLink {
          ServiceHistoryScreen(model: model, vehicleID: snapshot.vehicleID)
        } label: {
          Label("Service history", systemImage: "book.closed")
        }
        .accessibilityIdentifier("care.serviceHistory")
        NavigationLink {
          OdometerHistoryScreen(model: model, vehicleID: snapshot.vehicleID)
        } label: {
          Label("Odometer history", systemImage: "gauge.with.dots.needle.bottom.50percent")
        }
        .accessibilityIdentifier("care.odometerHistory")
      }
      .listRowBackground(Color.surface)

      if evaluations.isEmpty {
        Section {
          VStack(alignment: .leading, spacing: Spacing.s) {
            Text("No tasks yet").font(.headline).foregroundStyle(.ink)
            Text("Add what this vehicle needs and how often, and Care keeps count of when each one is due.")
              .font(.subheadline)
              .foregroundStyle(.inkSecondary)
            Button("Add a task", systemImage: "plus") { sheet = .addTask(snapshot) }
              .font(.body.weight(.semibold))
              .tint(.accentText)
          }
          .padding(.vertical, Spacing.xs)
        }
        .listRowBackground(Color.surface)
      }

      ForEach(CareGroup.allCases, id: \.self) { group in
        let members = evaluations.filter { $0.careGroup == group }
        if !members.isEmpty {
          Section {
            ForEach(members) { evaluation in
              NavigationLink {
                TaskDetailScreen(model: model, vehicleID: snapshot.vehicleID, taskID: evaluation.id)
              } label: {
                TaskRow(evaluation: evaluation)
              }
            }
          } header: {
            Text(group.title)
          } footer: {
            if group == .needsStart {
              Text("Open a task and add when it was last done. Until then it stays unknown rather than guessed.")
            }
          }
          .listRowBackground(Color.surface)
        }
      }
    }
    .scrollContentBackground(.hidden)
    .background(.garageBackground)
  }
}

/// One task: where it stands, its schedule, its history, and what can be done with it.
struct TaskDetailScreen: View {
  var model: GarageModel
  var vehicleID: UUID
  var taskID: UUID

  @State private var history: [ServiceRecord] = []
  @State private var sheet: Sheet?
  @State private var confirmsStop = false
  @State private var failure: LocalizedStringKey?

  private enum Sheet: Identifiable {
    case service, edit
    var id: Self { self }
  }

  private var snapshot: GarageSnapshot? { model.snapshots.first { $0.vehicleID == vehicleID } }

  var body: some View {
    Group {
      if let snapshot, let task = snapshot.tasks.first(where: { $0.definition.taskID == taskID }),
        let evaluation = snapshot.evaluations(today: snapshot.today(at: model.now())).first(where: { $0.id == taskID })
      {
        content(snapshot, task: task, evaluation: evaluation)
      } else {
        ContentUnavailableView("This task is no longer here", systemImage: "checklist")
      }
    }
    .background(.garageBackground)
    .navigationTitle("Task")
    .toolbarTitleDisplayMode(.inline)
    .task(id: model.snapshots) { await loadHistory() }
  }

  private func content(_ snapshot: GarageSnapshot, task: TaskSnapshot, evaluation: TaskEvaluation) -> some View {
    ScrollView {
      VStack(alignment: .leading, spacing: Spacing.l) {
        VStack(alignment: .leading, spacing: Spacing.s) {
          StatusChip(evaluation.statusTitle, systemImage: evaluation.statusImage, tone: evaluation.tone)
          Text(task.definition.name)
            .font(.largeTitle.weight(.bold).width(.expanded))
            .foregroundStyle(.ink)
            .accessibilityAddTraits(.isHeader)
          Text(evaluation.remainingText)
            .font(.title2.weight(.semibold).monospacedDigit())
            .foregroundStyle(evaluation.status == .overdue ? .statusCritical : .ink)
          if let fraction = evaluation.fraction {
            LifeBar(fraction: fraction, overdue: evaluation.status == .overdue)
          }
        }

        actions(snapshot, evaluation: evaluation)
        schedule(snapshot, task: task, evaluation: evaluation)

        VStack(alignment: .leading, spacing: Spacing.xs) {
          SectionHeader("Done before")
          if history.isEmpty {
            Text("Not recorded as done yet.").font(.subheadline).foregroundStyle(.inkSecondary)
          }
          ForEach(history) { record in
            RecordRow(record: record)
            if record.id != history.last?.id { Divider() }
          }
        }
      }
      .padding(Spacing.inset)
      .frame(maxWidth: 680, alignment: .leading)
      .frame(maxWidth: .infinity)
    }
    .sheet(item: $sheet) { sheet in
      switch sheet {
      case .service: ServiceSheet(model: model, vehicleID: vehicleID, preselected: taskID)
      case .edit: TaskSheet(model: model, vehicle: snapshot, editing: task.definition)
      }
    }
  }

  private func actions(_ snapshot: GarageSnapshot, evaluation: TaskEvaluation) -> some View {
    VStack(alignment: .leading, spacing: Spacing.s) {
      Button {
        sheet = .service
      } label: {
        Label("Record as done", systemImage: "checkmark.seal")
          .font(.headline)
          .foregroundStyle(.onAccent)
          .frame(maxWidth: .infinity, minHeight: Touch.minimum)
      }
      .buttonStyle(.borderedProminent)
      .buttonBorderShape(.capsule)
      .tint(.accentFill)
      .accessibilityIdentifier("task.recordDone")

      HStack(spacing: Spacing.s) {
        Button {
          sheet = .edit
        } label: {
          Label("Edit", systemImage: "pencil").frame(maxWidth: .infinity, minHeight: Touch.minimum - 12)
        }
        .accessibilityIdentifier("task.edit")
        if evaluation.status == .notApplicable || evaluation.status == .deferred {
          Button {
            Task { await change(.active) }
          } label: {
            Label("Resume tracking", systemImage: "play.circle")
              .frame(maxWidth: .infinity, minHeight: Touch.minimum - 12)
          }
        } else {
          Button {
            confirmsStop = true
          } label: {
            Label("Stop tracking", systemImage: "minus.circle")
              .frame(maxWidth: .infinity, minHeight: Touch.minimum - 12)
          }
          .confirmationDialog("Stop tracking this task?", isPresented: $confirmsStop, titleVisibility: .visible) {
            Button("Stop tracking", role: .destructive) { Task { await change(.notApplicable) } }
            Button("Keep tracking", role: .cancel) {}
          } message: {
            Text("It moves to Paused or not tracked. Its history stays, and you can resume it at any time.")
          }
        }
      }
      .buttonStyle(.bordered)
      .tint(.ink)

      if let failure {
        Label(failure, systemImage: "exclamationmark.triangle.fill").foregroundStyle(.statusCritical)
      }
    }
  }

  private func schedule(_ snapshot: GarageSnapshot, task: TaskSnapshot, evaluation: TaskEvaluation) -> some View {
    let unit = snapshot.info.distanceUnit
    return Card {
      VStack(alignment: .leading, spacing: Spacing.s) {
        row("Schedule", task.definition.intervalText ?? String(localized: "No interval"))
        row("Part", String(localized: task.definition.area.title))
        Divider()
        row(
          "Counted from",
          task.baselineDay.map { Format.day($0) } ?? String(localized: "Unknown"))
        if let meters = task.baselineContinuousMeters {
          row("At", Format.distance(meters: meters, in: unit))
        }
        if let due = evaluation.dueDay {
          row("Due by date", Format.day(due))
        }
        if let interval = task.definition.distanceInterval?.meters, let start = task.baselineContinuousMeters {
          row("Due at", Format.distance(meters: start + interval, in: unit))
        }
      }
    }
  }

  private func row(_ title: LocalizedStringResource, _ value: String) -> some View {
    LabeledContent {
      Text(value).font(.body.monospacedDigit()).foregroundStyle(.ink).multilineTextAlignment(.trailing)
    } label: {
      Text(title).foregroundStyle(.inkSecondary)
    }
  }

  private func change(_ change: TaskStatusChange.Change) async {
    do {
      try await model.change(taskID, to: change, for: vehicleID)
      failure = nil
    } catch {
      failure = "That change could not be saved. Nothing was changed."
    }
  }

  private func loadHistory() async {
    guard let state = try? await model.state(for: vehicleID) else { return }
    let done = Set(state.services.filter { $0.value.completedTaskIDs.contains(taskID) }.map(\.stamp.eventID))
    history = state.serviceRecords.filter { done.contains($0.id) }
  }
}

/// CA05, add or edit a task.
struct TaskSheet: View {
  var model: GarageModel
  @State private var form: TaskForm
  @State private var showsProblems = false
  @State private var isSaving = false
  @State private var failure: LocalizedStringKey?
  @State private var confirmsDiscard = false
  @Environment(\.dismiss) private var dismiss

  init(model: GarageModel, vehicle: GarageSnapshot, editing: TaskDefinition? = nil) {
    self.model = model
    _form = State(initialValue: TaskForm(vehicle: vehicle, editing: editing, now: model.now()))
  }

  var body: some View {
    @Bindable var form = self.form
    NavigationStack {
      Form {
        if let failure {
          Section {
            Label(failure, systemImage: "exclamationmark.triangle.fill").foregroundStyle(.statusCritical)
          }
        }
        if showsProblems, !form.problems.isEmpty {
          Section {
            ForEach(form.problems, id: \.self) { problem in
              Label(message(problem), systemImage: "exclamationmark.triangle.fill").foregroundStyle(.statusCritical)
            }
          } header: {
            Text("Fix before saving")
          }
        }
        Section {
          TextField("Name, such as Oil change", text: $form.name)
            .accessibilityIdentifier("task.name")
          Picker("Part", selection: $form.area) {
            ForEach(MaintenanceArea.allCases, id: \.self) { area in
              Text(area.title).tag(area)
            }
          }
        }
        Section {
          LabeledContent("Distance (\(form.unit.symbol))") {
            TextField("None", text: $form.distanceText)
              .keyboardType(.decimalPad)
              .multilineTextAlignment(.trailing)
              .accessibilityIdentifier("task.distance")
          }
          LabeledContent("Months") {
            TextField("None", text: $form.monthsText)
              .keyboardType(.numberPad)
              .multilineTextAlignment(.trailing)
              .accessibilityIdentifier("task.months")
          }
        } header: {
          Text("Repeat every")
        } footer: {
          Text("Fill in one or both. When both are set, whichever comes first counts.")
        }
        Section {
          Toggle("I know when it was last done", isOn: $form.knowsLastDone.animation())
            .tint(.statusSuccess)
          if form.knowsLastDone {
            DatePicker("Date", selection: $form.lastDoneDate, in: ...form.openedAt, displayedComponents: .date)
            LabeledContent("Odometer (\(form.unit.symbol))") {
              TextField("Not recorded", text: $form.lastDoneOdometerText)
                .keyboardType(.decimalPad)
                .multilineTextAlignment(.trailing)
            }
          }
        } header: {
          Text("Last done")
        } footer: {
          Text("Used until you record this task as done. Without it the task stays unknown instead of guessed.")
        }
      }
      .scrollContentBackground(.hidden)
      .background(.garageBackground)
      .navigationTitle(form.editing == nil ? "Add task" : "Edit task")
      .toolbarTitleDisplayMode(.inline)
      .toolbar {
        ToolbarItem(placement: .cancellationAction) {
          Button("Cancel") {
            if form.hasChanges { confirmsDiscard = true } else { dismiss() }
          }
          .tint(.ink)
          .confirmationDialog("Discard this task?", isPresented: $confirmsDiscard) {
            Button("Discard changes", role: .destructive) { dismiss() }
            Button("Keep editing", role: .cancel) {}
          }
        }
        ToolbarItem(placement: .confirmationAction) {
          Button("Save") { Task { await save() } }
            .disabled(isSaving)
            .tint(.ink)
            .accessibilityIdentifier("task.save")
        }
      }
    }
    .interactiveDismissDisabled(form.hasChanges)
  }

  private func message(_ problem: TaskForm.Problem) -> LocalizedStringKey {
    switch problem {
    case .nameMissing: "Give the task a name."
    case .noInterval: "Set a distance, a number of months, or both."
    case .distanceNotANumber: "The distance must be a number above zero."
    case .monthsNotANumber: "Months must be a whole number from 1 to 240."
    case .lastOdometerNotANumber: "The last odometer reading must be a number."
    }
  }

  private func save() async {
    guard form.problems.isEmpty else {
      withAnimation { showsProblems = true }
      return
    }
    isSaving = true
    defer { isSaving = false }
    do {
      try await model.save(form.draft())
      dismiss()
    } catch {
      failure = "The task could not be saved. Nothing was changed. Try again."
    }
  }
}
