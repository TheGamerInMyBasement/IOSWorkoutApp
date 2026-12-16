import SwiftUI
import UIKit
import AudioToolbox
import UserNotifications
import ActivityKit

struct Saved: Codable {
    var profile: Profile?
    var logs: [SetLog] = []
    var done: [Date] = []
    var adj: [String: Int] = [:]
    var remindersOn = true
    var times: [Int] = [18 * 60]
    var streakSaver = true
    var restAlerts = true
    var bump = 1
    var startDate: Date?
    var custom: CustomWeek?
    var leverLevel = 0
    var hspuLevel = 0
    var mastered: [String] = []
    var activities: [ActivityEntry] = []
    var restNudge = false
    var theme: Theme = .blue
    var weights: [WeightEntry] = []
    var useLB = true
    var read: [String] = []
    var easeIn = true
    var goals: [DailyGoal] = []
    var weekly: WeeklyPlan?
    var customRepeat = false
    var tkd = false
    var tkdLevel = 0
    var tkdCount = 0
    var timers: [QuickTimer] = []
    init() {}
    init(from d: Decoder) throws {
        let c = try d.container(keyedBy: CodingKeys.self)
        profile = try c.decodeIfPresent(Profile.self, forKey: .profile)
        logs = try c.decodeIfPresent([SetLog].self, forKey: .logs) ?? []
        done = try c.decodeIfPresent([Date].self, forKey: .done) ?? []
        adj = try c.decodeIfPresent([String: Int].self, forKey: .adj) ?? [:]
        remindersOn = try c.decodeIfPresent(Bool.self, forKey: .remindersOn) ?? true
        times = try c.decodeIfPresent([Int].self, forKey: .times) ?? [18 * 60]
        streakSaver = try c.decodeIfPresent(Bool.self, forKey: .streakSaver) ?? true
        restAlerts = try c.decodeIfPresent(Bool.self, forKey: .restAlerts) ?? true
        bump = try c.decodeIfPresent(Int.self, forKey: .bump) ?? 1
        startDate = try c.decodeIfPresent(Date.self, forKey: .startDate)
        custom = try c.decodeIfPresent(CustomWeek.self, forKey: .custom)
        leverLevel = try c.decodeIfPresent(Int.self, forKey: .leverLevel) ?? 0
        hspuLevel = try c.decodeIfPresent(Int.self, forKey: .hspuLevel) ?? 0
        mastered = try c.decodeIfPresent([String].self, forKey: .mastered) ?? []
        activities = try c.decodeIfPresent([ActivityEntry].self, forKey: .activities) ?? []
        restNudge = try c.decodeIfPresent(Bool.self, forKey: .restNudge) ?? false
        theme = try c.decodeIfPresent(Theme.self, forKey: .theme) ?? .blue
        weights = try c.decodeIfPresent([WeightEntry].self, forKey: .weights) ?? []
        useLB = try c.decodeIfPresent(Bool.self, forKey: .useLB) ?? true
        read = try c.decodeIfPresent([String].self, forKey: .read) ?? []
        easeIn = try c.decodeIfPresent(Bool.self, forKey: .easeIn) ?? true
        goals = try c.decodeIfPresent([DailyGoal].self, forKey: .goals) ?? []
        weekly = try c.decodeIfPresent(WeeklyPlan.self, forKey: .weekly)
        customRepeat = try c.decodeIfPresent(Bool.self, forKey: .customRepeat) ?? false
        tkd = try c.decodeIfPresent(Bool.self, forKey: .tkd) ?? false
        tkdLevel = try c.decodeIfPresent(Int.self, forKey: .tkdLevel) ?? 0
        tkdCount = try c.decodeIfPresent(Int.self, forKey: .tkdCount) ?? 0
        timers = try c.decodeIfPresent([QuickTimer].self, forKey: .timers) ?? []
    }
}

