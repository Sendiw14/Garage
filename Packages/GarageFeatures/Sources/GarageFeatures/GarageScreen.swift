import GarageDesign
import GarageDomain
import GarageGraphics
import GarageMotion
import SwiftUI

enum GarageTab: Hashable {
  case garage, care
}

/// Root of the app: loading, error, the empty garage, then the tab bar.
/// Only tabs whose screens work are shown; more arrive with later milestones (D-23).
public struct GarageRootView: View {
  var model: GarageModel
  @State private var showsSkeleton = false
  @State private var tab = GarageTab.garage
  @State private var addsVehicle = false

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
          TabView(selection: $tab) {
            Tab("Garage", systemImage: "car.side", value: GarageTab.garage) {
              GarageScreen(model: model) { tab = .care }
            }
            Tab("Care", systemImage: "wrench.and.screwdriver", value: GarageTab.care) {
              CareScreen(model: model)
            }
          }
        } else {
          EmptyGarage { addsVehicle = true }
        }
      }
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(.garageBackground)
    .sheet(isPresented: $addsVehicle) { VehicleSheet(model: model) }
    .task { await model.load() }
  }
}

/// The first thing a new owner sees. One clear action, no pretend data.
struct EmptyGarage: View {
  var add: () -> Void

  var body: some View {
    ScrollView {
      VStack(spacing: Spacing.l) {
        PosterCar(bodyType: .hatchback, paint: .signal, showsMarkers: false)
          .frame(maxWidth: 340)
          .padding(.top, Spacing.xxl)
          .accessibilityHidden(true)
        VStack(spacing: Spacing.s) {
          Text("Your garage is empty")
            .font(.largeTitle.weight(.bold).width(.expanded))
            .foregroundStyle(.ink)
            .accessibilityAddTraits(.isHeader)
          Text("Add a vehicle to see what is due next, keep its service history and track the odometer.")
            .font(.body)
            .foregroundStyle(.inkSecondary)
        }
        .multilineTextAlignment(.center)
        Button(action: add) {
          Label("Add your first vehicle", systemImage: "plus")
            .font(.headline)
            .foregroundStyle(.onAccent)
            .frame(maxWidth: .infinity, minHeight: Touch.minimum)
        }
        .buttonStyle(.borderedProminent)
        .buttonBorderShape(.capsule)
        .tint(.accentFill)
        .accessibilityIdentifier("garage.addFirstVehicle")
      }
      .padding(Spacing.inset)
      .frame(maxWidth: 560)
      .frame(maxWidth: .infinity)
    }
  }
}

private enum GarageSheet: Identifiable {
  case odometer(UUID)
  case service(UUID, preselected: UUID?)
  case addVehicle
  case editVehicle(GarageSnapshot)
  case addTask(GarageSnapshot)
  case showroom(GarageSnapshot)

  var id: String {
    switch self {
    case .odometer(let vehicle): "odometer-\(vehicle)"
    case .service(let vehicle, let task): "service-\(vehicle)-\(task?.uuidString ?? "")"
    case .addVehicle: "addVehicle"
    case .editVehicle(let vehicle): "editVehicle-\(vehicle.vehicleID)"
    case .addTask(let vehicle): "addTask-\(vehicle.vehicleID)"
    case .showroom(let vehicle): "showroom-\(vehicle.vehicleID)"
    }
  }
}

/// GA01, the main garage, as a poster (design v2): the next job as one huge number,
/// the owner's car in their own paint, then what comes after, the key facts and the logbook.
struct GarageScreen: View {
  var model: GarageModel
  var showCare: () -> Void
  @State private var sheet: GarageSheet?
  @State private var dragOffset: CGFloat = 0
  /// Which way the last switch went, so the outgoing vehicle leaves in the right direction.
  @State private var switchDirection: CGFloat = 1
  @Environment(\.dynamicTypeSize) private var typeSize
  @Environment(\.reducesMotion) private var reducesMotion

