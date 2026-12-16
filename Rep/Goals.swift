import SwiftUI
import UIKit

struct DailyGoal: Codable, Identifiable {
    var id = UUID()
    var name: String
    var target: Int
    var hold: Bool
}

struct QuickTimer: Codable, Identifiable {
    var id = UUID()
    var name: String
    var secs: Int
}

extension Store {
    func total(_ name: String, on day: Date = Date()) -> Int {
        s.logs.filter { $0.name == name && Calendar.current.isDate($0.date, inSameDayAs: day) }.reduce(0) { $0 + $1.value }
    }
    func goalStreak(_ g: DailyGoal) -> Int {
        var day = Date(), n = total(g.name) >= g.target ? 1 : 0
        for _ in 0..<365 {
            day = Calendar.current.date(byAdding: .day, value: -1, to: day)!
            if total(g.name, on: day) < g.target { break }
            n += 1
        }
        return n
    }
    func quickLog(_ name: String, _ v: Int, hold: Bool) {
        guard v > 0 else { return }
        s.logs.append(SetLog(date: Date(), name: name, value: v, target: v, hold: hold))
        Notifier.reschedule(self)
    }
}

enum GoalSheet: Identifiable {
    case newGoal, newTimer, log(String, Bool), run(QuickTimer)
    var id: String {
        switch self {
        case .newGoal: return "goal"
        case .newTimer: return "timer"
        case .log(let n, _): return "log" + n
        case .run(let t): return "run" + t.id.uuidString
        }
    }
}

struct GoalsCard: View {
    @EnvironmentObject var store: Store
    @State var sheet: GoalSheet?

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            header("Daily goals") { sheet = .newGoal }
            if store.s.goals.isEmpty { Text("Add one, like a 60s plank or 100 push-ups.").font(.footnote).foregroundColor(.mut) }
            ForEach(store.s.goals) { g in row(g) }
            header("My timers") { sheet = .newTimer }
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(store.s.timers) { t in
                        Button { sheet = .run(t) } label: { Label("\(t.name) \(t.secs)s", systemImage: "timer") }
                            .buttonStyle(.bordered)
                            .contextMenu { Button("Delete", role: .destructive) { store.s.timers.removeAll { $0.id == t.id } } }
                    }
                    if store.s.timers.isEmpty { Text("Save timers here for one-tap starts.").font(.footnote).foregroundColor(.mut) }
                }
            }
        }
        .sheet(item: $sheet) { s in
            switch s {
            case .newGoal: NewItem(isTimer: false)
            case .newTimer: NewItem(isTimer: true)
            case .log(let n, let h): QuickLog(name: n, hold: h)
            case .run(let t): TimerRun(timer: t)
            }
        }
    }

    func header(_ t: String, _ add: @escaping () -> Void) -> some View {
        HStack {
            Text(t).font(.headline)
            Spacer()
            Button(action: add) { Label("Add", systemImage: "plus") }.font(.subheadline)
        }
    }

    func row(_ g: DailyGoal) -> some View {
        let done = store.total(g.name), unit = g.hold ? "s" : ""
        return HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(g.name).font(.system(size: 16, weight: .semibold))
                ProgressView(value: Double(min(done, g.target)), total: Double(g.target))
                Text("\(done)\(unit) of \(g.target)\(unit) · \(store.goalStreak(g)) day streak").font(.caption).foregroundColor(.mut)
            }
            if g.hold {
                Button { sheet = .run(QuickTimer(name: g.name, secs: done < g.target ? g.target - done : g.target)) } label: {
                    Image(systemName: "play.circle.fill").font(.title)
                }
            }
            Button { sheet = .log(g.name, g.hold) } label: { Image(systemName: "plus.circle.fill").font(.title) }
        }
        .padding(13).background(Color.card, in: RoundedRectangle(cornerRadius: 18))
        .contextMenu { Button("Delete goal", role: .destructive) { store.s.goals.removeAll { $0.id == g.id } } }
    }
}

struct NewItem: View {
    let isTimer: Bool
    @EnvironmentObject var store: Store
    @Environment(\.dismiss) var dismiss
    @State var ex: Exercise?
    @State var amount = ""

    var seconds: Bool { isTimer || (ex?.hold ?? false) }

