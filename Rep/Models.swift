import SwiftUI

extension Color {
    init(hex: UInt) {
        self.init(red: Double((hex >> 16) & 255) / 255, green: Double((hex >> 8) & 255) / 255, blue: Double(hex & 255) / 255)
    }
    static let bg = Color(hex: 0x000000)
    static let card = Color(hex: 0x121214)
    static let card2 = Color(hex: 0x202024)
    static var ac: Color { Theme.current.color }
    static let mut = Color(hex: 0x8E8E93)
}

enum Muscle: String, Codable, CaseIterable {
    case core, back, shoulders, legs, biceps, triceps, skill, chest
    var color: Color {
        switch self {
        case .core: return Color(hex: 0xFFB454)
        case .back: return Color(hex: 0x5AD1C4)
        case .shoulders: return Color(hex: 0xB28CFF)
        case .legs: return Color(hex: 0xFF7A8A)
        case .biceps: return Color(hex: 0x6FB1FF)
        case .triceps: return Color(hex: 0xFFD166)
        case .skill: return Color(hex: 0xFF9F43)
        case .chest: return Color(hex: 0xFF6B9D)
        }
    }
}

enum Gear: String, Codable, CaseIterable, Hashable {
    case bar = "Pull-up bar", table = "Sturdy table", chair = "Chair", wall = "Free wall"
}

