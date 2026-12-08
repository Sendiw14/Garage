import GarageDesign
import GarageDomain
import GarageGraphics
import GarageMotion
import SwiftUI

/// Root of the Hero Slice: loading, error, empty and the main garage.
public struct GarageRootView: View {
  var model: GarageModel
  @State private var showsSkeleton = false

  public init(model: GarageModel) {
    self.model = model
  }

  public var body: some View {
    Group {
      switch model.phase {
      case .loading:
        // Local data usually arrives first; a placeholder appears only after 100 ms.
        Color.clear.overlay {
          if showsSkeleton { Text("Opening your garage").foregroundStyle(.inkSecondary) }
        }
        .task {
          try? await Task.sleep(for: .milliseconds(100))
          showsSkeleton = true
        }
      case .failed:
        ContentUnavailableView {
          Label("Your garage could not be opened", systemImage: "externaldrive.badge.exclamationmark")
        } description: {
          Text("Nothing was changed or removed.")
        } actions: {
          Button("Try again") { Task { await model.load() } }.buttonStyle(.borderedProminent)
        }
      case .ready:
        if model.selected != nil {
          GarageScreen(model: model)
        } else {
          ContentUnavailableView(
            "No vehicles yet", systemImage: "car.side",
            description: Text("Your vehicles will appear here once they are added."))
        }
      }
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(.garageBackground)
    .task { await model.load() }
  }
}

private enum GarageSheet: Identifiable {
  case odometer(UUID)
  case service(UUID, preselected: UUID?)

  var id: String {
    switch self {
    case .odometer(let vehicle): "odometer-\(vehicle)"
    case .service(let vehicle, let task): "service-\(vehicle)-\(task?.uuidString ?? "")"
    }
  }
}

/// GA01, the main garage.
struct GarageScreen: View {
  var model: GarageModel
  @State private var sheet: GarageSheet?
  @State private var dragOffset: CGFloat = 0
  /// Which way the last switch went, so the outgoing vehicle leaves in the right direction.
  @State private var switchDirection: CGFloat = 1
  @State private var hasSwitched = false
  @Environment(\.dynamicTypeSize) private var typeSize
  @Environment(\.reducesMotion) private var reducesMotion

  var body: some View {
    if let snapshot = model.selected {
      let today = snapshot.today(at: model.now())
      NavigationStack {
        GeometryReader { proxy in
          ScrollView {
            content(snapshot, today: today, available: proxy.size)
          }
        }
        .background(.garageBackground)
        // A hard edge keeps scrolled drawing labels from showing through the status bar and picker.
        .scrollEdgeEffectStyle(.hard, for: .top)
        .toolbar { picker(snapshot) }
        .toolbarTitleDisplayMode(.inline)
        .safeAreaInset(edge: .bottom, alignment: .trailing) { quickAdd(snapshot) }
      }
      .sheet(item: $sheet) { sheet in
        switch sheet {
        case .odometer(let vehicle): OdometerSheet(model: model, vehicleID: vehicle)
        case .service(let vehicle, let task): ServiceSheet(model: model, vehicleID: vehicle, preselected: task)
        }
      }
      .sensoryFeedback(.selection, trigger: model.selected?.vehicleID)
    }
  }

  private func content(_ snapshot: GarageSnapshot, today: CalendarDay, available: CGSize) -> some View {
    let readout = HeroReadout(snapshot: snapshot, today: today)
    let evaluations = snapshot.evaluations(today: today)
    // At accessibility sizes the text grows the hero, so only the drawing has a fixed height.
    let heroHeight = typeSize.isAccessibilitySize ? nil : min(max(available.height * 0.44, 280), 420)

    return VStack(alignment: .leading, spacing: Spacing.l) {
      hero(snapshot, evaluations: evaluations, readout: readout)
        .frame(height: heroHeight)

      Button {
        sheet = .service(snapshot.vehicleID, preselected: readout.taskID)
      } label: {
        HeroNumeral(readout: readout)
      }
      .buttonStyle(.plain)
      .accessibilityElement(children: .ignore)
      .accessibilityLabel(readout.spoken)
      .accessibilityHint("Records a service")
      .accessibilityAddTraits(.isButton)
      .accessibilityIdentifier("hero.numeral")

      if readout.taskID != nil {
        StatusChips(evaluations: evaluations)
      } else {
        Text("No maintenance tasks yet.").font(.subheadline).foregroundStyle(.inkSecondary)
      }

      facts(snapshot)
      recent(snapshot)
    }
    .padding(.horizontal, Spacing.inset)
    .padding(.bottom, Spacing.xl)
  }

  // MARK: Hero and vehicle switch