  var body: some View {
    if let snapshot = model.selected {
      let today = snapshot.today(at: model.now())
      NavigationStack {
        ScrollView {
          content(snapshot, today: today)
        }
        .background(.garageBackground)
        // A hard edge keeps scrolled picture labels from showing through the status bar and picker.
        .scrollEdgeEffectStyle(.hard, for: .top)
        .toolbar {
          ToolbarItem(placement: .topBarLeading) {
            VehiclePicker(
              model: model, selection: selection, identifier: "vehicle.picker",
              add: { sheet = .addVehicle }, edit: { sheet = .editVehicle(snapshot) })
          }
        }
        .toolbarTitleDisplayMode(.inline)
        .safeAreaInset(edge: .bottom, alignment: .trailing) { quickAdd(snapshot) }
      }
      .sheet(item: $sheet) { sheet in
        switch sheet {
        case .odometer(let vehicle): OdometerSheet(model: model, vehicleID: vehicle)
        case .service(let vehicle, let task): ServiceSheet(model: model, vehicleID: vehicle, preselected: task)
        case .addVehicle: VehicleSheet(model: model)
        case .editVehicle(let vehicle): VehicleSheet(model: model, editing: vehicle)
        case .addTask(let vehicle): TaskSheet(model: model, vehicle: vehicle)
        case .showroom(let vehicle):
          CarShowroom(name: vehicle.info.name, bodyType: vehicle.info.bodyType, paint: vehicle.info.paint ?? .signal)
        }
      }
      .sensoryFeedback(.selection, trigger: model.selected?.vehicleID)
    }
  }

  private func content(_ snapshot: GarageSnapshot, today: CalendarDay) -> some View {
    let readout = HeroReadout(snapshot: snapshot, today: today)
    let evaluations = snapshot.evaluations(today: today)

    return VStack(alignment: .leading, spacing: Spacing.xl) {
      header(snapshot)

      Button {
        sheet = .service(snapshot.vehicleID, preselected: readout.taskID)
      } label: {
        PosterNumeral(readout: readout)
      }
      .buttonStyle(.plain)
      .accessibilityElement(children: .ignore)
      .accessibilityLabel(readout.spoken)
      .accessibilityHint("Records a service")
      .accessibilityAddTraits(.isButton)
      .accessibilityIdentifier("hero.numeral")

      VStack(alignment: .leading, spacing: Spacing.m) {
        stage(snapshot, evaluations: evaluations, readout: readout)
        if !evaluations.isEmpty {
          StatusChips(evaluations: evaluations)
        }
      }

      upNext(snapshot, evaluations: evaluations, readout: readout)
      facts(snapshot, evaluations: evaluations)
      logbook(snapshot)
    }
    .padding(.horizontal, Spacing.inset)
    .padding(.top, Spacing.s)
    .padding(.bottom, Spacing.huge)
    .frame(maxWidth: 680)
    .frame(maxWidth: .infinity)
  }

  // MARK: Header and poster

  private func header(_ snapshot: GarageSnapshot) -> some View {
    VStack(alignment: .leading, spacing: Spacing.xs) {
      HStack(spacing: Spacing.xs) {
        Text(subtitle(snapshot.info))
          .eyebrowStyle()
          .foregroundStyle(.inkSecondary)
        if snapshot.info.isSample {
          StatusChip("Sample data", systemImage: "theatermasks", tone: .neutral)
        }
      }
      Text(snapshot.info.name)
        .font(.largeTitle.width(.expanded).weight(.bold))
        .foregroundStyle(.ink)
        .lineLimit(2)
        .minimumScaleFactor(0.5)
        .accessibilityIdentifier("hero.name")
        .accessibilityAddTraits(.isHeader)
    }
  }

  private func subtitle(_ info: VehicleInfo) -> String {
    let paint = String(localized: (info.paint ?? .signal).title)
    return String(localized: "\(info.bodyType.leadingTitle) · \(paint)")
  }

