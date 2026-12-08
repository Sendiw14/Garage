import GarageDesign
import GarageDomain
import GarageMotion
import SwiftUI

/// CA11, update odometer.
struct OdometerSheet: View {
  var model: GarageModel
  var vehicleID: UUID

  @State private var form: OdometerForm?
  @State private var failure: LocalizedStringKey?
  @State private var isSaving = false
  @State private var confirmsDiscard = false
  @State private var savedCount = 0
  @FocusState private var fieldFocused: Bool
  @Environment(\.dismiss) private var dismiss
  @Environment(\.accessibilityVoiceOverEnabled) private var voiceOver
  @Environment(\.accessibilitySwitchControlEnabled) private var switchControl

  /// The optional values start the sheet in a given state, for snapshot tests (plan 16.6).
  init(model: GarageModel, vehicleID: UUID, form: OdometerForm? = nil, failure: LocalizedStringKey? = nil) {
    self.model = model
    self.vehicleID = vehicleID
    _form = State(initialValue: form)
    _failure = State(initialValue: failure)
  }

  var body: some View {
    NavigationStack {
      ScrollView {
        if let form {
          content(form).padding(Spacing.inset)
        } else if let failure {
          Text(failure).padding(Spacing.inset).frame(maxWidth: .infinity)
        }
      }
      .background(.garageBackground)
      .navigationTitle("Update odometer")
      .toolbarTitleDisplayMode(.inline)
      .toolbar {
        ToolbarItem(placement: .cancellationAction) {
          Button("Cancel") {
            if form?.hasChanges == true { confirmsDiscard = true } else { dismiss() }
          }
          .tint(.ink)  // orange text on bar glass fails the contrast audit
          .confirmationDialog("Discard this reading?", isPresented: $confirmsDiscard) {
            Button("Discard reading", role: .destructive) { dismiss() }
            Button("Keep editing", role: .cancel) {}
          }
        }
        ToolbarItem(placement: .confirmationAction) {
          Button(failure == nil ? "Save" : "Retry") { Task { form == nil ? await load() : await save() } }
            .disabled(form.map { !$0.canSave || isSaving } ?? (failure == nil))
            .accessibilityIdentifier("odometer.save")
            .tint(.ink)
        }
      }
    }
    .interactiveDismissDisabled(form?.hasChanges == true)
    .sensoryFeedback(.success, trigger: savedCount)
    .task { await load() }
  }

  private func load() async {
    guard form == nil, let vehicle = model.snapshots.first(where: { $0.vehicleID == vehicleID }) else { return }
    do {
      let form = OdometerForm(vehicle: vehicle, state: try await model.state(for: vehicleID), now: model.now())
      // Assistive technologies start in the numeric field.
      form.isTyping = voiceOver || switchControl
      self.form = form
      failure = nil
    } catch {
      failure = "The odometer history could not be read. Nothing was changed."
    }
  }

  @ViewBuilder
  private func content(_ form: OdometerForm) -> some View {
    @Bindable var form = form
    VStack(alignment: .leading, spacing: Spacing.m) {
      if form.isTyping {
        HStack(alignment: .firstTextBaseline) {
          TextField("Reading", text: $form.text)
            .keyboardType(.decimalPad)
            .font(.largeTitle.monospacedDigit().weight(.semibold))
            .focused($fieldFocused)
            .accessibilityLabel(Text("Odometer reading in \(Format.spoken(form.unit))"))
            .accessibilityIdentifier("odometer.field")
          Text(form.unit.symbol).font(.title3).foregroundStyle(.inkSecondary)
        }
        .padding(Spacing.m)
        .background(.surface, in: .rect(cornerRadius: Radius.standard))
        if form.value == nil {
          problem("Enter a number up to 999,999.9.")
        }
      } else {
        OdometerWheel(tenths: $form.tenths, unit: form.unit)
      }

      Button(
        form.isTyping ? "Use the wheel" : "Type the reading", systemImage: form.isTyping ? "dial.medium" : "keyboard"
      ) {
        form.isTyping.toggle()
        fieldFocused = form.isTyping
      }
      .frame(minHeight: Touch.minimum)
      .accessibilityIdentifier("odometer.typeToggle")

      details(form)
      if form.conflictingReading != nil { correction(form) }
      if form.isLargeJump {
        Label(
          "That is more than 1,500 km a day since the last reading. Check it before saving.",
          systemImage: "exclamationmark.circle")
          .font(.subheadline)
          .foregroundStyle(.statusWarning)
          .accessibilityIdentifier("odometer.jumpWarning")
      }
      if let failure { problem(failure) }
    }
    .frame(maxWidth: .infinity, alignment: .leading)
  }