  private func hero(_ snapshot: GarageSnapshot, evaluations: [TaskEvaluation], readout: HeroReadout) -> some View {
    VStack(alignment: .leading, spacing: Spacing.xs) {
      Text(snapshot.info.name)
        .font(.largeTitle.width(.expanded).weight(.semibold))
        .foregroundStyle(.ink)
        .lineLimit(2)
        .minimumScaleFactor(0.5)
        .accessibilityIdentifier("hero.name")
        .accessibilityAddTraits(.isHeader)
      if snapshot.info.isSample {
        StatusChip("Sample data", systemImage: "theatermasks", tone: .neutral)
      }
      Spacer(minLength: 0)
      ZStack {
        BlueprintHero(
          bodyType: snapshot.info.bodyType, markers: Markers.states(for: evaluations),
          entrance: hasSwitched
            ? .draw(duration: MotionTimeline.switchDrawDuration, delay: MotionTimeline.vehicleSwitch.delay("incomingDraw"))
            : .draw(duration: 0.9, delay: 0)
        )
        .id(snapshot.vehicleID)
        .transition(switchTransition)
      }
      .frame(height: typeSize.isAccessibilitySize ? 200 : nil)
      .offset(x: dragOffset)
      .accessibilityElement(children: .ignore)
      .accessibilityLabel(Text("Body type \(snapshot.info.bodyType.title). Next item: \(readout.spoken)"))
      .accessibilityCustomContent("Components", Markers.spoken(for: evaluations))
      .accessibilityActions {
        if model.snapshots.count > 1 {
          Button("Next vehicle") { switchVehicle(1) }
          Button("Previous vehicle") { switchVehicle(-1) }
        }
        Button("Update odometer") { sheet = .odometer(snapshot.vehicleID) }
        Button("Add service") { sheet = .service(snapshot.vehicleID, preselected: nil) }
      }
      .accessibilityIdentifier("hero.drawing")
      Spacer(minLength: 0)
      Text("Body type · \(snapshot.info.bodyType.title.localizedCapitalized)")
        .font(.footnote)
        .foregroundStyle(.inkSecondary)
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityHidden(true)
    }
    .frame(maxWidth: .infinity, alignment: .leading)
    .contentShape(.rect)
    .simultaneousGesture(swipe)
  }

  private var switchTransition: AnyTransition {
    if reducesMotion { return .opacity.animation(MotionToken.fade.animation) }
    return .asymmetric(
      insertion: .identity,
      removal: .offset(x: -switchDirection * MotionDistance.switchSlide).combined(with: .opacity)
        .animation(MotionToken.micro.animation))
  }

  private var swipe: some Gesture {
    DragGesture(minimumDistance: 24, coordinateSpace: .global)
      .onChanged { value in
        guard isVehicleSwipe(value) else { return }
        // Follows the finger exactly; springs apply only on release.
        dragOffset = reducesMotion ? 0 : value.translation.width
      }
      .onEnded { value in
        guard isVehicleSwipe(value) else {
          dragOffset = 0
          return
        }
        let direction = GestureCommit.direction(
          translation: value.translation.width, velocity: value.velocity.width, travel: 360)
        if direction != 0, switchVehicle(-direction) {
          dragOffset = 0
        } else {
          withAnimation(MotionToken.settle.animation(reduceMotion: reducesMotion)) { dragOffset = 0 }
        }
      }
  }

  /// Horizontal drags only, away from the screen edges that belong to the system.
  private func isVehicleSwipe(_ value: DragGesture.Value) -> Bool {
    value.startLocation.x > 24 && abs(value.translation.width) > abs(value.translation.height)
  }

  @discardableResult
  private func switchVehicle(_ step: Int) -> Bool {
    switchDirection = CGFloat(step)
    hasSwitched = true
    return withAnimation(MotionToken.micro.animation(reduceMotion: reducesMotion)) {
      model.selectNeighbour(step)
    }
  }

  // MARK: Chrome

  @ToolbarContentBuilder
  private func picker(_ snapshot: GarageSnapshot) -> some ToolbarContent {
    ToolbarItem(placement: .topBarLeading) {
      Menu {
        Picker("Vehicle", selection: selection) {
          ForEach(model.snapshots) { vehicle in
            Text(vehicle.info.name).tag(vehicle.vehicleID)
          }
        }
      } label: {
        HStack(spacing: Spacing.xxs) {
          Text("Vehicles")
          Image(systemName: "chevron.up.chevron.down").imageScale(.small)
        }
      }
      .tint(.ink)  // orange on bar glass measures 3.9 to 1
      .accessibilityLabel(Text("Vehicle: \(snapshot.info.name)"))
      .accessibilityIdentifier("vehicle.picker")
    }
  }

  private var selection: Binding<UUID> {
    Binding {
      model.selected?.vehicleID ?? UUID()
    } set: { id in
      let target = model.snapshots.firstIndex { $0.vehicleID == id } ?? 0
      switchDirection = target > model.selectedIndex ? 1 : -1
      hasSwitched = true
      withAnimation(MotionToken.micro.animation(reduceMotion: reducesMotion)) { model.select(id) }
    }
  }