final class Store: ObservableObject {
    @Published var s: Saved { didSet { persist(); Theme.current = s.theme } }
    init() {
        if let d = UserDefaults.standard.data(forKey: "rep.saved"), let v = try? JSONDecoder().decode(Saved.self, from: d) { s = v }
        else { s = Saved() }
        Theme.current = s.theme
    }
    func persist() {
        if let d = try? JSONEncoder().encode(s) { UserDefaults.standard.set(d, forKey: "rep.saved") }
    }

    var weeks: Int {
        // Only past weeks with a finished workout count, so time off never raises targets.
        guard let start = s.startDate else { return 0 }
        let cal = Calendar.current
        func week(_ d: Date) -> Date? { cal.dateInterval(of: .weekOfYear, for: d)?.start }
        var trained = Set(s.done.filter { $0 >= start }.compactMap(week))
        if let now = week(Date()) { trained.remove(now) }
        return trained.count
    }
    /// Fewer than 4 workouts in the last 3 weeks: new or coming back, so go lighter.
    var easing: Bool {
        let cutoff = Date().addingTimeInterval(-21 * 86400)
        return s.easeIn && s.done.filter { $0 > cutoff }.count < 4
    }
    func bonus(_ e: Exercise) -> Int {
        let b = min(weeks * s.bump, 20)
        return e.hold ? b * 2 : b
    }
    func rx(_ e: Exercise) -> PlanItem {
        let beg = (s.profile?.level ?? 1) == 1
        var v: Int
        if e.hold { v = beg ? (e.hard ? 15 : 25) : (e.hard ? 30 : 45) }
        else {
            v = beg ? (e.hard ? 6 : 10) : (e.hard ? 8 : 14)
            if e.muscle == .legs { v += 4 }
        }
        v += bonus(e) + (s.adj[e.name] ?? 0)
        if easing { v = v * 3 / 4 }
        v = max(e.hold ? 10 : 3, v)
        return PlanItem(ex: e, sets: easing ? 2 : (beg ? 3 : 4), target: v, rest: beg ? 45 : 60)
    }
    func nodePlan(_ n: SkillNode) -> Plan {
        func it(_ name: String, _ sets: Int, _ t: Int, _ rest: Int) -> PlanItem? {
            guard let e = Exercise.all.first(where: { $0.name == name }) else { return nil }
            return PlanItem(ex: e, sets: sets, target: max(e.hold ? 3 : 1, t + (s.adj[name] ?? 0)), rest: rest)
        }
        var items: [PlanItem] = []
        if ["Planche", "Handstand", "Levers", "Push"].contains(n.branch), let w = it("Wrist prep", 2, 30, 20) { items.append(w) }
        if let m = it(n.id, n.sets, n.target, 90) { items.append(m) }
        for p in n.after.prefix(2) {
            if let node = SkillTree.node(p), let x = it(p, 3, node.target, 60) { items.append(x) }
        }
        return Plan(type: .full, items: items, custom: true, title: n.id, sub: n.branch + " skill")
    }
    func skillPlan(_ kind: Int) -> Plan {
        func it(_ n: String, _ sets: Int, _ t: Int, _ rest: Int) -> PlanItem {
            let e = Exercise.all.first { $0.name == n }!
            return PlanItem(ex: e, sets: sets, target: max(3, t + (s.adj[n] ?? 0)), rest: rest)
        }
        if kind == 0 {
            let mains: [(String, Int)] = [("Frog stand", 10), ("Tuck elbow lever", 8), ("One-leg elbow lever", 6), ("Elbow lever", 5)]
            let m = mains[min(max(s.leverLevel, 0), 3)]
            let items = [it("Wrist prep", 2, 30, 20), it(m.0, 5, m.1, 90), it("Planche lean", 3, 15, 60), it("Hollow body hold", 3, 20, 45), it("Plank", 2, 30, 45)]
            return Plan(type: .full, items: items, custom: true, title: "Elbow lever", sub: m.0 + " focus")
        }
        let mains: [(String, Int, Int)] = [("Elevated pike push-ups", 4, 8), ("Wall handstand hold", 4, 20), ("Handstand push-up negatives", 5, 3), ("Wall handstand push-up", 5, 3)]
        let m = mains[min(max(s.hspuLevel, 0), 3)]
        let items = [it("Wrist prep", 2, 30, 20), it(m.0, m.1, m.2, 120), it("Pike push-ups", 3, 8, 60), it("Close grip push-up", 3, 8, 60), it("Hollow body hold", 3, 20, 45)]
        return Plan(type: .full, items: items, custom: true, title: "Handstand push-up", sub: m.0 + " focus")
    }

