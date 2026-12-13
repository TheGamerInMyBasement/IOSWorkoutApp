import SwiftUI

struct SkillNode: Identifiable {
    let id: String
    let branch: String
    let after: [String]
    let goal: String
    let sets: Int
    let target: Int
    let how: String
}

enum SkillTree {
    static func N(_ id: String, _ b: String, _ after: [String], _ goal: String, _ sets: Int, _ t: Int, _ how: String) -> SkillNode {
        SkillNode(id: id, branch: b, after: after, goal: goal, sets: sets, target: t, how: how)
    }
    static func node(_ id: String) -> SkillNode? { all.first { $0.id == id } }
    static func depth(_ n: SkillNode) -> Int {
        var d = 0
        for id in n.after {
            if let p = node(id) { d = max(d, depth(p) + 1) }
        }
        return d
    }
    static func color(_ b: String) -> Color {
        switch b {
        case "Planche": return Color(hex: 0xFF6B9D)
        case "Push": return Color(hex: 0xFFD166)
        case "Handstand": return Color(hex: 0xB28CFF)
        case "Pull": return Color(hex: 0x6FB1FF)
        case "Levers": return Color(hex: 0xFF9F43)
        case "Legs": return Color(hex: 0xFF7A8A)
        default: return Color(hex: 0x5AD1C4)
        }
    }