struct Exercise: Identifiable, Hashable {
    let name: String, muscle: Muscle, hold: Bool, gear: Gear?, hard: Bool, cue: String
    static let absNames: Set<String> = ["Leg raises", "Knee raises", "Mountain climbers", "Bicycle crunches", "V-up", "Flutter kicks", "Reverse crunch", "Hollow rocks"]
    var id: String { name }
    init(_ n: String, _ m: Muscle, hold: Bool = false, gear: Gear? = nil, hard: Bool = false, _ cue: String) {
        name = n; muscle = m; self.hold = hold; self.gear = gear; self.hard = hard; self.cue = cue
    }
    static let all: [Exercise] = base + tkdList
    static let base: [Exercise] = [
        Exercise("Plank", .core, hold: true, "Squeeze glutes, ribs down, straight line"),
        Exercise("Side plank", .core, hold: true, "Stack feet, lift hips, don’t sag"),
        Exercise("Hollow body hold", .core, hold: true, hard: true, "Low back glued to floor, legs low"),
        Exercise("Leg raises", .core, hard: true, "Go slow, don’t swing"),
        Exercise("Knee raises", .core, "Curl the pelvis up, not just the knees"),
        Exercise("Mountain climbers", .core, hold: true, "Hips low, drive knees fast"),
        Exercise("Bicycle crunches", .core, "Rotate the ribs, elbow to opposite knee"),
        Exercise("Dead bug", .core, "Press low back down, move slowly"),
        Exercise("V-up", .core, hard: true, "Reach hands to toes, lower with control"),
        Exercise("Flutter kicks", .core, hold: true, "Small fast kicks, back flat"),
        Exercise("Australian row", .back, gear: .table, "Body straight, pull chest to the table"),
        Exercise("Bodyweight row (table)", .back, gear: .table, "Elbows back, squeeze shoulder blades"),
        Exercise("Arch body hold", .back, hold: true, "Face down, lift chest and legs"),
        Exercise("Superman hold", .back, hold: true, "Reach long, glutes tight"),
        Exercise("Reverse snow angel", .back, "Face down, sweep arms slowly"),
        Exercise("Pike push-ups", .shoulders, "Hips high, head toward the floor"),
        Exercise("Elevated pike push-ups", .shoulders, gear: .chair, hard: true, "Feet on chair, head between hands"),
        Exercise("Wall handstand hold", .shoulders, hold: true, gear: .wall, hard: true, "Belly to wall, push tall"),
        Exercise("Shoulder tap push-ups", .shoulders, hard: true, "Hips still, tap slowly"),
        Exercise("Pike push-up negatives", .shoulders, "Lower for 4 seconds, stand back up"),
        Exercise("Squat", .legs, "Knees out, chest up"),
        Exercise("Jump squat", .legs, hard: true, "Land softly, reset each rep"),
        Exercise("Lunge", .legs, "Front knee over toes, torso tall"),
        Exercise("Reverse lunge", .legs, "Step back, drop the knee, push through heel"),
        Exercise("Wall sit", .legs, hold: true, gear: .wall, "Thighs parallel, back flat on wall"),
        Exercise("Glute bridge", .legs, "Drive hips up, squeeze at the top"),
        Exercise("Single leg glute bridge", .legs, hard: true, "Keep hips level"),
        Exercise("Step-up (chair)", .legs, gear: .chair, "Push through the heel, no jump"),
        Exercise("Bulgarian split squat", .legs, gear: .chair, hard: true, "Back foot on chair, drop straight down"),
        Exercise("Calf raises", .legs, "Full stretch, pause at the top"),
        Exercise("Chin-up", .biceps, gear: .bar, hard: true, "Palms toward you, chin over the bar"),
        Exercise("Bodyweight curl (table edge)", .biceps, gear: .table, hard: true, "Hold the edge, curl chest to hands"),
        Exercise("Australian row (underhand)", .biceps, gear: .table, "Palms up, elbows tight"),
        Exercise("Diamond push-up", .triceps, hard: true, "Hands under chest, elbows in"),
        Exercise("Close grip push-up", .triceps, "Elbows hug the ribs"),
        Exercise("Bench dips (chair)", .triceps, gear: .chair, "Hips close to chair, elbows back"),
        Exercise("Tricep push-ups", .triceps, hard: true, "Elbows skim ribs, full lockout"),
        Exercise("Pike push-up hold", .triceps, hold: true, "Hold the bottom of a pike push-up"),
        Exercise("Push-ups", .chest, "Body straight, chest to the floor"),
        Exercise("Incline push-ups", .chest, gear: .chair, "Hands on the chair, body in one line"),
        Exercise("Wide push-ups", .chest, "Hands wider than shoulders, elbows out a little"),
        Exercise("Decline push-ups", .chest, gear: .chair, hard: true, "Feet on the chair, keep hips up"),
        Exercise("Archer push-ups", .chest, hard: true, "Shift to one side, other arm stays straight"),
        Exercise("Reverse crunch", .core, "Curl your hips off the floor slowly"),
        Exercise("Hollow rocks", .core, hard: true, "Hold the hollow shape and rock"),
        Exercise("Plank shoulder taps", .core, "Hips still, tap one shoulder at a time"),
        Exercise("Knee push-ups", .chest, "Knees down, straight line to your head"),
        Exercise("Tempo push-ups", .chest, "3 seconds down, then press up"),
        Exercise("Clap push-ups", .chest, hard: true, "Push hard, clap, land with soft elbows"),
        Exercise("Chin-up negatives", .biceps, gear: .bar, "Start at the top, lower for 4 seconds"),
        Exercise("Chin-up hold", .biceps, hold: true, gear: .bar, hard: true, "Chin over the bar, hold tight"),
        Exercise("Scapular pull-ups", .back, gear: .bar, "Arms straight, pull shoulders down"),
        Exercise("Prone Y raise", .back, "Face down, lift arms in a Y"),
        Exercise("Bench dips hold (chair)", .triceps, hold: true, gear: .chair, "Hold halfway down, elbows back"),
        Exercise("Pike push-up iso", .shoulders, hold: true, hard: true, "Hold halfway, head just off the floor"),
        Exercise("Sumo squat", .legs, "Wide stance, toes out"),
        Exercise("Cossack squat", .legs, hard: true, "Sit to one side, other leg straight"),
        Exercise("Side lunge", .legs, "Step wide and sit into one hip"),
        Exercise("Walking lunge", .legs, "Step through, torso tall"),
        Exercise("Tuck jump", .legs, hard: true, "Knees up, land softly"),
        Exercise("Glute bridge march", .legs, "Hips up, lift one foot at a time"),
        Exercise("Dead hang", .back, hold: true, gear: .bar, "Shoulders down, squeeze the bar"),
        Exercise("Wrist prep", .skill, hold: true, "Fingers back, rock forward slowly"),
        Exercise("Planche lean", .skill, hold: true, hard: true, "Shoulders past hands, arms locked"),
        Exercise("Frog stand", .skill, hold: true, hard: true, "Knees on upper arms, lean forward"),
        Exercise("Tuck elbow lever", .skill, hold: true, hard: true, "Elbows in belly, knees tucked, feet float"),
        Exercise("One-leg elbow lever", .skill, hold: true, hard: true, "One leg tucked, one leg reaching out"),
        Exercise("Elbow lever", .skill, hold: true, hard: true, "Body flat like a table on your elbows"),
        Exercise("Handstand push-up negatives", .skill, hard: true, "Kick up, lower slowly for 5 seconds"),
        Exercise("Wall handstand push-up", .skill, hard: true, "Head to the floor, press back to lockout"),
        Exercise("Pseudo planche push-ups", .skill, hard: true, "Hands by the hips, lean forward, push-up from there"),
        Exercise("Tuck planche", .skill, hold: true, hard: true, "Knees tucked, arms locked, lean until the feet float"),
        Exercise("Advanced tuck planche", .skill, hold: true, hard: true, "Flat back, hips level with the shoulders"),
        Exercise("Straddle planche", .skill, hold: true, hard: true, "Legs wide, body flat, arms locked"),
        Exercise("Full planche", .skill, hold: true, hard: true, "Straight body, shoulders forward, arms locked"),
        Exercise("One-arm push-up", .skill, hard: true, "Feet wide, body square, lower with control"),
        Exercise("Freestanding handstand", .skill, hold: true, hard: true, "Stack wrists, shoulders, hips and feet"),
        Exercise("Pull-ups", .skill, gear: .bar, hard: true, "Full hang to chin over the bar"),
        Exercise("Explosive pull-ups", .skill, gear: .bar, hard: true, "Pull fast so your chest reaches the bar"),
        Exercise("Muscle-up", .skill, gear: .bar, hard: true, "Pull high, turn over the bar, press out"),
        Exercise("Tuck front lever", .skill, hold: true, gear: .bar, hard: true, "Back flat, knees to chest, arms straight"),
        Exercise("Advanced tuck front lever", .skill, hold: true, gear: .bar, hard: true, "Hips open, back flat, arms straight"),
        Exercise("Front lever", .skill, hold: true, gear: .bar, hard: true, "Body straight and level, arms locked"),
        Exercise("Shrimp squat", .skill, hard: true, "Hold your back foot, lower the knee to the floor"),
        Exercise("Pistol squat", .skill, hard: true, "One leg out front, sit down slowly"),
        Exercise("L-sit", .skill, hold: true, hard: true, "Press down, legs straight and level"),
        Exercise("V-sit", .skill, hold: true, hard: true, "Lift the legs above the hips, lean back"),
        Exercise("Tuck dragon flag", .skill, hard: true, "Shoulders on the floor, tuck the knees, lower slowly"),
        Exercise("Dragon flag", .skill, hard: true, "Body straight, lower as one piece"),
        Exercise("Human flag", .skill, hold: true, gear: .bar, hard: true, "Push with the bottom arm, pull with the top")
    ]
}