    func plan(for date: Date, force: Bool = false, shuffle: Int = 0, type forced: DayType? = nil) -> Plan? {
        guard let p = s.profile else { return nil }
        let cal = Calendar.current
        let wd = cal.component(.weekday, from: date) - 1
        if forced == nil, let cw = s.custom, date >= cw.start, s.customRepeat || date < cal.date(byAdding: .day, value: 7, to: cw.start)! {
            var its: [PlanItem] = []
            for ci in cw.days[wd] ?? [] {
                if let e = Exercise.all.first(where: { $0.name == ci.name }) {
                    its.append(PlanItem(ex: e, sets: ci.sets, target: ci.target, rest: p.level == 1 ? 45 : 60))
                }
            }
            if !its.isEmpty { return Plan(type: .full, items: its, custom: true, title: "Custom workout", sub: "Your plan for today") }
            if !force { return nil }
        }
        if forced == nil, let w = s.weekly {
            if let d = w.days[wd], !d.names.isEmpty {
                let its = d.names.compactMap { n -> PlanItem? in
                    guard let e = Exercise.all.first(where: { $0.name == n }) else { return nil }
                    var t = rx(e).target
                    if d.light { t = max(e.hold ? 10 : 3, t * 3 / 4) }
                    return PlanItem(ex: e, sets: d.light ? 2 : 3, target: t, rest: d.light ? 30 : (p.level == 1 ? 45 : 60))
                }
                if !its.isEmpty { return Plan(type: .full, items: its, custom: true, title: d.title, sub: d.sub) }
            }
            if !force { return nil }
        }
        let sched: [Int: [Int]] = [3: [1, 3, 5], 4: [1, 2, 4, 5], 5: [1, 2, 3, 4, 5], 6: [1, 2, 3, 4, 5, 6]]
        let days = sched[p.days] ?? [1, 3, 5]
        let idx = Int((cal.startOfDay(for: date).timeIntervalSinceReferenceDate / 86400).rounded())
        var type = DayType.full
        if let f = forced { type = f }
        else if days.contains(wd) {
            let c = p.goal.cycle
            type = c[((idx % c.count) + c.count) % c.count]
        } else if !force { return nil }
        var rng = Seeded(s: UInt64(bitPattern: Int64(idx &* 7 &+ 3 &+ shuffle &* 101)))
        var items: [PlanItem] = []
        for (m, n) in type.template {
            var pool = Exercise.all.filter { e in
                e.muscle == m && !Exercise.tkdNames.contains(e.name) && (e.gear == nil || p.gear.contains(e.gear!))
            }
            if type == .abs { pool = pool.filter { Exercise.absNames.contains($0.name) } }
            pool.shuffle(using: &rng)
            if p.level == 1 { pool.sort { !$0.hard && $1.hard } }
            for e in pool.prefix(n) { items.append(rx(e)) }
        }
        if items.isEmpty { items.append(rx(Exercise.all[0])) }
        if s.tkd { items += tkdBlock(idx) }
        return Plan(type: type, items: items)
    }

