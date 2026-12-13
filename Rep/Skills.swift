import SwiftUI

struct SkillsView: View {
    @EnvironmentObject var store: Store
    @State var running = false
    let steps = ["Frog stand", "Tuck elbow lever", "One-leg elbow lever", "Elbow lever"]
    let tips = [
        "Warm up your wrists for a couple of minutes before every session.",
        "Fingers point out or back. Tuck your elbows into your belly, just above the hip bones.",
        "Lean forward until your feet float, and look at the floor ahead of you.",
        "Stop a hold when your form breaks. Short clean holds beat long messy ones.",
        "Train it 3 times a week with a rest day between."
    ]
    var lvl: Int { min(max(store.s.leverLevel, 0), 3) }
    func ex(_ n: String) -> Exercise { Exercise.all.first { $0.name == n } ?? Exercise.all[0] }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text("Skills").font(.system(size: 38, weight: .heavy, design: .rounded))
                Text("Elbow lever").font(.title2.bold())
                FigureView(ex: ex(steps[lvl])).id(steps[lvl]).frame(height: 230)
                    .frame(maxWidth: .infinity).background(Color.card, in: RoundedRectangle(cornerRadius: 22))
                Text("Current step: \(steps[lvl])").foregroundColor(.mut)
                Button { running = true } label: {
                    Text("Start elbow lever session").font(.system(size: 18, weight: .heavy)).frame(maxWidth: .infinity).padding(16)
                        .background(Color(hex: 0xFF9F43), in: RoundedRectangle(cornerRadius: 18)).foregroundColor(Color.bg)
                }
                Text("Progression").font(.headline).padding(.top, 6)
                ForEach(0..<4, id: \.self) { i in
                    Button { store.s.leverLevel = i } label: {
                        HStack {
                            Image(systemName: i == lvl ? "largecircle.fill.circle" : "circle")
                            VStack(alignment: .leading, spacing: 2) {
                                Text(steps[i]).font(.system(size: 16, weight: .semibold))
                                Text(ex(steps[i]).cue).font(.caption).foregroundColor(.mut)
                            }
                            Spacer()
                        }
                        .padding(13).background(Color.card, in: RoundedRectangle(cornerRadius: 16)).foregroundColor(.white)
                    }
                }
                Text("Move up a step when you can hold 5 sets of 10 seconds with clean form.").font(.footnote).foregroundColor(.mut)
                Text("Tips").font(.headline).padding(.top, 6)
                ForEach(tips, id: \.self) { t in
                    Text("• " + t).font(.callout).foregroundColor(.mut)
                }
            }
            .padding(18)
        }
        .background(Color.bg.ignoresSafeArea())
        .fullScreenCover(isPresented: $running) {
            WorkoutView(plan: store.skillPlan(), store: store, close: { running = false })
        }
    }
}
