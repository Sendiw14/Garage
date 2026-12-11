import GarageDesign
import GarageDomain
import GarageGraphics
import GarageMotion
import Foundation
import SwiftUI

/// GA06, add or edit a vehicle. A new vehicle can bring its first reading and a few common tasks.
struct VehicleSheet: View {
  var model: GarageModel
  @State private var form: VehicleForm
  @State private var showsProblems = false
  @State private var isSaving = false
  @State private var failure: LocalizedStringKey?
  @State private var confirmsDiscard = false
  @Environment(\.dismiss) private var dismiss

  init(model: GarageModel, editing: GarageSnapshot? = nil) {
    self.model = model
    _form = State(initialValue: VehicleForm(editing: editing, now: model.now()))
  }

  var body: some View {
    @Bindable var form = self.form
    NavigationStack {
      Form {
        Section {
          PosterCar(bodyType: form.bodyType, paint: form.paint, showsMarkers: false)
            .padding(.vertical, Spacing.s)
            .frame(maxWidth: .infinity)
            .accessibilityHidden(true)
        }
        .listRowBackground(Color.clear)

        if let failure {
          Section {
            Label(failure, systemImage: "exclamationmark.triangle.fill")
              .foregroundStyle(.statusCritical)
              .accessibilityIdentifier("vehicle.failure")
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
          TextField("Name, such as Daily", text: $form.name)
            .textInputAutocapitalization(.words)
            .accessibilityIdentifier("vehicle.name")
          Picker("Body", selection: $form.bodyType) {
            ForEach(BodyType.allCases, id: \.self) { type in
              Text(type.title.localizedCapitalized).tag(type)
            }
          }
          .pickerStyle(.segmented)
          .accessibilityIdentifier("vehicle.body")
        }

        Section {
          PaintSwatches(selection: $form.paint)
            .padding(.vertical, Spacing.xxs)
        } header: {
          Text("Paint")
        } footer: {
          Text("Only for the picture, so you can tell your vehicles apart at a glance.")
        }

        if form.isNew { newVehicleSections(form) }
      }
      .scrollContentBackground(.hidden)
      .background(.garageBackground)
      .navigationTitle(form.isNew ? "Add vehicle" : "Edit vehicle")
      .toolbarTitleDisplayMode(.inline)
      .toolbar {
        ToolbarItem(placement: .cancellationAction) {
          Button("Cancel") {
            if form.hasChanges { confirmsDiscard = true } else { dismiss() }
          }
          .tint(.ink)
          .confirmationDialog("Discard this vehicle?", isPresented: $confirmsDiscard) {
            Button("Discard changes", role: .destructive) { dismiss() }
            Button("Keep editing", role: .cancel) {}
          }
        }
        ToolbarItem(placement: .confirmationAction) {
          Button("Save") { Task { await save() } }
            .disabled(isSaving)
            .tint(.ink)
            .accessibilityIdentifier("vehicle.save")
        }
      }
    }
    .interactiveDismissDisabled(form.hasChanges)
  }

  @ViewBuilder
  private func newVehicleSections(_ form: VehicleForm) -> some View {
    @Bindable var form = form
    Section {
      Picker("Unit", selection: $form.unit) {
        Text("Kilometers").tag(DistanceUnit.kilometers)
        Text("Miles").tag(DistanceUnit.miles)
      }
      .pickerStyle(.segmented)
      LabeledContent("Odometer (\(form.unit.symbol))") {
        TextField("Optional", text: $form.odometerText)
          .keyboardType(.decimalPad)
          .multilineTextAlignment(.trailing)
          .accessibilityIdentifier("vehicle.odometer")
      }
    } header: {
      Text("Distance")
    } footer: {
      Text("The unit is set once. You can add the reading now or later.")
    }

    Section {
      ForEach(form.starters) { starter in
        Toggle(isOn: Binding(
          get: { form.chosenStarters.contains(starter.id) },
          set: { on in
            if on { form.chosenStarters.insert(starter.id) } else { form.chosenStarters.remove(starter.id) }
          })
        ) {
          VStack(alignment: .leading, spacing: 2) {
            Text(starter.name)
            if let interval = starter.intervalText {
              Text(interval).font(.footnote.monospacedDigit()).foregroundStyle(.inkSecondary)
            }
          }
        }
        .tint(.statusSuccess)
      }
    } header: {
      Text("Starting tasks")
    } footer: {
      Text(
        "Common starting points, not your maker's schedule. Check the owner's manual and edit them any time. "
          + "Each stays unknown until you say when it was last done.")
    }
  }

  private func message(_ problem: VehicleForm.Problem) -> LocalizedStringKey {
    switch problem {
    case .nameMissing: "Give the vehicle a name."
    case .odometerNotANumber: "The odometer reading must be a number."
    }
  }

  private func save() async {
    guard form.problems.isEmpty else {
      withAnimation { showsProblems = true }
      return
    }
    guard form.hasChanges || form.isNew else {
      dismiss()
      return
    }
    isSaving = true
    defer { isSaving = false }
    do {
      try await model.saveAll(form.drafts())
      model.select(form.vehicleID)
      dismiss()
    } catch {
      // Every record has a fixed identifier, so trying again never adds anything twice.
      failure =
        form.isNew
        ? "The vehicle could not be fully saved. Try again; nothing already saved is added twice."
        : "The changes could not be saved. Nothing was changed."
    }
  }
}

extension StarterTask {
  var intervalText: String? {
    // The identifier is never saved; it only lets the shared interval wording be reused.
    definition(id: UUID()).intervalText
  }
}

/// The paint choices as large round swatches. Each has its name for VoiceOver.
struct PaintSwatches: View {
  @Binding var selection: VehiclePaint

  var body: some View {
    LazyVGrid(columns: [GridItem(.adaptive(minimum: Touch.minimum + 4), spacing: Spacing.s)], spacing: Spacing.s) {
      ForEach(VehiclePaint.allCases, id: \.self) { paint in
        Button {
          selection = paint
        } label: {
          ZStack {
            Circle().fill(paint.color)
            Circle().strokeBorder(.hairline.opacity(0.5), lineWidth: 1)
            if selection == paint {
              Circle().strokeBorder(Color.ink, lineWidth: 2.5).padding(-5)
              Image(systemName: "checkmark")
                .font(.caption.weight(.bold))
                .foregroundStyle(paint.isLight ? Color.black : Color.white)
            }
          }
          .frame(width: 36, height: 36)
          .frame(minWidth: Touch.minimum, minHeight: Touch.minimum)
          .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text(paint.title))
        .accessibilityAddTraits(selection == paint ? .isSelected : [])
        .accessibilityIdentifier("paint.\(paint.rawValue)")
      }
    }
    .sensoryFeedback(.selection, trigger: selection)
  }
}
