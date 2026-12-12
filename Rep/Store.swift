import SwiftUI
import UIKit
import AudioToolbox
import UserNotifications
import ActivityKit

struct Saved: Codable {
    var profile: Profile?
    var logs: [SetLog] = []
    var done: [Date] = []
    var prog: [String: Int] = [:]
    var remindersOn = true
    var times: [Int] = [18 * 60]
    var streakSaver = true
    var restAlerts = true
}

final class Store: ObservableObject {
    @Published var s: Saved { didSet { persist() } }
    init() {
        if let d = UserDefaults.standard.data(forKey: "rep.saved"), let v = try? JSONDecoder().decode(Saved.self, from: d) { s = v }
        else { s = Saved() }
    }
    func persist() {
        if let d = try? JSONEncoder().encode(s) { UserDefaults.standard.set(d, forKey: "rep.saved") }
    }

    func rx(_ e: Exercise) -> PlanItem {
        let beg = (s.profile?.level ?? 1) == 1
        var v: Int
        if e.hold { v = beg ? (e.hard ? 15 : 25) : (e.hard ? 30 : 45) }
        else {
            v = beg ? (e.hard ? 6 : 10) : (e.hard ? 8 : 14)
            if e.muscle == .legs { v += 4 }
        }
        if let pr = s.prog[e.name] { v = max(e.hold ? 10 : 3, pr) }
        return PlanItem(ex: e, sets: beg ? 3 : 4, target: v, rest: beg ? 45 : 60)
    }

    func plan(for date: Date, force: Bool = false, shuffle: Int = 0) -> Plan? {
        guard let p = s.profile else { return nil }
        let cal = Calendar.current
        let wd = cal.component(.weekday, from: date) - 1
        let sched: [Int: [Int]] = [3: [1, 3, 5], 4: [1, 2, 4, 5], 5: [1, 2, 3, 4, 5], 6: [1, 2, 3, 4, 5, 6]]
        let days = sched[p.days] ?? [1, 3, 5]
        let idx = Int((cal.startOfDay(for: date).timeIntervalSinceReferenceDate / 86400).rounded())
        var type = DayType.full
        if days.contains(wd) {
            let c = p.goal.cycle
            type = c[((idx % c.count) + c.count) % c.count]
        } else if !force { return nil }
        var rng = Seeded(s: UInt64(bitPattern: Int64(idx &* 7 &+ 3 &+ shuffle &* 101)))
        var items: [PlanItem] = []
        for (m, n) in type.template {
            var pool = Exercise.all.filter { e in
                e.muscle == m && (e.gear == nil || p.gear.contains(e.gear!))
            }
            pool.shuffle(using: &rng)
            if p.level == 1 { pool.sort { !$0.hard && $1.hard } }
            for e in pool.prefix(n) { items.append(rx(e)) }
        }
        if items.isEmpty { items.append(rx(Exercise.all[0])) }
        return Plan(type: type, items: items)
    }

    func logSet(_ it: PlanItem, _ v: Int) {
        s.logs.append(SetLog(date: Date(), name: it.ex.name, value: v, target: it.target, hold: it.ex.hold))
    }
    func complete(_ items: [PlanItem], _ results: [String: [Int]]) {
        s.done.append(Date())
        for it in items {
            if let r = results[it.ex.name], r.count == it.sets, r.allSatisfy({ $0 >= it.target }) {
                s.prog[it.ex.name] = it.target + (it.ex.hold ? 5 : 1)
            }
        }
        Notifier.reschedule(self)
    }
    func rate(_ items: [PlanItem], _ d: Int) {
        for it in items {
            let step = it.ex.hold ? 5 : 1
            if d > 0 { s.prog[it.ex.name] = (s.prog[it.ex.name] ?? it.target) + step }
            else if d < 0 { s.prog[it.ex.name] = max(it.ex.hold ? 10 : 3, it.target - step) }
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
        AudioServicesPlaySystemSound(1057)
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

    static func test() {
        let c = UNMutableNotificationContent()
        c.title = "Rep is working"
        c.body = "Notifications are on. Time to move."
        c.sound = .default
        center.add(UNNotificationRequest(identifier: "test", content: c, trigger: UNTimeIntervalNotificationTrigger(timeInterval: 3, repeats: false)))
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
        for off in 0..<14 {
            guard let day = cal.date(byAdding: .day, value: off, to: Date()),
                  let pl = store.plan(for: day) else { continue }
            if store.isDone(day) { continue }
            for (k, m) in store.s.times.enumerated() {
                add(id: "r\(off)-\(k)", day: day, minutes: m, title: "\(pl.type.title) is up",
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
