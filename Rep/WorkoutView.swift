import SwiftUI

struct Ring: View {
    let frac: Double
    let color: Color
    var body: some View {
        ZStack {
            Circle().stroke(Color.card2, lineWidth: 10)
            Circle().trim(from: 0, to: frac)
                .stroke(color, style: StrokeStyle(lineWidth: 10, lineCap: .round))
                .rotationEffect(.degrees(-90))
        }
    }
}

struct WorkoutView: View {
    @StateObject var s: Session
    let close: () -> Void
    @State var confirmQuit = false
    init(plan: Plan, store: Store, close: @escaping () -> Void) {
        _s = StateObject(wrappedValue: Session(plan: plan, store: store))
        self.close = close
    }
    var col: Color { s.cur.ex.muscle.color }

    var body: some View {
        ZStack {
            Color.bg.ignoresSafeArea()
            VStack(spacing: 16) {
                HStack {
                    ProgressView(value: Double(s.i), total: Double(s.items.count)).tint(col)
                    Button {
                        if s.results.isEmpty || s.phase == .done { s.quit(); close() } else { confirmQuit = true }
                    } label: { Image(systemName: "xmark.circle.fill").font(.title2).foregroundColor(.mut) }
                }
                Spacer()
                content
                Spacer()
            }
            .padding(24)
        }
        .onAppear { s.begin() }
        .confirmationDialog("End this workout?", isPresented: $confirmQuit, titleVisibility: .visible) {
            if s.results.values.reduce(0, { $0 + $1.count }) >= 3 {
                Button("End and count it") {
                    s.quit()
                    s.store.s.done.append(Date())
                    Notifier.reschedule(s.store)
                    close()
                }
            }
            Button("End without counting", role: .destructive) { s.quit(); close() }
            Button("Keep going", role: .cancel) {}
        }
    }

    @ViewBuilder var content: some View {
        switch s.phase {
        case .ready: ready
        case .work: timed(title: "Hold it", button: "Finish early") { Chime.play(Chime.setData); s.finishHold() }
        case .rest: rest
        case .log: logView
        case .done: done
        }
    }

    func chip(_ t: String) -> some View {
        HStack(spacing: 8) { Circle().fill(col).frame(width: 9, height: 9); Text(t).font(.subheadline.weight(.bold)) }
            .padding(.horizontal, 14).padding(.vertical, 8).background(Color.card, in: Capsule())
    }

    var pips: some View {
        HStack(spacing: 8) {
            ForEach(0..<s.cur.sets, id: \.self) { k in
                Capsule().fill(k < s.set ? col : (k == s.set ? col.opacity(0.45) : Color.card2)).frame(width: 34, height: 7)
            }
        }
    }

    var ready: some View {
        VStack(spacing: 14) {
            chip("\(s.cur.ex.muscle.rawValue.capitalized) · \(s.i + 1) of \(s.items.count)")
            FigureView(ex: s.cur.ex).frame(height: 170).id(s.cur.ex.name)
            Text(s.cur.ex.name).font(.system(size: 32, weight: .heavy, design: .rounded)).multilineTextAlignment(.center)
            HStack(alignment: .lastTextBaseline, spacing: 6) {
                Text("\(s.cur.target)").font(.system(size: 96, weight: .heavy, design: .rounded)).foregroundColor(col)
                Text(s.cur.ex.hold ? "sec" : "reps").font(.title3).foregroundColor(.mut)
            }
            pips
            Text(s.cur.ex.cue).font(.callout).foregroundColor(.mut).multilineTextAlignment(.center)
            bigButton(s.cur.ex.hold ? "Start hold" : "Done set") { s.primary() }
        }
    }

    func bigButton(_ t: String, _ a: @escaping () -> Void) -> some View {
        Button(action: a) {
            Text(t).font(.system(size: 19, weight: .heavy)).frame(maxWidth: .infinity).padding(18)
                .background(col, in: RoundedRectangle(cornerRadius: 18)).foregroundColor(Color.bg)
        }.padding(.top, 10)
    }

    func timed(title: String, button: String, _ a: @escaping () -> Void) -> some View {
        VStack(spacing: 14) {
            chip(title)
            Text(s.cur.ex.name).font(.system(size: 26, weight: .heavy, design: .rounded))
            ZStack {
                Ring(frac: s.total > 0 ? s.remaining / s.total : 0, color: col)
                Text("\(Int(ceil(s.remaining)))").font(.system(size: 72, weight: .heavy, design: .rounded)).monospacedDigit()
            }.frame(width: 250, height: 250)
            Button(button, action: a).buttonStyle(.bordered).tint(.white)
        }
    }

    var rest: some View {
        VStack(spacing: 14) {
            chip("Rest")
            ZStack {
                Ring(frac: s.total > 0 ? s.remaining / s.total : 0, color: col)
                Text("\(Int(ceil(s.remaining)))").font(.system(size: 72, weight: .heavy, design: .rounded)).monospacedDigit()
            }.frame(width: 250, height: 250)
            Text("Up next").foregroundColor(.mut)
            Text("\(s.cur.ex.name) · set \(s.set + 1) of \(s.cur.sets)").font(.title3.bold()).multilineTextAlignment(.center)
            HStack {
                Button("+15s") { s.addTime() }.buttonStyle(.bordered).tint(.white)
                Button("Skip rest") { s.skipRest() }.buttonStyle(.bordered).tint(.white)
            }
        }
    }

    var logView: some View {
        VStack(spacing: 16) {
            chip("\(s.cur.ex.name) · set \(s.set + 1) of \(s.cur.sets)")
            Text("How many reps?").font(.title2.bold())
            HStack(spacing: 22) {
                Button { s.lv = max(0, s.lv - 1) } label: { Image(systemName: "minus.circle.fill").font(.system(size: 54)) }
                Text("\(s.lv)").font(.system(size: 84, weight: .heavy, design: .rounded)).frame(minWidth: 110).monospacedDigit()
                Button { s.lv = min(99, s.lv + 1) } label: { Image(systemName: "plus.circle.fill").font(.system(size: 54)) }
            }.foregroundColor(col)
            Text("Target \(s.cur.target)").foregroundColor(.mut)
            bigButton("Log set") { s.saveLog() }
        }
    }

    var done: some View {
        let sets = s.results.values.reduce(0) { $0 + $1.count }
        return VStack(spacing: 14) {
            Text("Workout complete").font(.system(size: 34, weight: .heavy, design: .rounded))
            Text("\(sets) sets logged. Hit every target and the next workout goes up a notch.").multilineTextAlignment(.center).foregroundColor(.mut)
            Text("How did that feel?").font(.headline).padding(.top, 10)
            HStack {
                Button("Too easy") { s.store.rate(s.items, 1); close() }
                Button("Just right") { close() }
                Button("Too hard") { s.store.rate(s.items, -1); close() }
            }.buttonStyle(.bordered).tint(col)
        }
    }
}