  private func quickAdd(_ snapshot: GarageSnapshot) -> some View {
    Menu {
      Button("Update odometer", systemImage: "gauge.with.dots.needle.bottom.50percent") {
        sheet = .odometer(snapshot.vehicleID)
      }
      .accessibilityIdentifier("quickAdd.odometer")
      Button("Add service", systemImage: "wrench.and.screwdriver") {
        sheet = .service(snapshot.vehicleID, preselected: nil)
      }
      .accessibilityIdentifier("quickAdd.service")
    } label: {
      Image(systemName: "plus")
        .font(.title2.weight(.semibold))
        .foregroundStyle(.onAccent)
        .frame(width: Touch.minimum, height: Touch.minimum)
    }
    .buttonStyle(.glassProminent)
    .buttonBorderShape(.circle)
    .tint(.accentFill)
    .padding(.trailing, Spacing.inset)
    .padding(.bottom, Spacing.xs)
    .accessibilityLabel("Quick add")
    .accessibilityIdentifier("quickAdd")
  }

  // MARK: Facts and records

  private func facts(_ snapshot: GarageSnapshot) -> some View {
    let layout =
      typeSize.isAccessibilitySize
      ? AnyLayout(VStackLayout(spacing: Spacing.s)) : AnyLayout(HStackLayout(alignment: .top, spacing: Spacing.s))
    let reading = snapshot.latestReading
    let last = snapshot.recentServices.first
    return layout {
      fact(
        "Odometer", value: reading.map { Format.distance($0.value) },
        detail: reading.map { Format.day(CalendarDay($0.takenAt, in: .current)) })
      fact("Last service", value: last.map { Format.day($0.day) }, detail: last?.title)
    }
  }

  private func fact(_ title: LocalizedStringKey, value: String?, detail: String?) -> some View {
    Card {
      VStack(alignment: .leading, spacing: Spacing.xxs) {
        Text(title).font(.footnote).foregroundStyle(.inkSecondary)
        Text(value ?? String(localized: "Not recorded")).readoutStyle().foregroundStyle(.ink)
        if let detail {
          Text(detail).font(.caption).foregroundStyle(.inkSecondary).lineLimit(2)
        }
      }
    }
    .accessibilityElement(children: .combine)
  }

  private func recent(_ snapshot: GarageSnapshot) -> some View {
    VStack(alignment: .leading, spacing: 0) {
      Text("Recent").font(.headline).foregroundStyle(.ink).accessibilityAddTraits(.isHeader)
      if snapshot.recentServices.isEmpty {
        Text("No services recorded yet.")
          .font(.subheadline)
          .foregroundStyle(.inkSecondary)
          .padding(.vertical, Spacing.s)
      }
      ForEach(snapshot.recentServices) { record in
        RecordRow(record: record)
        if record.id != snapshot.recentServices.last?.id { Divider() }
      }
    }
  }
}

/// Counts of what needs attention, as labeled chips.
struct StatusChips: View {
  var evaluations: [TaskEvaluation]

  var body: some View {
    let overdue = evaluations.count { $0.status == .overdue }
    let soon = evaluations.count { $0.status == .dueSoon || $0.status == .due }
    ViewThatFits(in: .horizontal) {
      HStack(spacing: Spacing.xs) { chips(overdue: overdue, soon: soon) }
      VStack(alignment: .leading, spacing: Spacing.xs) { chips(overdue: overdue, soon: soon) }
    }
  }

  @ViewBuilder
  private func chips(overdue: Int, soon: Int) -> some View {
    if overdue > 0 {
      StatusChip("\(overdue) overdue", systemImage: "exclamationmark.triangle.fill", tone: .critical)
    }
    if soon > 0 {
      StatusChip("\(soon) due soon", systemImage: "clock.badge.exclamationmark", tone: .warning)
    }
    if overdue == 0 && soon == 0 {
      StatusChip("Nothing due soon", systemImage: "checkmark.circle", tone: .success)
    }
  }
}

enum Markers {
  /// The worst state among the tasks of each component; no usable task means unknown.
  static func states(for evaluations: [TaskEvaluation]) -> [MaintenanceArea: MarkerState] {
    var result: [MaintenanceArea: MarkerState] = [:]
    for evaluation in evaluations where evaluation.task.area != .other {
      let state: MarkerState =
        switch evaluation.status {
        case .overdue: .overdue
        case .due, .dueSoon: .dueSoon
        case .scheduled: .good
        case .unknown, .deferred, .notApplicable: .unknown
        }
      let area = evaluation.task.area
      if rank(state) > rank(result[area] ?? .unknown) { result[area] = state }
    }
    return result
  }

  private static func rank(_ state: MarkerState) -> Int {
    switch state {
    case .unknown: 0
    case .good: 1
    case .dueSoon: 2
    case .overdue: 3
    }
  }

  static func spoken(for evaluations: [TaskEvaluation]) -> Text {
    let states = states(for: evaluations)
    let parts = MaintenanceArea.allCases.filter { $0 != .other }.map { area in
      let title = String(localized: area.title)
      return switch states[area] ?? .unknown {
      case .overdue: String(localized: "\(title) overdue")
      case .dueSoon: String(localized: "\(title) due soon")
      case .good: String(localized: "\(title) up to date")
      case .unknown: String(localized: "\(title) unknown")
      }
    }
    return Text(parts.formatted(.list(type: .and)))
  }
}

extension BodyType {
  var title: String {
    switch self {
    case .sedan: String(localized: "sedan")
    case .hatchback: String(localized: "hatchback")
    }
  }
}