    var body: some View {
        NavigationStack {
            Form {
                NavigationLink(ex?.name ?? "Pick an exercise") {
                    ExercisePicker { e in ex = e; amount = e.hold || isTimer ? "60" : "50" }
                }
                HStack {
                    Text(seconds ? "Seconds" : "Reps per day")
                    TextField("Amount", text: $amount).keyboardType(.numberPad).multilineTextAlignment(.trailing)
                }
                Button("Save") {
                    guard let e = ex, let n = Int(amount), n > 0 else { return }
                    if isTimer { store.s.timers.append(QuickTimer(name: e.name, secs: n)) }
                    else { store.s.goals.append(DailyGoal(name: e.name, target: n, hold: e.hold)) }
                    Notifier.reschedule(store)
                    dismiss()
                }.disabled(ex == nil || (Int(amount) ?? 0) <= 0)
            }
            .navigationTitle(isTimer ? "New timer" : "New daily goal")
        }
    }
}

struct QuickLog: View {
    let name: String
    let hold: Bool
    @EnvironmentObject var store: Store
    @Environment(\.dismiss) var dismiss
    @State var amount = ""

    var body: some View {
        NavigationStack {
            Form {
                TextField(hold ? "Seconds" : "Reps", text: $amount).keyboardType(.numberPad).font(.largeTitle)
                HStack {
                    ForEach([5, 10, 25, 100], id: \.self) { n in
                        Button("+\(n)") { amount = String((Int(amount) ?? 0) + n) }.buttonStyle(.bordered)
                    }
                }
                Button("Log it") {
                    store.quickLog(name, min(Int(amount) ?? 0, 10000), hold: hold)
                    dismiss()
                }.disabled((Int(amount) ?? 0) <= 0)
            }
            .navigationTitle(name)
        }
    }
}

struct TimerRun: View {
    let timer: QuickTimer
    @EnvironmentObject var store: Store
    @Environment(\.dismiss) var dismiss
    @State var start = Date().addingTimeInterval(5) // 5s to get into position
    @State var now = Date()
    @State var finished = false
    let clock = Timer.publish(every: 0.2, on: .main, in: .common).autoconnect()

    var elapsed: Double { now.timeIntervalSince(start) }
    var left: Int { Int(ceil(elapsed < 0 ? -elapsed : max(0, Double(timer.secs) - elapsed))) }

    var body: some View {
        VStack(spacing: 24) {
            Text(timer.name).font(.title.bold())
            Text(finished ? "Done!" : (elapsed < 0 ? "Get ready" : "Go")).foregroundColor(.mut)
            Text("\(left)").font(.system(size: 110, weight: .heavy, design: .rounded)).monospacedDigit()
            Button(finished ? "Close" : "Stop and save") {
                if !finished { save(Int(max(0, elapsed))) }
                dismiss()
            }.buttonStyle(.borderedProminent)
            if !finished { Button("Cancel", role: .destructive) { dismiss() } }
        }
        .interactiveDismissDisabled(!finished)
        .onAppear { UIApplication.shared.isIdleTimerDisabled = true }
        .onDisappear { UIApplication.shared.isIdleTimerDisabled = false }
        .onReceive(clock) { t in
            now = t
            if !finished && elapsed >= Double(timer.secs) {
                finished = true
                save(timer.secs)
                Chime.play(Chime.finishData)
            }
        }
    }

    func save(_ secs: Int) { store.quickLog(timer.name, secs, hold: true) }
}

extension Preset {
    /// Short sessions for busy days. Rests are 15s so each fits its time.
    static let short: [Preset] = [
        Preset(name: "3-minute blast", sub: "Push, legs, core. Done fast.", tag: "Short",
               items: [("Push-ups", 2, 8), ("Squat", 2, 10), ("Plank", 1, 20)]),
        Preset(name: "5-minute reset", sub: "A quick full-body round", tag: "Short",
               items: [("Push-ups", 2, 10), ("Squat", 2, 12), ("Plank", 2, 25), ("Dead bug", 1, 10)]),
        Preset(name: "10-minute circuit", sub: "Front, back and core", tag: "Short",
               items: [("Push-ups", 3, 10), ("Squat", 3, 12), ("Plank", 3, 30), ("Reverse crunch", 3, 12), ("Prone Y raise", 1, 10)]),
    ]

    func fastPlan(_ store: Store) -> Plan {
        let base = plan(store)
        let items = base.items.map { PlanItem(ex: $0.ex, sets: $0.sets, target: store.easing ? max($0.ex.hold ? 10 : 3, $0.target * 3 / 4) : $0.target, rest: 15) }
        return Plan(type: .full, items: items, custom: true, title: name, sub: sub)
    }
}

struct ShortCard: View {
    @EnvironmentObject var store: Store
    @State var current: Plan?

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Short on time").font(.headline)
            HStack(spacing: 10) {
                ForEach(Preset.short) { p in
                    let plan = p.fastPlan(store)
                    Button { current = plan } label: {
                        VStack(spacing: 2) {
                            Text("\(plan.minutes)").font(.system(size: 30, weight: .heavy, design: .rounded))
                            Text("min").font(.caption).foregroundColor(.mut)
                        }
                        .frame(maxWidth: .infinity).padding(.vertical, 12)
                        .background(Color.card, in: RoundedRectangle(cornerRadius: 18))
                    }
                }
            }
        }
        .fullScreenCover(item: $current) { c in
            WorkoutView(plan: c, store: store, close: { current = nil })
        }
    }
}