  private func stage(_ snapshot: GarageSnapshot, evaluations: [TaskEvaluation], readout: HeroReadout) -> some View {
    let paint = snapshot.info.paint ?? .signal
    return VStack(spacing: Spacing.s) {
      ZStack {
        Group {
          if let photo = model.photos.image(for: snapshot.vehicleID) {
            LiftedPhoto(image: photo).frame(maxHeight: 200)
          } else {
            PosterCar(bodyType: snapshot.info.bodyType, paint: paint, markers: Markers.states(for: evaluations))
          }
        }
        .id(snapshot.vehicleID)
        .transition(switchTransition)
        .padding(.horizontal, Spacing.s)
        .padding(.top, Spacing.xl)
        .padding(.bottom, Spacing.m)
      }
      .frame(maxWidth: .infinity)
      .frame(minHeight: typeSize.isAccessibilitySize ? 200 : 220)
      .background {
        RoundedRectangle(cornerRadius: Radius.immersive)
          .fill(LinearGradient(colors: [paint.color.opacity(0.22), Color.surface], startPoint: .top, endPoint: .bottom))
          .overlay {
            RoundedRectangle(cornerRadius: Radius.immersive).strokeBorder(.hairline.opacity(0.3), lineWidth: 1)
          }
      }
      .offset(x: dragOffset)
      .accessibilityElement(children: .ignore)
      .accessibilityLabel(Text("\(snapshot.info.name), \(snapshot.info.bodyType.title). Next: \(readout.spoken)"))
      .accessibilityCustomContent("Components", Markers.spoken(for: evaluations))
      .accessibilityActions {
        if model.snapshots.count > 1 {
          Button("Next vehicle") { switchVehicle(1) }
          Button("Previous vehicle") { switchVehicle(-1) }
        }
        Button("Update odometer") { sheet = .odometer(snapshot.vehicleID) }
        Button("Add service") { sheet = .service(snapshot.vehicleID, preselected: nil) }
        if CarModels.has(snapshot.info.bodyType) {
          Button("View in 3D") { sheet = .showroom(snapshot) }
        }
      }
      .overlay(alignment: .topTrailing) { showroomButton(snapshot) }
      .accessibilityIdentifier("hero.drawing")
      .contentShape(.rect)
      .simultaneousGesture(swipe)

      if model.snapshots.count > 1 {
        PageDots(count: model.snapshots.count, current: model.selectedIndex)
      }
    }
  }

  @ViewBuilder
  private func showroomButton(_ snapshot: GarageSnapshot) -> some View {
    if CarModels.has(snapshot.info.bodyType) {
      Button {
        sheet = .showroom(snapshot)
      } label: {
        Label("3D", systemImage: "rotate.3d")
          .font(.footnote.weight(.semibold))
          .padding(.horizontal, Spacing.s)
          .frame(minHeight: Touch.minimum)
      }
      .buttonStyle(.glass)
      .tint(.ink)
      .padding(Spacing.s)
      .accessibilityHidden(true)
      .accessibilityIdentifier("hero.showroom")
    }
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
    return withAnimation(MotionToken.micro.animation(reduceMotion: reducesMotion)) {
      model.selectNeighbour(step)
    }
  }

  private var selection: Binding<UUID> {
    Binding {
      model.selected?.vehicleID ?? UUID()
    } set: { id in
      let target = model.snapshots.firstIndex { $0.vehicleID == id } ?? 0
      switchDirection = target > model.selectedIndex ? 1 : -1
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
      Button("Add task", systemImage: "checklist") {
        sheet = .addTask(snapshot)
      }
      .accessibilityIdentifier("quickAdd.task")
    } label: {
      Image(systemName: "plus")
        .font(.title2.weight(.semibold))
        .foregroundStyle(.onAccent)
        .frame(width: Touch.minimum + 8, height: Touch.minimum + 8)
    }
    .buttonStyle(.glassProminent)
    .buttonBorderShape(.circle)
    .tint(.accentFill)
    .padding(.trailing, Spacing.inset)
    .padding(.bottom, Spacing.xs)
    .accessibilityLabel("Quick add")
    .accessibilityIdentifier("quickAdd")
  }

