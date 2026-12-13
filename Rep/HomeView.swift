import SwiftUI
import Charts

struct HomeView: View {
    @EnvironmentObject var store: Store
    @State var force = false
    @State var shuffle = 0
    @State var running = false
    @State var tut: Exercise?
    @State var pick: DayType?

    var plan: Plan? { store.plan(for: Date(), force: force, shuffle: shuffle, type: pick) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text(Date.now.formatted(.dateTime.weekday(.wide).month().day())).foregroundColor(.mut)
                Text("Today").font(.system(size: 38, weight: .heavy, design: .rounded))
                WeekStrip()
                chipRow
                if let p = plan { workoutCard(p) } else { restCard }
                HStack(spacing: 10) {
                    stat("\(store.streak)", "day streak")
                    stat("\(store.s.done.count)", "workouts")
                    stat("\(store.totalReps)", "total reps")
                }
            }
            .padding(18)
        }
        .background(Color.bg.ignoresSafeArea())
        .fullScreenCover(isPresented: $running) {
            if let p = plan { WorkoutView(plan: p, store: store, close: { running = false }) }
        }
        .sheet(item: $tut) { ex in TutorialSheet(ex: ex) }
    }

    var chipRow: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                chipBtn("My plan", pick == nil) { pick = nil; shuffle = 0 }
                ForEach([DayType.full, .upper, .push, .pull, .legs, .core, .abs, .arms], id: \.self) { t in
                    chipBtn(t.title, pick == t) { pick = t; shuffle = 0 }
                }
            }
        }
    }

    func chipBtn(_ t: String, _ on: Bool, _ a: @escaping () -> Void) -> some View {
        Button(action: a) {
            Text(t).font(.subheadline.weight(.semibold)).padding(.horizontal, 14).padding(.vertical, 9)
                .background(on ? Color.ac : Color.card, in: Capsule())
                .foregroundColor(on ? Color.bg : Color.white)
        }
    }

    func stat(_ v: String, _ l: String) -> some View {
        VStack { Text(v).font(.title2.bold()); Text(l).font(.caption).foregroundColor(.mut) }
            .frame(maxWidth: .infinity).padding(14).background(Color.card, in: RoundedRectangle(cornerRadius: 16))
    }

    var restCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Rest day").font(.system(size: 36, weight: .heavy, design: .rounded))
            Text("Muscles and tendons grow while you recover. Sleep well, eat enough protein, and stretch a little.").opacity(0.8)
            Button { force = true } label: {
                Text("Train anyway").font(.headline).frame(maxWidth: .infinity).padding(16)
                    .background(Color.card2, in: RoundedRectangle(cornerRadius: 16))
            }
        }
        .padding(22).frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.card, in: RoundedRectangle(cornerRadius: 28))
    }

    func pill(_ t: String) -> some View {
        Text(t).font(.footnote.weight(.bold)).padding(.horizontal, 12).padding(.vertical, 6).background(Color.white.opacity(0.18), in: Capsule())
    }

    func workoutCard(_ p: Plan) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 8) {
                Text(p.subText).font(.subheadline).opacity(0.85)
                Text(p.titleText).font(.system(size: 40, weight: .heavy, design: .rounded))
                HStack { pill("\(p.minutes) min"); pill("\(p.items.count) exercises"); if store.isDone(Date()) { pill("Done today") } }
                Button { running = true } label: {
                    Text(store.isDone(Date()) ? "Train again" : "Start workout").font(.system(size: 18, weight: .heavy))
                        .frame(maxWidth: .infinity).padding(16)
                        .background(Color.white, in: RoundedRectangle(cornerRadius: 18))
                        .foregroundColor(Color(hex: 0x2B2470))
                }.padding(.top, 8)
            }
            .padding(22).foregroundColor(.white)
            .background(LinearGradient(colors: [Color(hex: 0x6A7BFF), Color(hex: 0x8A5CFF), Color(hex: 0xC25CFF)], startPoint: .topLeading, endPoint: .bottomTrailing), in: RoundedRectangle(cornerRadius: 28))
            HStack {
                Text("Today’s exercises").font(.headline)
                Spacer()
                Button { shuffle += 1 } label: { Label("Shuffle", systemImage: "shuffle") }.font(.subheadline)
            }
            ForEach(p.items) { it in
                HStack(spacing: 12) {
                    RoundedRectangle(cornerRadius: 4).fill(it.ex.muscle.color).frame(width: 7, height: 42)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(it.ex.name).font(.system(size: 16, weight: .semibold))
                        Text(it.ex.cue).font(.caption).foregroundColor(.mut)
                    }
                    Spacer()
                    Text(it.ex.hold ? "\(it.sets) × \(it.target)s" : "\(it.sets) × \(it.target)")
                        .font(.footnote.weight(.bold)).padding(.horizontal, 11).padding(.vertical, 6)
                        .background(Color.card2, in: Capsule())
                }
                .padding(13).background(Color.card, in: RoundedRectangle(cornerRadius: 18))
                .onTapGesture { tut = it.ex }
            }
        }
    }
}