struct WeeklyDay: Codable { var title: String; var sub: String; var light: Bool; var names: [String] }
struct WeeklyPlan: Codable { var days: [Int: WeeklyDay] }

extension Store {
    /// Repeating week: Mon push, Tue cardio + mobility, Wed pull, Thu cardio + legs technique, Fri legs + core, Sat/Sun rest.
    func loadSplit() {
        let gear = s.profile?.gear ?? []
        func pick(_ opts: [String]) -> String? {
            opts.first { n in Exercise.all.first { $0.name == n }.map { $0.gear == nil || gear.contains($0.gear!) } ?? false }
        }
        func day(_ t: String, _ sub: String, _ light: Bool, _ slots: [[String]]) -> WeeklyDay {
            var names: [String] = []
            for o in slots { if let n = pick(o), !names.contains(n) { names.append(n) } }
            return WeeklyDay(title: t, sub: sub, light: light, names: names)
        }
        s.weekly = WeeklyPlan(days: [
            1: day("Push", "Moderate · chest, shoulders, triceps", false,
                   [["Push-ups"], ["Pike push-ups"], ["Close grip push-up"], ["Bench dips (chair)", "Tricep push-ups"], ["Wide push-ups"]]),
            2: day("Cardio + mobility", "Light · add a 20 minute walk or jog", true,
                   [["Mountain climbers"], ["Jump squat"], ["Reverse snow angel"], ["Superman hold"], ["Wrist prep"], ["Glute bridge"]]),
            3: day("Pull", "Moderate · back, biceps, grip", false,
                   [["Chin-up", "Australian row", "Prone Y raise"], ["Australian row (underhand)", "Australian row", "Reverse snow angel"], ["Dead hang", "Superman hold"], ["Chin-up hold", "Bodyweight curl (table edge)", "Arch body hold"], ["Prone Y raise"]]),
            4: day("Cardio + legs technique", "Light · add a 20 minute walk or jog", true,
                   [["Squat"], ["Reverse lunge"], ["Cossack squat"], ["Tuck jump"], ["Calf raises"], ["Glute bridge march"]]),
            5: day("Legs + core", "Moderate · legs and abs", false,
                   [["Squat"], ["Lunge"], ["Glute bridge"], ["Calf raises"], ["Plank"], ["Leg raises"], ["Dead bug"]]),
        ])
        Notifier.reschedule(self)
    }
}

extension Store {
    static let kinds = ["Push", "Pull", "Legs + core", "Cardio + mobility", "Full body"]

    /// A starting list for a day, chosen to match your gear. Edit it afterwards.
    func templateItems(_ kind: String) -> [CustomItem] {
        let gear = s.profile?.gear ?? []
        let slots: [[String]]
        switch kind {
        case "Push": slots = [["Push-ups"], ["Pike push-ups"], ["Close grip push-up"], ["Bench dips (chair)", "Tricep push-ups"], ["Wide push-ups"]]
        case "Pull": slots = [["Chin-up", "Australian row", "Prone Y raise"], ["Australian row (underhand)", "Australian row", "Reverse snow angel"], ["Dead hang", "Superman hold"], ["Chin-up hold", "Bodyweight curl (table edge)", "Arch body hold"]]
        case "Legs + core": slots = [["Squat"], ["Lunge"], ["Glute bridge"], ["Calf raises"], ["Plank"], ["Leg raises"], ["Dead bug"]]
        case "Cardio + mobility": slots = [["Mountain climbers"], ["Jump squat"], ["Reverse snow angel"], ["Superman hold"], ["Wrist prep"], ["Glute bridge"]]
        default: slots = [["Push-ups"], ["Squat"], ["Australian row", "Prone Y raise"], ["Plank"], ["Glute bridge"]]
        }
        let light = kind == "Cardio + mobility"
        var out: [CustomItem] = []
        for o in slots {
            guard let e = o.compactMap({ n in Exercise.all.first { $0.name == n } }).first(where: { $0.gear == nil || gear.contains($0.gear!) }),
                  !out.contains(where: { $0.name == e.name }) else { continue }
            let t = rx(e).target
            out.append(CustomItem(name: e.name, sets: light ? 2 : 3, target: light ? max(e.hold ? 10 : 3, t * 3 / 4) : t))
        }
        return out
    }
}
