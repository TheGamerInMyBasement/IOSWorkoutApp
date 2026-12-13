import SwiftUI

struct SkillDef {
    let name: String
    let steps: [String]
    let hint: String
    let tips: [String]
    let color: Color
}

struct ProgramsView: View {
    @EnvironmentObject var store: Store
    @State var kind = 0
    @State var running = false

    let defs: [SkillDef] = [
        SkillDef(name: "Elbow lever",
                 steps: ["Frog stand", "Tuck elbow lever", "One-leg elbow lever", "Elbow lever"],
                 hint: "Move up a step when you can hold 5 sets of 10 seconds with clean form.",
                 tips: ["Warm up your wrists for a couple of minutes before every session.",
                        "Fingers point out or back. Tuck your elbows into your belly, just above the hip bones.",
                        "Lean forward until your feet float, and look at the floor ahead of you.",
                        "Stop a hold when your form breaks. Short clean holds beat long messy ones.",
                        "Train it 3 times a week with a rest day between."],
                 color: Color(hex: 0xFF9F43)),
        SkillDef(name: "Handstand push-up",
                 steps: ["Elevated pike push-ups", "Wall handstand hold", "Handstand push-up negatives", "Wall handstand push-up"],
                 hint: "Move up when you can do 4 sets of 8 clean reps, or hold 4 sets of 30 seconds.",
                 tips: ["Clear the space around you and train on a flat, solid floor. Learn to bail out safely before you go upside down.",
                        "Facing the wall builds balance. Back to the wall is easier for pressing.",
                        "Warm up wrists and shoulders first. Shoulders adapt slowly, so be patient.",
                        "Leave 1 rep in the tank. Failing upside down is risky.",
                        "Train it 2 to 3 times a week with rest days between."],
                 color: Color(hex: 0xB28CFF))
    ]

    var d: SkillDef { defs[kind] }
    var lvl: Int { min(max(kind == 0 ? store.s.leverLevel : store.s.hspuLevel, 0), 3) }
    func ex(_ n: String) -> Exercise { Exercise.all.first { $0.name == n } ?? Exercise.all[0] }
    func setLvl(_ i: Int) { if kind == 0 { store.s.leverLevel = i } else { store.s.hspuLevel = i } }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text("Skills").font(.system(size: 38, weight: .heavy, design: .rounded))
                Picker("Skill", selection: $kind) {
                    Text("Elbow lever").tag(0)
                    Text("Handstand push-up").tag(1)
                }.pickerStyle(.segmented)
                FigureView(ex: ex(d.steps[lvl])).id(d.steps[lvl]).frame(height: 230)
                    .frame(maxWidth: .infinity).background(Color.card, in: RoundedRectangle(cornerRadius: 22))
                Text("Current step: \(d.steps[lvl])").foregroundColor(.mut)
                Button { running = true } label: {
                    Text("Start \(d.name.lowercased()) session").font(.system(size: 18, weight: .heavy)).frame(maxWidth: .infinity).padding(16)
                        .background(d.color, in: RoundedRectangle(cornerRadius: 18)).foregroundColor(Color.bg)
                }
                Text("Progression").font(.headline).padding(.top, 6)
                ForEach(0..<4, id: \.self) { i in
                    Button { setLvl(i) } label: {
                        HStack {
                            Image(systemName: i == lvl ? "largecircle.fill.circle" : "circle")
                            VStack(alignment: .leading, spacing: 2) {
                                Text(d.steps[i]).font(.system(size: 16, weight: .semibold))
                                Text(ex(d.steps[i]).cue).font(.caption).foregroundColor(.mut)
                            }
                            Spacer()
                        }
                        .padding(13).background(Color.card, in: RoundedRectangle(cornerRadius: 16)).foregroundColor(.white)
                    }
                }
                Text(d.hint).font(.footnote).foregroundColor(.mut)
                Text("Tips").font(.headline).padding(.top, 6)
                ForEach(d.tips, id: \.self) { t in
                    Text("• " + t).font(.callout).foregroundColor(.mut)
                }
            }
            .padding(18)
        }
        .background(Color.bg.ignoresSafeArea())
        .fullScreenCover(isPresented: $running) {
            WorkoutView(plan: store.skillPlan(kind), store: store, close: { running = false })
        }
    }
}