    func logSet(_ it: PlanItem, _ v: Int) {
        s.logs.append(SetLog(date: Date(), name: it.ex.name, value: v, target: it.target, hold: it.ex.hold))
    }
    func complete(_ items: [PlanItem], _ results: [String: [Int]]) {
        let light = easing
        s.done.append(Date())
        countTkd(items)
        for it in items where !light {
            if let r = results[it.ex.name], r.count == it.sets, r.allSatisfy({ $0 >= it.target }) {
                s.adj[it.ex.name] = (s.adj[it.ex.name] ?? 0) + (it.ex.hold ? (it.ex.muscle == .skill ? 1 : 5) : 1)
            }
        }
        Notifier.reschedule(self)
    }
    func rate(_ items: [PlanItem], _ d: Int) {
        for it in items {
            let step = it.ex.hold ? (it.ex.muscle == .skill ? 1 : 5) : 1
            if d != 0 { s.adj[it.ex.name] = (s.adj[it.ex.name] ?? 0) + d * step }
        }
    }
    func isDone(_ d: Date) -> Bool { s.done.contains { Calendar.current.isDate($0, inSameDayAs: d) } }
    var streak: Int {
        let cal = Calendar.current
        var d = cal.startOfDay(for: Date()), n = 0, first = true
        for _ in 0..<365 {
            if isDone(d) { n += 1 }
            else if first || plan(for: d) == nil { }
            else { break }
            first = false
            d = cal.date(byAdding: .day, value: -1, to: d)!
        }
        return n
    }
    var totalReps: Int { s.logs.filter { !$0.hold }.reduce(0) { $0 + $1.value } }
}

enum Haptics {
    static func tick() {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        AudioServicesPlaySystemSound(1104)
    }
    static func done() {
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        Chime.play(Chime.restData)
    }
}

enum Notifier {
    static let center = UNUserNotificationCenter.current()
    static func ask() { center.requestAuthorization(options: [.alert, .sound, .badge]) { _, _ in } }

    static func restOver(after secs: Double, next: String) {
        let c = UNMutableNotificationContent()
        c.title = "Rest is over"
        c.body = "Up next: \(next)"
        c.sound = .default
        center.add(UNNotificationRequest(identifier: "rest", content: c, trigger: UNTimeIntervalNotificationTrigger(timeInterval: max(1, secs), repeats: false)))
    }
    static func cancelRest() { center.removePendingNotificationRequests(withIdentifiers: ["rest"]) }
    static func status(_ done: @escaping (UNAuthorizationStatus) -> Void) {
        center.getNotificationSettings { s in DispatchQueue.main.async { done(s.authorizationStatus) } }
    }

    static func test(after secs: Double, _ done: @escaping (String) -> Void) {
        center.requestAuthorization(options: [.alert, .sound, .badge]) { granted, _ in
            guard granted else {
                DispatchQueue.main.async { done("Not allowed yet. Open iPhone Settings > Notifications > Rep and turn on Allow Notifications.") }
                return
            }
            let c = UNMutableNotificationContent()
            c.title = "Rep is working"
            c.body = "Notifications are on. Time to move."
            c.sound = .default
            let req = UNNotificationRequest(identifier: "test-\(Int(Date().timeIntervalSince1970))", content: c,
                                            trigger: UNTimeIntervalNotificationTrigger(timeInterval: secs, repeats: false))
            center.add(req) { err in
                DispatchQueue.main.async {
                    if let err = err { done("Could not schedule: \(err.localizedDescription)") }
                    else { done("Test scheduled for \(Int(secs)) seconds from now.") }
                }
            }
        }
    }