  // MARK: Up next

  @ViewBuilder
  private func upNext(_ snapshot: GarageSnapshot, evaluations: [TaskEvaluation], readout: HeroReadout) -> some View {
    let next = Array(evaluations.filter { $0.isEligibleForHero && $0.id != readout.taskID }.prefix(3))
    let waiting = evaluations.count { $0.status == .unknown }
    if evaluations.isEmpty {
      Card {
        VStack(alignment: .leading, spacing: Spacing.s) {
          Text("No maintenance tasks yet").font(.headline).foregroundStyle(.ink)
          Text("Add the jobs this vehicle needs, such as an oil change, and the garage counts down to each one.")
            .font(.subheadline)
            .foregroundStyle(.inkSecondary)
          Button("Add a task", systemImage: "plus") { sheet = .addTask(snapshot) }
            .font(.body.weight(.semibold))
            .tint(.accentText)
            .frame(minHeight: Touch.minimum)
        }
      }
    } else if !next.isEmpty || waiting > 0 {
      VStack(alignment: .leading, spacing: Spacing.xs) {
        SectionHeader("After that") {
          Button("All care", action: showCare).font(.subheadline.weight(.semibold)).tint(.accentText)
        }
        VStack(spacing: 0) {
          ForEach(next) { evaluation in
            NavigationLink {
              TaskDetailScreen(model: model, vehicleID: snapshot.vehicleID, taskID: evaluation.id)
            } label: {
              TaskRow(evaluation: evaluation)
            }
            .buttonStyle(.plain)
            if evaluation.id != next.last?.id || waiting > 0 { Divider() }
          }
          if waiting > 0 {
            Button(action: showCare) {
              Label {
                Text("\(waiting) tasks need a starting point").frame(maxWidth: .infinity, alignment: .leading)
              } icon: {
                Image(systemName: "questionmark.circle")
              }
              .font(.subheadline)
              .foregroundStyle(.inkSecondary)
              .frame(minHeight: Touch.minimum)
            }
            .buttonStyle(.plain)
          }
        }
        .padding(.horizontal, Spacing.m)
        .padding(.vertical, Spacing.xxs)
        .background(.surface, in: .rect(cornerRadius: Radius.standard))
      }
    }
  }

  // MARK: Facts and logbook

  private func facts(_ snapshot: GarageSnapshot, evaluations: [TaskEvaluation]) -> some View {
    let accessible = typeSize.isAccessibilitySize
    let layout =
      accessible
      ? AnyLayout(VStackLayout(alignment: .leading, spacing: Spacing.m))
      : AnyLayout(HStackLayout(alignment: .top, spacing: Spacing.m))
    let reading = snapshot.latestReading
    let last = snapshot.recentServices.first
    let tracked = evaluations.count { $0.status != .notApplicable }
    return Card {
      layout {
        fact(
          "Odometer", value: reading.map { Format.distance($0.value) },
          detail: reading.map { Format.day(CalendarDay($0.takenAt, in: .current)) })
        if !accessible { Divider() }
        fact("Last service", value: last.map { Format.day($0.day) }, detail: last?.title)
        if !accessible { Divider() }
        fact("Tracking", value: Format.number(Decimal(tracked)), detail: String(localized: "tasks"))
      }
    }
  }

