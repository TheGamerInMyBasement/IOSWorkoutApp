import SwiftUI
import UIKit

final class Session: ObservableObject {
    enum Phase { case ready, work, rest, log, done }
    let plan: Plan
    let store: Store
    @Published var i = 0
    @Published var set = 0
    @Published var phase = Phase.ready
    @Published var remaining = 0.0
    @Published var lv = 0
    var total = 1.0
    var end = Date()
    var results: [String: [Int]] = [:]
    var timer: Timer?
    var lastTick = 0
    var items: [PlanItem] { plan.items }
    var cur: PlanItem { items[i] }

    init(plan: Plan, store: Store) { self.plan = plan; self.store = store }

    func liveState() -> WorkoutAttributes.ContentState {
        let label = phase == .rest ? "Rest" : (phase == .work ? "Hold" : "Go")
        let unit = cur.ex.hold ? "\(cur.target)s hold" : "\(cur.target) reps"
        let timed = phase == .rest || phase == .work
        return WorkoutAttributes.ContentState(exercise: cur.ex.name, detail: "Set \(set + 1) of \(cur.sets) · \(unit)",
                                              label: label, timerEnd: timed ? end : nil, progress: Double(i) / Double(items.count))
    }
    func begin() {
        UIApplication.shared.isIdleTimerDisabled = true
        LiveManager.shared.start(title: plan.titleText, state: liveState())
    }
    func primary() {
        if cur.ex.hold { startTimer(Double(cur.target), .work) }
        else { lv = cur.target; phase = .log }
    }
    func saveLog() { record(lv); Chime.play(Chime.setData); advance() }
    func finishHold() {
        let el = Int((total - remaining).rounded())
        timer?.invalidate()
        record(el)
        advance()
    }
    func record(_ v: Int) {
        results[cur.ex.name, default: []].append(v)
        store.logSet(cur, v)
    }
    func advance() {
        let lastSet = set == cur.sets - 1
        let lastEx = i == items.count - 1
        if lastSet && lastEx { finish(); return }
        let rest = lastSet ? 75 : cur.rest
        if lastSet { i += 1; set = 0 } else { set += 1 }
        startTimer(Double(rest), .rest)
        if store.s.restAlerts { Notifier.restOver(after: Double(rest), next: cur.ex.name) }
    }
    func startTimer(_ secs: Double, _ p: Phase) {
        end = Date().addingTimeInterval(secs)
        total = secs
        remaining = secs
        lastTick = 99
        phase = p
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] _ in self?.tick() }
        LiveManager.shared.update(liveState())
    }
    func tick() {
        remaining = max(0, end.timeIntervalSinceNow)
        let c = Int(ceil(remaining))
        if c <= 3 && c > 0 && c < lastTick { lastTick = c; Haptics.tick() }
        if remaining <= 0 {
            timer?.invalidate()
            Haptics.done()
            if phase == .work { finishHold() }
            else { phase = .ready; LiveManager.shared.update(liveState()) }
        }
    }
    func addTime() {
        end = end.addingTimeInterval(15)
        total += 15
        lastTick = 99
        if store.s.restAlerts && phase == .rest { Notifier.restOver(after: max(1, end.timeIntervalSinceNow), next: cur.ex.name) }
        LiveManager.shared.update(liveState())
    }
    func skipRest() {
        timer?.invalidate()
        Notifier.cancelRest()
        phase = .ready
        LiveManager.shared.update(liveState())
    }
    func finish() {
        timer?.invalidate()
        Notifier.cancelRest()
        phase = .done
        Chime.play(Chime.finishData)
        store.complete(items, results)
        LiveManager.shared.end()
        UIApplication.shared.isIdleTimerDisabled = false
    }
    func quit() {
        timer?.invalidate()
        Notifier.cancelRest()
        LiveManager.shared.end()
        UIApplication.shared.isIdleTimerDisabled = false
    }
}