    static func diagnose(_ done: @escaping (String) -> Void) {
        center.getNotificationSettings { s in
            center.getPendingNotificationRequests { reqs in
                func on(_ x: UNNotificationSetting) -> String { x == .enabled ? "on" : (x == .disabled ? "OFF" : "n/a") }
                let perm: String
                switch s.authorizationStatus {
                case .authorized: perm = "allowed"
                case .denied: perm = "DENIED"
                case .notDetermined: perm = "not asked yet"
                case .provisional: perm = "provisional"
                case .ephemeral: perm = "ephemeral"
                @unknown default: perm = "unknown"
                }
                let text = "Permission: \(perm). Banners: \(on(s.alertSetting)). Lock screen: \(on(s.lockScreenSetting)). Sounds: \(on(s.soundSetting)). Reminders waiting: \(reqs.count)."
                DispatchQueue.main.async { done(text) }
            }
        }
    }

    static func add(id: String, day: Date, minutes: Int, title: String, body: String) {
        var dc = Calendar.current.dateComponents([.year, .month, .day], from: day)
        dc.hour = minutes / 60
        dc.minute = minutes % 60
        guard let fire = Calendar.current.date(from: dc), fire > Date() else { return }
        let c = UNMutableNotificationContent()
        c.title = title
        c.body = body
        c.sound = .default
        center.add(UNNotificationRequest(identifier: id, content: c, trigger: UNCalendarNotificationTrigger(dateMatching: dc, repeats: false)))
    }

    static func reschedule(_ store: Store) {
        center.removeAllPendingNotificationRequests()
        guard store.s.profile != nil, store.s.remindersOn else { return }
        let msgs = ["Your future self is watching. Let’s go.", "Small reps, big changes.", "Show up today. That’s the whole job.", "Ten minutes beats zero minutes.", "Strong is built on boring consistency."]
        let cal = Calendar.current
        let per = max(1, store.s.times.count + (store.s.streakSaver ? 1 : 0) + (store.s.goals.isEmpty ? 0 : 1))
        let horizon = min(14, max(2, 60 / per))
        for off in 0..<horizon {
            guard let day = cal.date(byAdding: .day, value: off, to: Date()) else { continue }
            if store.s.goals.contains(where: { store.total($0.name, on: day) < $0.target }) {
                add(id: "g\(off)", day: day, minutes: 20 * 60, title: "Daily goals", body: "You still have goals to hit today.")
            }
            guard let pl = store.plan(for: day) else {
                if store.s.restNudge, let m = store.s.times.first {
                    add(id: "n\(off)", day: day, minutes: m, title: "Rest day", body: "Stretch, drink water and sleep well. Your muscles grow today.")
                }
                continue
            }
            if store.isDone(day) { continue }
            for (k, m) in store.s.times.enumerated() {
                add(id: "r\(off)-\(k)", day: day, minutes: m, title: "\(pl.titleText) is up",
                    body: "\(pl.items.count) exercises, about \(pl.minutes) min. " + msgs[(off + k) % msgs.count])
            }
            if store.s.streakSaver {
                add(id: "s\(off)", day: day, minutes: 21 * 60, title: "Don’t break your streak", body: "You haven’t trained yet today. Even one quick set counts.")
            }
        }
    }
}

final class LiveManager {
    static let shared = LiveManager()
    private var activity: Activity<WorkoutAttributes>?
    func start(title: String, state: WorkoutAttributes.ContentState) {
        guard ActivityAuthorizationInfo().areActivitiesEnabled else { return }
        activity = try? Activity.request(attributes: WorkoutAttributes(title: title), content: ActivityContent(state: state, staleDate: nil), pushType: nil)
    }
    func update(_ state: WorkoutAttributes.ContentState) {
        guard let a = activity else { return }
        Task { await a.update(ActivityContent(state: state, staleDate: nil)) }
    }
    func end() {
        guard let a = activity else { return }
        activity = nil
        Task { await a.end(nil, dismissalPolicy: .immediate) }
    }
}

final class NotifDelegate: NSObject, UNUserNotificationCenterDelegate {
    static let shared = NotifDelegate()
    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification,
                                withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        if notification.request.identifier == "rest" { completionHandler([]) }
        else { completionHandler([.banner, .list, .sound]) }
    }
}