  private func details(_ form: OdometerForm) -> some View {
    VStack(alignment: .leading, spacing: Spacing.xxs) {
      let time = form.openedAt.formatted(date: .abbreviated, time: .shortened)
      Text("In \(Format.spoken(form.unit)), taken \(time)")
      if let value = form.value {
        let other: DistanceUnit = form.unit == .kilometers ? .miles : .kilometers
        Text("Equals \(Format.distance(meters: value.meters, in: other)). It is saved in \(form.unit.symbol).")
      }
      if let latest = form.vehicle.latestReading {
        Text("Last reading \(Format.distance(latest.value)) on \(Format.day(CalendarDay(latest.takenAt, in: .current)))")
      } else {
        Text("No earlier reading")
      }
    }
    .font(.footnote.monospacedDigit())
    .foregroundStyle(.inkSecondary)
  }

  @ViewBuilder
  private func correction(_ form: OdometerForm) -> some View {
    @Bindable var form = form
    VStack(alignment: .leading, spacing: Spacing.s) {
      if let previous = form.conflictingReading {
        let value = Format.distance(previous.value)
        let day = Format.day(CalendarDay(previous.takenAt, in: .current))
        problem("This is lower than \(value), recorded on \(day). Choose what happened.")
      }
      choiceButton("Correct the previous reading", .correctPrevious, form: form)
      choiceButton("The odometer was replaced", .replaced, form: form)
      if form.choice != nil {
        TextField("Reason (required)", text: $form.reason, axis: .vertical)
          .padding(Spacing.m)
          .background(.surface, in: .rect(cornerRadius: Radius.standard))
          .accessibilityIdentifier("odometer.reason")
        if case .lowerThanPrevious(let earlier) = form.issue, form.choice == .correctPrevious {
          let value = Format.distance(earlier.value)
          problem("It is also lower than an earlier reading of \(value), which cannot be corrected here yet.")
        }
      }
    }
  }

  private func choiceButton(_ title: LocalizedStringKey, _ choice: OdometerForm.Choice, form: OdometerForm) -> some View {
    Button {
      form.choice = choice
    } label: {
      Label(title, systemImage: form.choice == choice ? "largecircle.fill.circle" : "circle")
        .frame(maxWidth: .infinity, minHeight: Touch.minimum, alignment: .leading)
    }
    .accessibilityAddTraits(form.choice == choice ? .isSelected : [])
  }

  private func problem(_ text: LocalizedStringKey) -> some View {
    Label(text, systemImage: "exclamationmark.triangle.fill")
      .font(.subheadline)
      .foregroundStyle(.statusCritical)
  }

  private func save() async {
    guard let form, form.canSave else { return }
    isSaving = true
    defer { isSaving = false }
    do {
      try await model.save(try form.draft())
      savedCount += 1
      AccessibilityNotification.Announcement(String(localized: "Odometer saved")).post()
      dismiss()
    } catch {
      failure = "The reading was not saved. Your entry is still here; try again."
      AccessibilityNotification.Announcement(String(localized: "The reading was not saved")).post()
      UINotificationFeedbackGenerator().notificationOccurred(.error)
    }
  }
}