    static let all: [SkillNode] = [
        // Planche: plank to planche
        N("Plank", "Planche", [], "3 × 60s hold", 3, 60, "Hands or forearms under the shoulders. Squeeze glutes and quads, ribs down, one straight line. Build to a clean minute before moving on."),
        N("Planche lean", "Planche", ["Plank"], "3 × 20s hold", 3, 20, "From a high plank, lean your shoulders forward past your hands with locked elbows. Start with small leans and push the floor away."),
        N("Pseudo planche push-ups", "Planche", ["Planche lean"], "3 × 8 reps", 3, 8, "Turn your hands out by your hips, lean forward, and do push-ups from that leaned position. Keep shoulders over or past the hands."),
        N("Frog stand", "Planche", ["Planche lean"], "3 × 20s hold", 3, 20, "Squat with hands on the floor and knees on the backs of your upper arms. Lean forward until your feet float. Look ahead, not down."),
        N("Tuck planche", "Planche", ["Frog stand"], "5 × 8s hold", 5, 8, "Hands by your waist, arms locked, back rounded, knees tucked to the chest. Lift both feet and keep hips level with the shoulders."),
        N("Advanced tuck planche", "Planche", ["Tuck planche", "Pseudo planche push-ups"], "5 × 6s hold", 5, 6, "Flatten the back and open the hips so the back is parallel to the floor, with the thighs still close to the chest."),
        N("Straddle planche", "Planche", ["Advanced tuck planche"], "5 × 5s hold", 5, 5, "Extend the legs wide apart to shorten the lever. Keep the body level and the arms locked."),
        N("Full planche", "Planche", ["Straddle planche"], "5 × 3s hold", 5, 3, "Bring the legs together with a straight body. Most people spend months on each step, so be patient and protect your wrists."),
        // Push
        N("Incline push-ups", "Push", [], "3 × 15 reps", 3, 15, "Hands on a chair or table, body in one line, chest to the edge. Lower the surface over time to make it harder."),
        N("Push-ups", "Push", ["Incline push-ups"], "3 × 15 reps", 3, 15, "Hands under the shoulders, body straight, chest to the floor, elbows about 45 degrees from the body."),
        N("Bench dips (chair)", "Push", [], "3 × 12 reps", 3, 12, "Hands on a chair behind you, lower until the elbows reach 90 degrees, hips close to the chair."),
        N("Diamond push-up", "Push", ["Push-ups"], "3 × 10 reps", 3, 10, "Hands together under the chest forming a diamond. Keep the elbows tight to the ribs."),
        N("Archer push-ups", "Push", ["Push-ups"], "3 × 6 reps", 3, 6, "Hands wide. Lower toward one hand while the other arm stays straight, then switch sides."),
        N("One-arm push-up", "Push", ["Archer push-ups"], "3 × 3 each side", 3, 3, "Feet wide, one hand behind your back, body square to the floor. Start with the working hand on a raised surface."),
        // Handstand
        N("Pike push-ups", "Handstand", ["Push-ups"], "3 × 10 reps", 3, 10, "Hips high in an upside-down V, head moves toward the floor between your hands."),
        N("Elevated pike push-ups", "Handstand", ["Pike push-ups"], "3 × 8 reps", 3, 8, "Put your feet on a chair so your shoulders carry more of your weight. Lower the head between the hands."),
        N("Wall handstand hold", "Handstand", ["Pike push-ups"], "3 × 30s hold", 3, 30, "Kick up or walk your feet up the wall, belly facing it. Push tall through the shoulders. Learn how to bail out safely first."),
        N("Handstand push-up negatives", "Handstand", ["Wall handstand hold", "Elevated pike push-ups"], "3 × 5 slow reps", 3, 5, "From a wall handstand, lower for 5 seconds to the top of your head, then come down and reset."),
        N("Wall handstand push-up", "Handstand", ["Handstand push-up negatives"], "3 × 5 reps", 3, 5, "Lower under control, touch the head lightly, and press back to full lockout."),
        N("Freestanding handstand", "Handstand", ["Wall handstand hold"], "5 × 10s hold", 5, 10, "Kick up away from the wall. Stack wrists, shoulders, hips and feet, and fix balance with your fingertips."),
        // Pull
        N("Dead hang", "Pull", [], "3 × 30s hold", 3, 30, "Hang from the bar with shoulders pulled down away from the ears. Squeeze the bar."),
        N("Australian row", "Pull", [], "3 × 12 reps", 3, 12, "Hang under a table or low bar, body straight, and pull your chest to the edge."),
        N("Chin-up", "Pull", ["Dead hang", "Australian row"], "3 × 5 reps", 3, 5, "Palms toward you, pull until the chin passes the bar. Lower slowly. Do slow negatives if you can't pull yet."),
        N("Pull-ups", "Pull", ["Chin-up"], "3 × 8 reps", 3, 8, "Palms away, full hang at the bottom, chin over the bar at the top. No swinging."),
        N("Explosive pull-ups", "Pull", ["Pull-ups"], "4 × 5 reps", 4, 5, "Pull as fast as you can so your chest reaches the bar, then lower with control."),
        N("Muscle-up", "Pull", ["Explosive pull-ups", "Bench dips (chair)"], "5 × 2 reps", 5, 2, "Pull high, lean forward to turn the chest over the bar, then press out into a dip. Practice the transition on a low bar."),
        // Levers
        N("Hollow body hold", "Levers", [], "3 × 30s hold", 3, 30, "Lie on your back, press the lower back down, lift shoulders and legs off the floor, and reach long."),
        N("Tuck front lever", "Levers", ["Hollow body hold", "Chin-up"], "5 × 8s hold", 5, 8, "Hang with straight arms, pull the shoulders down, bring the knees to the chest, and lift the back flat."),
        N("Advanced tuck front lever", "Levers", ["Tuck front lever"], "5 × 6s hold", 5, 6, "Open the hips so your back is flat, with the knees still bent. Keep the arms straight."),
        N("Front lever", "Levers", ["Advanced tuck front lever"], "5 × 3s hold", 5, 3, "Extend the legs into one straight level line, arms locked, shoulders pulled down."),
        N("Tuck elbow lever", "Levers", ["Frog stand"], "5 × 8s hold", 5, 8, "Elbows pressed into the belly, knees tucked, lean forward until your feet float."),
        N("One-leg elbow lever", "Levers", ["Tuck elbow lever"], "5 × 6s hold", 5, 6, "Extend one leg while the other stays tucked, keeping the body level."),
        N("Elbow lever", "Levers", ["One-leg elbow lever"], "5 × 5s hold", 5, 5, "Extend both legs so the body is flat like a table, balanced on the elbows."),
        // Legs
        N("Squat", "Legs", [], "3 × 20 reps", 3, 20, "Feet shoulder width, knees track over the toes, chest up, sit as low as you can control."),
        N("Reverse lunge", "Legs", ["Squat"], "3 × 12 reps", 3, 12, "Step back, drop the back knee toward the floor, push through the front heel."),
        N("Jump squat", "Legs", ["Squat"], "3 × 12 reps", 3, 12, "Squat down, jump up, land softly, and reset each rep."),
        N("Bulgarian split squat", "Legs", ["Reverse lunge"], "3 × 10 reps", 3, 10, "Back foot on a chair, drop straight down on the front leg."),
        N("Shrimp squat", "Legs", ["Bulgarian split squat"], "3 × 5 reps", 3, 5, "Hold your back foot behind you and lower the back knee to the floor on one leg."),
        N("Pistol squat", "Legs", ["Shrimp squat"], "3 × 3 reps", 3, 3, "Extend one leg forward and sit down on the other leg. Hold a door frame at first if you need help."),
        // Core
        N("Dead bug", "Core", [], "3 × 12 reps", 3, 12, "Press the low back into the floor and move opposite arm and leg slowly."),
        N("Side plank", "Core", [], "3 × 30s hold", 3, 30, "Stack the feet, lift the hips, and keep a straight line from head to feet."),
        N("Leg raises", "Core", ["Dead bug", "Hollow body hold"], "3 × 12 reps", 3, 12, "Lie flat and lift straight legs up, lower slowly without letting the back arch."),
        N("L-sit", "Core", ["Leg raises", "Bench dips (chair)"], "5 × 10s hold", 5, 10, "Press down on the floor or parallettes, lift the hips, and hold the legs straight and level."),
        N("V-sit", "Core", ["L-sit"], "5 × 6s hold", 5, 6, "Lift the legs higher than the hips and lean back while pressing down."),
        N("Tuck dragon flag", "Core", ["Leg raises"], "3 × 6 reps", 3, 6, "Shoulders on a bench or floor, hips lifted, tuck the knees and lower slowly."),
        N("Dragon flag", "Core", ["Tuck dragon flag"], "3 × 4 reps", 3, 4, "Keep the body straight and lower as one piece, then bring it back up."),
        N("Human flag", "Core", ["Side plank", "Pull-ups"], "5 × 3s hold", 5, 3, "Grip a vertical pole, push with the bottom arm and pull with the top arm to lift the body sideways.")
    ]
}