  private func fact(_ title: LocalizedStringResource, value: String?, detail: String?) -> some View {
    VStack(alignment: .leading, spacing: Spacing.xxs) {
      Text(title).eyebrowStyle().foregroundStyle(.inkSecondary)
      Text(value ?? String(localized: "Not recorded"))
        .font(.title3.weight(.semibold).monospacedDigit())
        .foregroundStyle(.ink)
        .minimumScaleFactor(0.7)
        .lineLimit(1)
      if let detail {
        Text(detail).font(.caption).foregroundStyle(.inkSecondary).lineLimit(2)
      }
    }
    .frame(maxWidth: .infinity, alignment: .leading)
    .accessibilityElement(children: .combine)
  }

  private func logbook(_ snapshot: GarageSnapshot) -> some View {
    VStack(alignment: .leading, spacing: Spacing.xs) {
      SectionHeader("Logbook") {
        NavigationLink("See all") { ServiceHistoryScreen(model: model, vehicleID: snapshot.vehicleID) }
          .font(.subheadline.weight(.semibold))
          .tint(.accentText)
          .accessibilityIdentifier("logbook.all")
      }
      if snapshot.recentServices.isEmpty {
        Text("No services recorded yet. Saved services appear here with their stamp.")
          .font(.subheadline)
          .foregroundStyle(.inkSecondary)
          .padding(.vertical, Spacing.s)
      }
      ForEach(snapshot.recentServices) { record in
        NavigationLink {
          ServiceDetailScreen(model: model, vehicleID: snapshot.vehicleID, record: record)
        } label: {
          RecordRow(record: record)
        }
        .buttonStyle(.plain)
        if record.id != snapshot.recentServices.last?.id { Divider() }
      }
    }
  }
}

/// A bold section title with an optional action on the right.
struct SectionHeader<Trailing: View>: View {
  var title: LocalizedStringResource
  var trailing: Trailing

  init(_ title: LocalizedStringResource, @ViewBuilder trailing: () -> Trailing) {
    self.title = title
    self.trailing = trailing()
  }

  var body: some View {
    HStack(alignment: .firstTextBaseline) {
      Text(title)
        .font(.title3.weight(.bold).width(.expanded))
        .foregroundStyle(.ink)
        .accessibilityAddTraits(.isHeader)
      Spacer(minLength: Spacing.s)
      trailing
    }
  }
}

extension SectionHeader where Trailing == EmptyView {
  init(_ title: LocalizedStringResource) {
    self.init(title) { EmptyView() }
  }
}

/// Which vehicle is showing, when there is more than one. Decoration only: the picker and swipe do the work.
private struct PageDots: View {
  var count: Int
  var current: Int

  var body: some View {
    HStack(spacing: Spacing.xs) {
      ForEach(0..<count, id: \.self) { index in
        Capsule()
          .fill(index == current ? Color.ink : Color.hairline.opacity(0.4))
          .frame(width: index == current ? 18 : 6, height: 6)
      }
    }
    .frame(maxWidth: .infinity)
    .animation(MotionToken.micro.animation, value: current)
    .accessibilityHidden(true)
  }
}

/// The vehicle menu shared by every tab: pick a vehicle, add one, or edit the current one.
struct VehiclePicker: View {
  var model: GarageModel
  var selection: Binding<UUID>
  var identifier: String
  var add: () -> Void
  var edit: () -> Void

  var body: some View {
    Menu {
      Picker("Vehicle", selection: selection) {
        ForEach(model.snapshots) { vehicle in
          Text(vehicle.info.name).tag(vehicle.vehicleID)
        }
      }
      Divider()
      Button("Add vehicle", systemImage: "plus", action: add)
      Button("Edit vehicle", systemImage: "pencil", action: edit)
    } label: {
      HStack(spacing: Spacing.xxs) {
        Text("Vehicles")
        Image(systemName: "chevron.up.chevron.down").imageScale(.small)
      }
    }
    .tint(.ink)  // orange on bar glass measures 3.9 to 1
    .accessibilityLabel(Text("Vehicle: \(model.selected?.info.name ?? "")"))
    .accessibilityIdentifier(identifier)
  }
}