struct WeekStrip: View {
    @EnvironmentObject var store: Store
    var body: some View {
        HStack(spacing: 6) {
            ForEach(0..<7, id: \.self) { i in
                let d = Calendar.current.date(byAdding: .day, value: i, to: Date())!
                let pl = store.plan(for: d)
                VStack(spacing: 3) {
                    Text(d.formatted(.dateTime.weekday(.narrow))).font(.caption2).foregroundColor(.mut)
                    Text(pl.map { $0.custom ? "CU" : $0.type.short } ?? "–").font(.footnote.bold())
                    Image(systemName: store.isDone(d) ? "checkmark.circle.fill" : "circle").font(.caption2)
                        .foregroundColor(store.isDone(d) ? Color.ac : Color.card2)
                }
                .frame(maxWidth: .infinity).padding(.vertical, 9)
                .background(Color.card, in: RoundedRectangle(cornerRadius: 14))
                .overlay(RoundedRectangle(cornerRadius: 14).stroke(i == 0 ? Color.ac : Color.clear, lineWidth: 2))
            }
        }
    }
}

struct Vol: Identifiable { let day: Date; let reps: Int; var id: Date { day } }

struct ProgressTab: View {
    @EnvironmentObject var store: Store
    var vols: [Vol] {
        let cal = Calendar.current
        return (0..<14).reversed().map { off in
            let d = cal.startOfDay(for: cal.date(byAdding: .day, value: -off, to: Date())!)
            let r = store.s.logs.filter { !$0.hold && cal.isDate($0.date, inSameDayAs: d) }.reduce(0) { $0 + $1.value }
            return Vol(day: d, reps: r)
        }
    }
    var prs: [(key: String, value: Int)] {
        var best: [String: Int] = [:]
        for l in store.s.logs { best[l.name] = max(best[l.name] ?? 0, l.value) }
        return best.sorted { $0.value > $1.value }
    }
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text("Progress").font(.system(size: 38, weight: .heavy, design: .rounded))
                VStack(alignment: .leading) {
                    Text("Reps per day, last 14 days").font(.headline)
                    Chart(vols) { v in
                        BarMark(x: .value("Day", v.day, unit: .day), y: .value("Reps", v.reps)).foregroundStyle(Color.ac).cornerRadius(4)
                    }.frame(height: 180)
                }
                .padding(16).background(Color.card, in: RoundedRectangle(cornerRadius: 20))
                ActivityCard()
                Text("Personal bests").font(.headline)
                if prs.isEmpty { Text("Finish a set and your bests show up here.").foregroundColor(.mut) }
                ForEach(Array(prs.prefix(10).enumerated()), id: \.offset) { _, pr in
                    HStack { Text(pr.key); Spacer(); Text("\(pr.value)").bold() }
                        .padding(14).background(Color.card, in: RoundedRectangle(cornerRadius: 14))
                }
                Text("Recent sets").font(.headline).padding(.top, 6)
                ForEach(store.s.logs.suffix(12).reversed()) { l in
                    HStack {
                        Text(l.name).font(.subheadline); Spacer()
                        Text("\(l.value)\(l.hold ? "s" : "") / \(l.target)").font(.subheadline).foregroundColor(l.value >= l.target ? Color.ac : Color.mut)
                    }
                    .padding(12).background(Color.card, in: RoundedRectangle(cornerRadius: 12))
                }
            }.padding(18)
        }
        .background(Color.bg.ignoresSafeArea())
    }
}

struct SettingsView: View {
    @EnvironmentObject var store: Store
    func timeBinding(_ k: Int) -> Binding<Date> {
        Binding(
            get: {
                let m = k < store.s.times.count ? store.s.times[k] : 1080
                return Calendar.current.date(bySettingHour: m / 60, minute: m % 60, second: 0, of: Date()) ?? Date()
            },
            set: { d in
                let c = Calendar.current.dateComponents([.hour, .minute], from: d)
                if k < store.s.times.count { store.s.times[k] = (c.hour ?? 18) * 60 + (c.minute ?? 0) }
            })
    }
    var body: some View {
        NavigationStack {
            Form {
                Section("Plan") {
                    PlanForm(p: Binding(get: { store.s.profile ?? Profile() }, set: { store.s.profile = $0 }))
                }
                Section("Reminders") {
                    Toggle("Workout reminders", isOn: $store.s.remindersOn)
                    if store.s.remindersOn {
                        ForEach(store.s.times.indices, id: \.self) { k in
                            DatePicker("Reminder \(k + 1)", selection: timeBinding(k), displayedComponents: .hourAndMinute)
                        }
                        .onDelete { store.s.times.remove(atOffsets: $0) }
                        if store.s.times.count < 3 { Button("Add a reminder") { store.s.times.append(12 * 60) } }
                        Toggle("Streak saver at 9 PM", isOn: $store.s.streakSaver)
                    }
                }
                Section("Progression") {
                    Stepper("Add \(store.s.bump) rep\(store.s.bump == 1 ? "" : "s") every week", value: $store.s.bump, in: 0...3)
                    Text("Holds go up 2 seconds per step. You are in week \(store.weeks + 1).").font(.footnote).foregroundColor(.mut)
                    Button("Restart the week counter") { store.s.startDate = Date() }
                }
                Section("Custom week") {
                    NavigationLink("Build a custom week") { CustomWeekView() }
                }
                Section("During workouts") {
                    Toggle("Alert when rest is over", isOn: $store.s.restAlerts)
                }
                Section {
                    Button("Send a test notification") { Notifier.ask(); Notifier.test() }
                }
            }
            .navigationTitle("Settings")
            .scrollContentBackground(.hidden)
            .background(Color.bg.ignoresSafeArea())
        }
        .onChange(of: store.s.times) { _ in Notifier.reschedule(store) }
        .onChange(of: store.s.remindersOn) { _ in Notifier.reschedule(store) }
        .onChange(of: store.s.streakSaver) { _ in Notifier.reschedule(store) }
        .onChange(of: store.s.profile) { _ in Notifier.reschedule(store) }
    }
}