struct SkillsView: View {
    @EnvironmentObject var store: Store
    @State var branch = "Planche"
    @State var sel: SkillNode?
    @State var programs = false
    @State var running = false
    @State var current: Plan?
    let branches = ["Planche", "Push", "Handstand", "Pull", "Levers", "Legs", "Core"]

    func count(_ b: String) -> String {
        let ns = SkillTree.all.filter { $0.branch == b }
        let done = ns.filter { store.s.mastered.contains($0.id) }.count
        return "\(b) \(done)/\(ns.count)"
    }
    func train(_ n: SkillNode) {
        sel = nil
        current = store.nodePlan(n)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) { running = true }
    }

    var chips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(branches, id: \.self) { b in
                    Button { branch = b } label: {
                        Text(count(b)).font(.subheadline.weight(.semibold)).padding(.horizontal, 14).padding(.vertical, 9)
                            .background(branch == b ? SkillTree.color(b) : Color.card, in: Capsule())
                            .foregroundColor(branch == b ? Color.bg : Color.white)
                    }
                }
            }
        }
    }

    var plancheNote: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("From plank to planche").font(.headline)
            Text("Planche takes most people one to three years. Train it 3 times a week, rest 2 to 3 minutes between sets, and move up a step only when you hit the goal with locked elbows. Warm up your wrists every time.")
                .font(.callout).foregroundColor(.mut)
        }
        .padding(16).frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.card, in: RoundedRectangle(cornerRadius: 18))
    }

    func row(_ n: SkillNode) -> some View {
        let m = store.s.mastered.contains(n.id)
        let open = n.after.allSatisfy { store.s.mastered.contains($0) }
        let col = SkillTree.color(n.branch)
        return Button { sel = n } label: {
            HStack(spacing: 12) {
                ZStack {
                    Circle().fill(m ? col : (open ? Color.card2 : Color.card)).frame(width: 34, height: 34)
                    Image(systemName: m ? "checkmark" : (open ? "play.fill" : "lock.fill"))
                        .font(.caption.bold()).foregroundColor(m ? Color.bg : (open ? col : Color.mut))
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(n.id).font(.system(size: 16, weight: .semibold))
                    Text(n.goal).font(.caption).foregroundColor(.mut)
                }
                Spacer()
                Image(systemName: "chevron.right").font(.caption).foregroundColor(.mut)
            }
            .padding(13)
            .background(Color.card, in: RoundedRectangle(cornerRadius: 16))
            .opacity(open || m ? 1 : 0.55)
        }
        .foregroundColor(.white)
        .padding(.leading, CGFloat(min(SkillTree.depth(n), 4)) * 10)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text("Skill tree").font(.system(size: 38, weight: .heavy, design: .rounded))
                    Spacer()
                    Button("Programs") { programs = true }.buttonStyle(.bordered)
                }
                Text("\(store.s.mastered.count) of \(SkillTree.all.count) skills mastered").foregroundColor(.mut)
                chips
                if branch == "Planche" { plancheNote }
                ForEach(SkillTree.all.filter { $0.branch == branch }) { n in row(n) }
            }
            .padding(18)
            .sheet(item: $sel) { n in NodeSheet(node: n, onTrain: train) }
        }
        .background(Color.bg.ignoresSafeArea())
        .sheet(isPresented: $programs) { ProgramsView() }
        .fullScreenCover(isPresented: $running) {
            if let c = current { WorkoutView(plan: c, store: store, close: { running = false }) }
        }
    }
}

