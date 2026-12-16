import SwiftUI

extension Exercise {
    /// (name, muscle, hold, target, cue) grouped by level.
    static let tkdOnly: [[(String, Muscle, Bool, Int, String)]] = [
        [("Horse stance hold", .legs, true, 20, "Wide stance, thighs level, back straight"),
         ("Front stance hold", .legs, true, 20, "Long step, front knee over ankle, hips square"),
         ("Knee chamber hold", .legs, true, 15, "Lift your knee high and hold your balance"),
         ("Front kick", .legs, false, 8, "Chamber the knee, snap out, snap back. Per leg"),
         ("Low block drill", .core, false, 10, "Sweep down and across, hips turning with it"),
         ("Shadow punches", .core, false, 20, "Rotate hips and shoulders, hands back to guard")],
        [("Footwork shuffle", .legs, true, 30, "Light steps, stay low, never cross your feet"),
         ("Roundhouse kick", .legs, false, 10, "Pivot on the supporting foot, hit with the instep. Per leg"),
         ("Side kick", .legs, false, 8, "Chamber, turn the heel to the target, hip over. Per leg"),
         ("Block and counter", .core, false, 12, "Block high, punch back right away"),
         ("Skater hops", .legs, false, 12, "Hop side to side and land soft on one leg"),
         ("Side kick hold", .legs, true, 10, "Hold the kick out straight for a few seconds")],
        [("Axe kick", .legs, false, 10, "Swing the leg up, drop the heel down. Per leg"),
         ("Switch-step kick", .legs, false, 10, "Swap feet fast, then kick. Per leg"),
         ("Lateral bounds", .legs, false, 12, "Jump sideways, land on one foot and stick it"),
         ("Reaction shuffle", .legs, true, 30, "Change direction on your own count, stay balanced"),
         ("Slip and block drill", .core, false, 12, "Slip your head off the line, then block up"),
         ("Kick combo", .legs, false, 8, "Front kick into roundhouse, then step away")],
        [("Shadow sparring round", .core, true, 45, "Move, block, kick against an imaginary fighter"),
         ("Sparring footwork", .legs, true, 40, "In and out, side to side, hands up"),
         ("Slip and block drill", .core, false, 14, "Slip your head off the line, then block up"),
         ("Switch-step kick", .legs, false, 12, "Swap feet fast, then kick. Per leg"),
         ("Axe kick", .legs, false, 12, "Swing the leg up, drop the heel down. Per leg"),
         ("Kick combo", .legs, false, 10, "Front kick into roundhouse, then step away")],
    ]
    /// Boxing footwork, three per level (always the last three of each level).
    static let boxData: [[(String, Muscle, Bool, Int, String)]] = [
        [("Boxing bounce", .legs, true, 30, "Light on your toes, hands up, feet shoulder width"),
         ("Step and slide", .legs, true, 30, "Push off the back foot, glide, never cross your feet"),
         ("Jab and step back", .core, false, 12, "Jab, then step back to guard distance")],
        [("Pivot drill", .legs, false, 10, "Pivot on the front foot to turn the angle. Per side"),
         ("Lateral slide and jab", .legs, true, 30, "Slide sideways, jab as you stop"),
         ("In and out footwork", .legs, true, 30, "Step in, throw, step out, keep your balance")],
        [("Slip and weave", .core, false, 12, "Bend the knees, move your head off the line, rise"),
         ("Jab cross and pivot", .core, false, 10, "Two punches, then pivot out. Per side"),
         ("Circle the ring", .legs, true, 40, "Circle one way, then the other, staying low")],
        [("Shadow boxing round", .core, true, 60, "Move, jab, cross, slip, and keep moving"),
         ("Cut off the ring", .legs, true, 40, "Step across to cut the angle, stay balanced"),
         ("Feint and slide", .legs, false, 12, "Fake in, slide out to the side")],
    ]
    static let tkdData: [[(String, Muscle, Bool, Int, String)]] = tkdOnly.indices.map { tkdOnly[$0] + boxData[$0] }
    static let tkdTitles = ["Foundation", "Speed and balance", "Agility and power", "Sparring ready"]
    static let tkdLevels: [[String]] = tkdData.map { $0.map { $0.0 } }
    static let tkdTargets: [String: Int] = Dictionary(tkdData.flatMap { $0 }.map { ($0.0, $0.3) }, uniquingKeysWith: { a, _ in a })
    static let tkdNames = Set(tkdTargets.keys)
    static let tkdList: [Exercise] = {
        var seen = Set<String>()
        return tkdData.flatMap { $0 }.compactMap { r in
            guard seen.insert(r.0).inserted else { return nil }
            return Exercise(r.0, r.1, hold: r.2, r.4)
        }
    }()
}

extension Preset {
    static let taekwondo: [Preset] = (0..<4).map { i in
        Preset(name: "Taekwondo + Boxing: " + Exercise.tkdTitles[i], sub: ["Stances, basic kicks and bounce footwork", "Faster feet and cleaner kicks", "Agility, power and defense", "Rounds and combinations for sparring"][i], tag: "Martial arts",
               items: Exercise.tkdLevels[i].map { ($0, i >= 2 ? 3 : 2, Exercise.tkdTargets[$0] ?? 8) })
    }
}

extension Store {
    func tkdBlock(_ idx: Int) -> [PlanItem] {
        let all = Exercise.tkdLevels[min(max(s.tkdLevel, 0), 3)]
        // Two taekwondo drills plus one boxing footwork drill, rotating day to day.
        let kicks = Array(all.prefix(6)), feet = Array(all.suffix(3))
        let day = abs(idx)
        let picked = [kicks[day % 6], kicks[(day + 1) % 6], feet[day % 3]]
        return picked.compactMap { n in
            guard let e = Exercise.all.first(where: { $0.name == n }), let v = Exercise.tkdTargets[n] else { return nil }
            return PlanItem(ex: e, sets: s.tkdLevel >= 2 ? 3 : 2, target: v + (s.adj[n] ?? 0), rest: 30)
        }
    }
    func countTkd(_ items: [PlanItem]) {
        guard s.tkd || items.contains(where: { Exercise.tkdNames.contains($0.ex.name) }),
              items.contains(where: { Exercise.tkdNames.contains($0.ex.name) }) else { return }
        s.tkdCount += 1
        if s.tkdCount >= 10 && s.tkdLevel < 3 { s.tkdLevel += 1; s.tkdCount = 0 }
    }
}
