import SwiftUI

struct Preset: Identifiable {
    let name: String
    let sub: String
    let tag: String
    let items: [(String, Int, Int)]
    var id: String { name }

    var needs: String {
        var g: [String] = []
        for (n, _, _) in items {
            if let e = Exercise.all.first(where: { $0.name == n }), let x = e.gear, !g.contains(x.rawValue) { g.append(x.rawValue) }
        }
        return g.joined(separator: ", ")
    }

    func plan(_ store: Store) -> Plan {
        let beg = (store.s.profile?.level ?? 1) == 1
        var out: [PlanItem] = []
        for (n, sets, t) in items {
            guard let e = Exercise.all.first(where: { $0.name == n }) else { continue }
            var v = t + (store.s.adj[n] ?? 0)
            if beg { v = Int((Double(v) * 0.8).rounded()) }
            out.append(PlanItem(ex: e, sets: sets, target: max(e.hold ? 10 : 3, v), rest: beg ? 45 : 60))
        }
        return Plan(type: .full, items: out, custom: true, title: name, sub: sub)
    }

    static let all: [Preset] = taekwondo + [
        Preset(name: "Warm-up", sub: "Do this before anything else", tag: "Full body",
               items: [("Wrist prep", 1, 30), ("Glute bridge", 1, 12), ("Squat", 1, 10), ("Knee push-ups", 1, 6), ("Dead bug", 1, 8)]),
        Preset(name: "No-gear full body", sub: "Just you and the floor", tag: "Full body",
               items: [("Sumo squat", 3, 12), ("Push-ups", 3, 8), ("Prone Y raise", 3, 10), ("Glute bridge march", 3, 12), ("Plank shoulder taps", 3, 12)]),
        Preset(name: "Push-up builder", sub: "From knees to full push-ups and past", tag: "Push",
               items: [("Knee push-ups", 3, 10), ("Tempo push-ups", 3, 6), ("Push-ups", 3, 8), ("Plank", 3, 30)]),
        Preset(name: "First pull-up", sub: "Grip, shoulders and slow negatives", tag: "Pull",
               items: [("Dead hang", 3, 20), ("Scapular pull-ups", 3, 6), ("Chin-up negatives", 4, 3), ("Hollow body hold", 3, 20)]),
        Preset(name: "Legs without gear", sub: "Lunges and squats in every direction", tag: "Legs",
               items: [("Sumo squat", 3, 15), ("Side lunge", 3, 10), ("Walking lunge", 3, 12), ("Cossack squat", 3, 6), ("Calf raises", 3, 20)]),
        Preset(name: "Six-minute abs", sub: "Short core finisher", tag: "Abs",
               items: [("Reverse crunch", 2, 12), ("Hollow rocks", 2, 12), ("Bicycle crunches", 2, 20), ("Flutter kicks", 2, 30)]),
        Preset(name: "Beginner full body", sub: "A gentle start that hits everything", tag: "Full body",
               items: [("Squat", 3, 12), ("Push-ups", 3, 8), ("Australian row", 3, 8), ("Glute bridge", 3, 15), ("Dead bug", 3, 10), ("Plank", 3, 25)]),
        Preset(name: "Quick 10-minute burn", sub: "Short and sweaty", tag: "Full body",
               items: [("Jump squat", 3, 12), ("Push-ups", 3, 10), ("Mountain climbers", 3, 30), ("Bicycle crunches", 3, 20)]),
        Preset(name: "Upper body", sub: "Chest, back and shoulders", tag: "Upper",
               items: [("Push-ups", 4, 10), ("Australian row", 4, 10), ("Pike push-ups", 3, 8), ("Bench dips (chair)", 3, 10), ("Superman hold", 3, 25)]),
        Preset(name: "Push strength", sub: "Chest, shoulders and triceps", tag: "Push",
               items: [("Push-ups", 4, 12), ("Pike push-ups", 4, 8), ("Close grip push-up", 3, 10), ("Bench dips (chair)", 3, 10), ("Plank", 3, 40)]),
        Preset(name: "Pull strength", sub: "Back and biceps on the bar", tag: "Pull",
               items: [("Chin-up", 4, 6), ("Australian row", 4, 10), ("Bodyweight curl (table edge)", 3, 8), ("Dead hang", 3, 25), ("Arch body hold", 3, 30)]),
        Preset(name: "Pull-up builder", sub: "Get your first pull-ups, then more", tag: "Pull",
               items: [("Chin-up", 5, 4), ("Dead hang", 3, 25), ("Australian row (underhand)", 3, 10), ("Knee raises", 3, 10), ("Superman hold", 3, 25)]),
        Preset(name: "Leg day", sub: "Quads, glutes and calves", tag: "Legs",
               items: [("Squat", 4, 15), ("Reverse lunge", 3, 12), ("Bulgarian split squat", 3, 8), ("Single leg glute bridge", 3, 10), ("Calf raises", 4, 20), ("Wall sit", 3, 40)]),
        Preset(name: "Core stability", sub: "Holds that build a strong midsection", tag: "Core",
               items: [("Plank", 3, 40), ("Side plank", 3, 30), ("Hollow body hold", 3, 25), ("Dead bug", 3, 10), ("Superman hold", 3, 25)]),
        Preset(name: "Core crusher", sub: "A mix of holds and reps", tag: "Core",
               items: [("Hollow body hold", 3, 25), ("Leg raises", 3, 10), ("V-up", 3, 10), ("Bicycle crunches", 3, 20), ("Side plank", 3, 30), ("Mountain climbers", 3, 30)]),
        Preset(name: "Abs burner", sub: "Dynamic ab work, no equipment", tag: "Abs",
               items: [("Leg raises", 4, 10), ("V-up", 3, 10), ("Bicycle crunches", 3, 20), ("Knee raises", 3, 12), ("Flutter kicks", 3, 30), ("Mountain climbers", 3, 30)]),
        Preset(name: "Arm builder", sub: "Biceps and triceps", tag: "Arms",
               items: [("Chin-up", 4, 6), ("Diamond push-up", 3, 8), ("Bodyweight curl (table edge)", 3, 8), ("Bench dips (chair)", 3, 10), ("Close grip push-up", 3, 10)]),
        Preset(name: "Handstand push-up prep", sub: "Shoulder strength for the big goal", tag: "Skills",
               items: [("Wall handstand hold", 4, 20), ("Pike push-ups", 4, 8), ("Elevated pike push-ups", 3, 6), ("Pike push-up negatives", 3, 5), ("Plank", 3, 40)]),
        Preset(name: "Elbow lever prep", sub: "Wrists, lean and balance", tag: "Skills",
               items: [("Wrist prep", 2, 30), ("Planche lean", 3, 15), ("Frog stand", 4, 10), ("Hollow body hold", 3, 20)])
    ]
}