struct NodeSheet: View {
    @EnvironmentObject var store: Store
    let node: SkillNode
    let onTrain: (SkillNode) -> Void
    var ex: Exercise { Exercise.all.first { $0.name == node.id } ?? Exercise.all[0] }
    var m: Bool { store.s.mastered.contains(node.id) }
    var col: Color { SkillTree.color(node.branch) }

    func toggle() {
        if m { store.s.mastered.removeAll { $0 == node.id } }
        else { store.s.mastered.append(node.id) }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                Text(node.id).font(.system(size: 28, weight: .heavy, design: .rounded)).padding(.top, 24)
                Text(node.branch + " branch").foregroundColor(col)
                FigureView(ex: ex).frame(height: 230)
                    .frame(maxWidth: .infinity).background(Color.card, in: RoundedRectangle(cornerRadius: 22))
                Text("Goal to master").font(.headline).padding(.top, 4)
                Text(node.goal)
                Text("How to learn it").font(.headline).padding(.top, 4)
                Text(node.how).foregroundColor(.mut)
                if !node.after.isEmpty {
                    Text("Needs first").font(.headline).padding(.top, 4)
                    ForEach(node.after, id: \.self) { p in
                        HStack {
                            Image(systemName: store.s.mastered.contains(p) ? "checkmark.circle.fill" : "circle")
                                .foregroundColor(store.s.mastered.contains(p) ? col : Color.mut)
                            Text(p)
                        }
                    }
                }
                Button { onTrain(node) } label: {
                    Text("Train this skill").font(.system(size: 18, weight: .heavy)).frame(maxWidth: .infinity).padding(16)
                        .background(col, in: RoundedRectangle(cornerRadius: 18)).foregroundColor(Color.bg)
                }.padding(.top, 8)
                Button(m ? "Mark as not mastered" : "Mark as mastered") { toggle() }
                    .buttonStyle(.bordered).tint(col)
            }
            .padding(20)
        }
        .background(Color.bg.ignoresSafeArea())
    }
}