enum DayType: String {
    case push, pull, legs, core, full, abs, upper, arms
    var title: String {
        switch self {
        case .push: return "Push day"
        case .pull: return "Pull day"
        case .legs: return "Leg day"
        case .core: return "Core day"
        case .full: return "Full body"
        case .abs: return "Abs day"
        case .upper: return "Upper body"
        case .arms: return "Arm day"
        }
    }
    var sub: String {
        switch self {
        case .push: return "Chest, shoulders, triceps"
        case .pull: return "Back and biceps"
        case .legs: return "Lower body"
        case .core: return "Abs and stability"
        case .full: return "A bit of everything"
        case .abs: return "Dynamic ab work"
        case .upper: return "Chest, back, shoulders, arms"
        case .arms: return "Biceps and triceps"
        }
    }
    var short: String {
        switch self {
        case .push: return "PU"
        case .pull: return "PL"
        case .legs: return "LG"
        case .core: return "CR"
        case .full: return "FB"
        case .abs: return "AB"
        case .upper: return "UB"
        case .arms: return "AR"
        }
    }
    var template: [(Muscle, Int)] {
        switch self {
        case .push: return [(.chest, 2), (.shoulders, 2), (.triceps, 1), (.core, 1)]
        case .pull: return [(.back, 3), (.biceps, 2), (.core, 1)]
        case .legs: return [(.legs, 5), (.core, 1)]
        case .core: return [(.core, 6)]
        case .abs: return [(.core, 6)]
        case .upper: return [(.chest, 2), (.back, 2), (.shoulders, 1), (.biceps, 1), (.triceps, 1)]
        case .arms: return [(.biceps, 3), (.triceps, 3)]
        case .full: return [(.legs, 1), (.back, 1), (.chest, 1), (.shoulders, 1), (.triceps, 1), (.biceps, 1), (.core, 1)]
        }
    }
}