struct LibraryView: View {
    @EnvironmentObject var store: Store
    @State var current: Plan?
    @State var tag = "All"
    let tags = ["All", "Full body", "Upper", "Push", "Pull", "Legs", "Core", "Abs", "Arms", "Skills", "Martial arts"]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text("Workouts").font(.system(size: 38, weight: .heavy, design: .rounded))
                Text("Pick a type, then a ready-made routine.").foregroundColor(.mut)
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(tags, id: \.self) { t in
                            Button { tag = t } label: {
                                Text(t).font(.subheadline.weight(.semibold)).padding(.horizontal, 14).padding(.vertical, 9)
                                    .background(tag == t ? Color.ac : Color.card, in: Capsule())
                                    .foregroundColor(tag == t ? Color.bg : Color.white)
                            }
                        }
                    }
                }
                ForEach(Preset.all.filter { tag == "All" || $0.tag == tag }) { p in card(p) }
            }
            .padding(18)
        }
        .background(Color.bg.ignoresSafeArea())
        .fullScreenCover(item: $current) { c in
            WorkoutView(plan: c, store: store, close: { current = nil })
        }
    }

    func card(_ p: Preset) -> some View {
        let pl = p.plan(store)
        return VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(p.name).font(.title3.bold())
                Spacer()
                Text("\(pl.minutes) min").font(.footnote.weight(.bold)).padding(.horizontal, 10).padding(.vertical, 5)
                    .background(Color.card2, in: Capsule())
            }
            Text(p.sub).font(.subheadline).foregroundColor(.mut)
            Text(pl.items.map { $0.ex.name }.joined(separator: " · ")).font(.caption).foregroundColor(.mut)
            if !p.needs.isEmpty { Text("Needs: " + p.needs).font(.caption).foregroundColor(Color.ac) }
            Button {
                current = pl
            } label: {
                Text("Start").font(.system(size: 16, weight: .heavy)).frame(maxWidth: .infinity).padding(13)
                    .background(Color.ac, in: RoundedRectangle(cornerRadius: 14)).foregroundColor(Color.bg)
            }
        }
        .padding(16)
        .background(Color.card, in: RoundedRectangle(cornerRadius: 20))
    }
}