enum Goal: String, Codable, CaseIterable, Hashable {
    case balanced = "Balanced", upper = "Upper body", abs = "Abs and core"
    var cycle: [DayType] {
        switch self {
        case .balanced: return [.push, .pull, .legs, .core, .full]
        case .upper: return [.push, .pull, .core, .push, .pull]
        case .abs: return [.core, .legs, .core, .pull, .core]
        }
    }
}

struct Profile: Codable, Equatable {
    var level = 1
    var goal: Goal = .balanced
    var days = 4
    var gear: Set<Gear> = [.table, .chair, .wall]
}

struct SetLog: Codable, Identifiable {
    var id = UUID()
    var date: Date
    var name: String
    var value: Int
    var target: Int
    var hold: Bool
}

struct PlanItem: Identifiable {
    let ex: Exercise
    let sets: Int, target: Int, rest: Int
    var id: String { ex.name }
}

struct Plan: Identifiable {
    var id = UUID()
    let type: DayType
    let items: [PlanItem]
    var custom = false
    var title: String? = nil
    var sub: String? = nil
    var titleText: String { title ?? type.title }
    var subText: String { sub ?? type.sub }
    var minutes: Int {
        var sec = 0
        for it in items { sec += it.sets * ((it.ex.hold ? it.target : it.target * 3) + it.rest) }
        return max(1, sec / 60)
    }
}

struct Seeded: RandomNumberGenerator {
    var s: UInt64
    mutating func next() -> UInt64 {
        s &+= 0x9E3779B97F4A7C15
        var z = s
        z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
        return z ^ (z >> 31)
    }
}

struct CustomItem: Codable, Hashable { var name: String; var sets: Int; var target: Int }
struct CustomWeek: Codable { var start: Date; var days: [Int: [CustomItem]] }

enum Theme: String, Codable, CaseIterable {
    case blue, green, orange, pink, purple, red, mono
    static var current: Theme = .blue
    var color: Color {
        switch self {
        case .blue: return Color(hex: 0x4C9AFF)
        case .green: return Color(hex: 0x34D399)
        case .orange: return Color(hex: 0xFF9F43)
        case .pink: return Color(hex: 0xFF6B9D)
        case .purple: return Color(hex: 0xA78BFA)
        case .red: return Color(hex: 0xFF5A5F)
        case .mono: return Color(hex: 0xF2F2F7)
        }
    }
}
