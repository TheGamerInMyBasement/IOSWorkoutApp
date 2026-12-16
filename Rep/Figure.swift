import SwiftUI

enum Prop { case none, bar, table, chairL, chairR, wallR, wallL }

struct Motion {
    let a: [Double], b: [Double], prop: Prop

    // 7 joints (x, y) in 0...100: head, shoulder, elbow, wrist, hip, knee, foot
    static let poses: [String: ([Double], [Double])] = [
        "squat": ([50,14,50,27,60,35,70,32,50,56,51,74,50,92], [50,36,46,47,58,50,70,46,33,70,60,70,50,92]),
        "lunge": ([50,14,50,27,50,42,50,55,50,56,50,74,50,92], [50,28,50,40,50,52,50,62,48,64,66,70,66,92]),
        "pushup": ([13,47,22,52,22,67,23,82,56,66,73,73,90,82], [13,68,22,72,34,78,23,82,56,77,73,80,90,83]),
        "pike": ([27,66,32,56,29,70,25,85,52,34,64,62,78,88], [26,80,32,68,42,76,25,88,52,36,64,62,78,88]),
        "pull": ([48,20,50,30,54,20,56,8,50,55,50,72,50,88], [48,5,50,17,60,26,56,8,50,42,50,60,50,76]),
        "row": ([20,56,30,58,30,49,30,40,60,72,75,80,90,88], [22,44,32,46,42,56,30,40,60,66,75,77,90,88]),
        "plank": ([14,64,22,68,22,82,34,82,55,74,73,79,90,84], [14,62,22,66,22,82,34,82,55,71,73,78,90,84]),
        "legRaise": ([10,78,20,80,30,82,40,82,45,80,65,80,85,80], [10,78,20,80,30,82,40,82,45,80,45,58,45,36]),
        "tuck": ([10,78,20,80,30,82,40,82,45,80,60,62,72,74], [10,78,20,80,30,82,40,82,45,80,65,80,85,80]),
        "bridge": ([10,78,20,80,30,82,40,82,45,80,62,62,68,82], [10,78,20,80,30,82,40,82,45,60,64,58,68,82]),
        "superman": ([18,78,26,80,14,80,5,80,55,82,72,82,90,82], [18,70,26,74,14,68,6,66,55,80,72,74,88,68]),
        "dip": ([38,30,32,40,31,51,30,62,48,62,66,70,72,92], [38,44,32,54,42,56,30,62,48,74,66,78,72,92]),
        "wallhold": ([46,76,42,66,42,78,42,90,42,42,42,26,42,10], [46,76,42,66,42,78,42,90,43,42,43,26,43,10]),
        "wallsit": ([38,26,38,40,50,50,62,50,38,62,62,62,62,92], [38,26,38,40,50,51,62,51,38,62,62,62,62,92]),
        "calf": ([50,14,50,26,50,42,50,56,50,56,50,74,50,92], [50,10,50,22,50,38,50,52,50,52,50,70,50,88]),
        "climber": ([13,47,22,52,22,67,23,82,56,66,73,73,90,82], [13,47,22,52,22,67,23,82,56,66,42,70,50,82]),
        "jump": ([50,36,46,47,58,50,70,46,33,70,60,70,50,92], [50,4,50,16,50,30,50,44,50,44,50,60,50,76]),
        "hollow": ([18,72,28,76,15,66,7,60,50,80,68,74,86,66], [18,74,28,77,15,68,7,62,50,81,68,76,86,69]),
        "lever": ([10,58,20,62,42,72,34,86,45,62,65,62,88,62], [10,57,20,61,42,72,34,86,45,61,65,61,88,61]),
        "tuckLever": ([10,58,20,62,40,72,32,86,45,62,58,72,46,76], [10,57,20,61,40,72,32,86,45,61,58,71,46,75]),
        "oneLeg": ([10,58,20,62,40,72,32,86,45,62,58,72,46,76], [10,58,20,62,42,72,34,86,45,62,65,62,88,62]),
        "frog": ([12,66,22,62,30,72,26,86,48,56,34,66,52,68], [12,65,22,61,30,72,26,86,48,55,34,65,52,67]),
        "planche": ([8,44,18,50,20,66,20,82,55,64,73,73,90,82], [8,45,18,51,20,66,20,82,55,65,73,74,90,82]),
        "wrist": ([20,46,30,50,30,70,30,90,62,52,64,80,76,90], [12,54,26,56,28,74,30,90,52,56,60,80,72,90]),
        "hspu": ([46,76,42,66,42,78,42,90,42,42,42,26,42,10], [46,90,42,80,54,84,42,90,42,56,42,40,42,24]),
        "hang": ([48,20,50,30,54,20,56,8,50,55,50,72,50,88], [48,21,50,31,54,21,56,8,50,56,50,73,50,88]),
        "tuckFl": ([22,28,32,30,32,19,32,8,50,32,58,40,46,44], [22,29,32,31,32,19,32,8,50,33,58,41,46,45]),
        "tuckFl2": ([20,28,32,30,32,19,32,8,50,30,62,36,52,40], [20,29,32,31,32,19,32,8,50,31,62,37,52,41]),
        "fl": ([22,28,32,30,32,19,32,8,52,30,70,30,90,30], [22,29,32,31,32,19,32,8,52,31,70,31,90,31]),
        "tuckPl": ([14,58,24,60,26,74,26,86,44,60,56,68,44,70], [14,57,24,59,26,74,26,86,44,59,56,67,44,69]),
        "tuckPl2": ([12,56,22,58,25,72,25,86,46,58,60,60,44,66], [12,55,22,57,25,72,25,86,46,57,60,59,44,65]),
        "planchePl": ([10,58,22,62,25,75,26,86,48,62,68,62,90,62], [10,57,22,61,25,75,26,86,48,61,68,61,90,61]),
        "pseudo": ([8,44,18,50,20,66,20,82,55,64,73,73,90,82], [8,62,18,68,30,76,20,82,55,76,73,80,90,83]),
        "lsit": ([40,32,40,44,41,65,41,86,40,70,62,70,84,70], [40,33,40,45,41,65,41,86,40,71,62,71,84,71]),
        "vsit": ([40,32,40,44,41,65,41,86,40,70,58,56,76,42], [40,33,40,45,41,65,41,86,40,71,58,57,76,43]),
        "dragon": ([14,78,24,76,14,86,24,90,30,50,34,32,36,14], [14,78,24,76,14,86,24,90,48,68,66,64,86,60]),
        "flag": ([24,38,34,42,36,32,34,22,56,44,74,44,90,44], [24,37,34,41,36,31,34,21,56,43,74,43,90,43])
    ]

    static func style(for e: Exercise) -> Motion {
        let n = e.name.lowercased()
        func has(_ k: String...) -> Bool { k.contains { n.contains($0) } }
        var key = "plank"
        var prop = Prop.none
        if has("advanced tuck front") { key = "tuckFl2"; prop = .bar }
        else if has("tuck front") { key = "tuckFl"; prop = .bar }
        else if has("front lever") { key = "fl"; prop = .bar }
        else if has("advanced tuck planche") { key = "tuckPl2" }
        else if has("tuck planche") { key = "tuckPl" }
        else if has("straddle planche", "full planche") { key = "planchePl" }
        else if has("pseudo planche") { key = "pseudo" }
        else if has("l-sit") { key = "lsit" }
        else if has("v-sit") { key = "vsit" }
        else if has("dragon flag") { key = "dragon" }
        else if has("human flag") { key = "flag"; prop = .wallL }
        else if has("muscle-up") { key = "pull"; prop = .bar }
        else if has("freestanding") { key = "wallhold" }
        else if has("shrimp", "pistol") { key = "squat" }
        else if has("one-arm push") { key = "pushup" }
        else if has("tuck elbow") { key = "tuckLever" }
        else if has("one-leg") { key = "oneLeg" }
        else if has("elbow lever") { key = "lever" }
        else if has("frog") { key = "frog" }
        else if has("planche") { key = "planche" }
        else if has("wrist") { key = "wrist" }
        else if has("handstand push") { key = "hspu"; prop = .wallR }
        else if has("dead hang") { key = "hang"; prop = .bar }
        else if has("chin", "pull-up") { key = "pull"; prop = .bar }
        else if has("row", "curl") { key = "row"; prop = .table }
        else if has("pike") { key = "pike" }
        else if has("handstand") { key = "wallhold"; prop = .wallR }
        else if has("push-up") { key = "pushup" }
        else if has("dips") { key = "dip"; prop = .chairL }
        else if has("bulgarian", "step-up") { key = "lunge"; prop = .chairR }
        else if has("lunge") { key = "lunge" }
        else if has("jump") { key = "jump" }
        else if has("wall sit") { key = "wallsit"; prop = .wallL }
        else if has("squat") { key = "squat" }
        else if has("bridge") { key = "bridge" }
        else if has("calf") { key = "calf" }
        else if has("mountain") { key = "climber" }
        else if has("superman", "arch", "snow angel", "prone") { key = "superman" }
        else if has("hollow", "flutter", "v-up") { key = "hollow" }
        else if has("leg raises") { key = "legRaise" }
        else if has("knee raises", "dead bug", "bicycle", "reverse crunch") { key = "tuck" }
        if key == "plank" {
            if has("stance") { key = "squat" }
            else if has("kick", "chamber") { key = "lunge" }
            else if has("block", "punch", "shadow", "footwork", "shuffle", "hops", "bounds", "sparring", "jab", "pivot", "slide", "weave", "circle", "feint", "ring", "boxing", "bounce") { key = "climber" }
        }
        let p = poses[key] ?? poses["plank"]!
        return Motion(a: p.0, b: p.1, prop: prop)
    }
}

struct Figure: Shape {
    var t: CGFloat
    let a: [Double]
    let b: [Double]
    var animatableData: CGFloat {
        get { t }
        set { t = newValue }
    }
    func path(in r: CGRect) -> Path {
        func pt(_ i: Int) -> CGPoint {
            let x = (a[i * 2] + (b[i * 2] - a[i * 2]) * Double(t)) / 100
            let y = (a[i * 2 + 1] + (b[i * 2 + 1] - a[i * 2 + 1]) * Double(t)) / 100
            return CGPoint(x: r.minX + x * r.width, y: r.minY + y * r.height)
        }
        let h = pt(0), s = pt(1), e = pt(2), w = pt(3), hp = pt(4), k = pt(5), f = pt(6)
        var p = Path()
        p.move(to: s); p.addLine(to: hp); p.addLine(to: k); p.addLine(to: f)
        p.move(to: s); p.addLine(to: e); p.addLine(to: w)
        let rad = r.width * 0.055
        p.addEllipse(in: CGRect(x: h.x - rad, y: h.y - rad, width: rad * 2, height: rad * 2))
        return p
    }
}

struct PropShape: Shape {
    let prop: Prop
    func path(in r: CGRect) -> Path {
        func q(_ x: Double, _ y: Double) -> CGPoint { CGPoint(x: r.minX + x * r.width, y: r.minY + y * r.height) }
        var p = Path()
        p.move(to: q(0.04, 0.93)); p.addLine(to: q(0.96, 0.93))
        switch prop {
        case .none: break
        case .bar:
            p.move(to: q(0.25, 0.93)); p.addLine(to: q(0.25, 0.06)); p.addLine(to: q(0.75, 0.06)); p.addLine(to: q(0.75, 0.93))
        case .table:
            p.move(to: q(0.10, 0.40)); p.addLine(to: q(0.38, 0.40))
            p.move(to: q(0.12, 0.40)); p.addLine(to: q(0.12, 0.93))
            p.move(to: q(0.36, 0.40)); p.addLine(to: q(0.36, 0.93))
        case .chairL:
            p.move(to: q(0.18, 0.62)); p.addLine(to: q(0.34, 0.62))
            p.move(to: q(0.20, 0.62)); p.addLine(to: q(0.20, 0.93))
            p.move(to: q(0.32, 0.62)); p.addLine(to: q(0.32, 0.93))
        case .chairR:
            p.move(to: q(0.68, 0.72)); p.addLine(to: q(0.90, 0.72))
            p.move(to: q(0.70, 0.72)); p.addLine(to: q(0.70, 0.93))
            p.move(to: q(0.88, 0.72)); p.addLine(to: q(0.88, 0.93))
        case .wallR:
            p.move(to: q(0.62, 0.04)); p.addLine(to: q(0.62, 0.93))
        case .wallL:
            p.move(to: q(0.33, 0.04)); p.addLine(to: q(0.33, 0.93))
        }
        return p
    }
}

enum Painter {
    static func pt(_ a: [Double], _ b: [Double], _ i: Int, _ t: Double, _ s: CGSize) -> CGPoint {
        let x = (a[i * 2] + (b[i * 2] - a[i * 2]) * t) / 100
        let y = (a[i * 2 + 1] + (b[i * 2 + 1] - a[i * 2 + 1]) * t) / 100
        return CGPoint(x: x * Double(s.width), y: y * Double(s.height))
    }
    static func line(_ ctx: inout GraphicsContext, _ pts: [CGPoint], _ w: CGFloat, _ c: Color) {
        var p = Path()
        p.move(to: pts[0])
        for q in pts.dropFirst() { p.addLine(to: q) }
        ctx.stroke(p, with: .color(c), style: StrokeStyle(lineWidth: w, lineCap: .round, lineJoin: .round))
    }
    static func dot(_ ctx: inout GraphicsContext, _ c: CGPoint, _ r: CGFloat, _ col: Color) {
        ctx.fill(Path(ellipseIn: CGRect(x: c.x - r, y: c.y - r, width: r * 2, height: r * 2)), with: .color(col))
    }
    static func draw(_ ctx: inout GraphicsContext, size s: CGSize, m: Motion, t: Double, color: Color, ghosts: Bool = true) {
        let k = s.width / 300
        let rect = CGRect(origin: .zero, size: s)
        func joints(_ tt: Double) -> [CGPoint] { (0..<7).map { pt(m.a, m.b, $0, tt, s) } }
        // floor shadow and props
        ctx.fill(Path(ellipseIn: CGRect(x: s.width * 0.18, y: s.height * 0.915, width: s.width * 0.64, height: s.height * 0.03)), with: .color(Color.white.opacity(0.09)))
        ctx.stroke(PropShape(prop: m.prop).path(in: rect), with: .color(Color.mut.opacity(0.75)),
                   style: StrokeStyle(lineWidth: 5 * k, lineCap: .round, lineJoin: .round))
        // ghosts of the start and end positions show the full range of motion
        if ghosts {
            for g in [0.0, 1.0] {
                let j = joints(g)
                line(&ctx, [j[1], j[4], j[5], j[6]], 4 * k, color.opacity(0.2))
                line(&ctx, [j[1], j[2], j[3]], 4 * k, color.opacity(0.2))
            }
        }
        let j = joints(t)
        let off = CGPoint(x: -s.width * 0.028, y: s.height * 0.012)
        let far = color.opacity(0.4)
        line(&ctx, [j[1], j[2], j[3]].map { CGPoint(x: $0.x + off.x, y: $0.y + off.y) }, 12 * k, far)
        line(&ctx, [j[4], j[5], j[6]].map { CGPoint(x: $0.x + off.x, y: $0.y + off.y) }, 15 * k, far)
        line(&ctx, [j[1], j[4]], 26 * k, color)                  // torso
        line(&ctx, [j[4], j[5], j[6]], 16 * k, color)            // near leg
        line(&ctx, [j[1], j[2], j[3]], 13 * k, color)            // near arm
        dot(&ctx, j[2], 6.5 * k, Color.white.opacity(0.35))      // elbow
        dot(&ctx, j[5], 7.5 * k, Color.white.opacity(0.35))      // knee
        dot(&ctx, j[3], 7 * k, Color.white)                      // hand
        dot(&ctx, j[6], 8 * k, Color.white)                      // foot
        line(&ctx, [j[1], j[0]], 9 * k, color)                   // neck
        dot(&ctx, j[0], s.width * 0.062, Color.white)            // head
    }
}

struct FigureView: View {
    let ex: Exercise
    var body: some View {
        let m = Motion.style(for: ex)
        TimelineView(.animation) { tl in
            let secs = tl.date.timeIntervalSinceReferenceDate
            let period = ex.hold ? 3.2 : 1.8
            let phase = secs.truncatingRemainder(dividingBy: period) / period
            let t = 0.5 - 0.5 * cos(phase * 2 * Double.pi)
            Canvas { ctx, size in
                Painter.draw(&ctx, size: size, m: m, t: t, color: ex.muscle.color)
            }
        }
        .aspectRatio(1, contentMode: .fit)
    }
}

struct PoseThumb: View {
    let ex: Exercise
    let end: Bool
    var body: some View {
        let m = Motion.style(for: ex)
        Canvas { ctx, size in
            Painter.draw(&ctx, size: size, m: m, t: end ? 1 : 0, color: ex.muscle.color, ghosts: false)
        }
        .aspectRatio(1, contentMode: .fit)
    }
}

enum Steps {
    static let table: [String: [String]] = [
        "Wrist prep": ["Kneel on the floor and place your palms flat, fingers pointing forward.",
                       "Rock your weight slowly forward over your hands, then back. Keep your palms pressed down.",
                       "Turn your fingers out to the sides, then back toward your knees, repeating the slow rocking each time.",
                       "Finish with gentle wrist circles. Stay pain-free the whole time."],
        "Plank": ["Place your forearms on the floor with elbows under your shoulders.",
                  "Squeeze your glutes and abs so your body makes one straight line.",
                  "Keep your neck long and breathe. Stop when your hips sag."],
        "Push-ups": ["Hands under your shoulders, body in a straight line.",
                     "Lower until your chest almost touches the floor, elbows about 45 degrees from your body.",
                     "Press the floor away until your arms are straight."],
        "Pull-ups": ["Hang from the bar with straight arms and shoulders pulled down.",
                     "Pull your elbows toward your ribs until your chin passes the bar.",
                     "Lower slowly to a full hang."],
        "Chin-up": ["Grip the bar with your palms facing you.",
                    "Pull until your chin passes the bar.",
                    "Lower slowly to a full hang."],
        "Squat": ["Stand with feet shoulder width apart and chest up.",
                  "Sit your hips back and down with knees over your toes.",
                  "Stand by pushing through your whole foot."],
        "Pike push-ups": ["Start in an upside-down V with your hips high.",
                          "Bend your elbows and lower your head toward the floor between your hands.",
                          "Press back up to the V."],
        "Wall handstand hold": ["Place your hands a hand-width from the wall.",
                                "Walk or kick up until your belly faces the wall.",
                                "Push tall through your shoulders and hold. Come down safely, one foot at a time."],
        "Planche lean": ["Start in a high plank.",
                         "Lean your shoulders forward past your hands with locked elbows.",
                         "Push the floor away and hold with a straight body."],
        "Frog stand": ["Squat with your hands flat on the floor.",
                       "Place your knees on the backs of your upper arms.",
                       "Lean forward until your feet float, and hold."],
        "Tuck elbow lever": ["Hands on the floor, fingers pointing out or back.",
                             "Tuck your elbows into your belly, just above the hips.",
                             "Lean forward until your feet lift, knees tucked."],
        "Elbow lever": ["Hands on the floor, fingers pointing out or back.",
                        "Tuck your elbows into your belly, just above the hips.",
                        "Lean forward, lift the feet, then extend your legs into a flat body."],
        "Hollow body hold": ["Lie on your back with your arms overhead.",
                             "Press your lower back into the floor.",
                             "Lift your shoulders and legs and hold the shape."],
        "Dead hang": ["Grip the bar with straight arms.",
                      "Pull your shoulders down away from your ears.",
                      "Hold and breathe."],
        "L-sit": ["Press down on the floor with straight arms.",
                  "Lift your hips and legs off the floor.",
                  "Keep your legs straight and level."]
    ]
}

struct HandShape: Shape {
    func path(in r: CGRect) -> Path {
        var p = Path()
        let w = r.width, h = r.height
        p.addRoundedRect(in: CGRect(x: r.minX + w * 0.1, y: r.minY + h * 0.45, width: w * 0.8, height: h * 0.5), cornerSize: CGSize(width: 6, height: 6))
        for i in 0..<4 {
            let x = r.minX + w * (0.18 + 0.21 * CGFloat(i))
            let top = r.minY + h * ((i == 1 || i == 2) ? 0.0 : 0.1)
            p.move(to: CGPoint(x: x, y: r.minY + h * 0.45))
            p.addLine(to: CGPoint(x: x, y: top))
        }
        p.move(to: CGPoint(x: r.minX + w * 0.1, y: r.minY + h * 0.72))
        p.addLine(to: CGPoint(x: r.minX - w * 0.08, y: r.minY + h * 0.52))
        return p
    }
}

struct HandGlyph: View {
    let angle: Double
    let label: String
    var body: some View {
        VStack(spacing: 6) {
            ZStack {
                RoundedRectangle(cornerRadius: 12).fill(Color.card2)
                HandShape()
                    .stroke(Color.ac, style: StrokeStyle(lineWidth: 4, lineCap: .round, lineJoin: .round))
                    .frame(width: 30, height: 38)
                    .rotationEffect(.degrees(angle))
            }
            .frame(height: 64)
            Text(label).font(.caption2).foregroundColor(.mut).multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
    }
}

struct TutorialSheet: View {
    let ex: Exercise
    @Environment(\.dismiss) var dismiss

    var meta: String {
        var s = ex.muscle.rawValue.capitalized + " · " + (ex.hold ? "timed hold" : "reps")
        if let g = ex.gear { s += " · needs " + g.rawValue.lowercased() }
        return s
    }
    var steps: [String] { Steps.table[ex.name] ?? [ex.cue] }
    var showThumbs: Bool { !ex.hold || ex.name == "Wrist prep" }

    func thumb(_ label: String, _ end: Bool) -> some View {
        VStack(spacing: 6) {
            PoseThumb(ex: ex, end: end).frame(height: 130)
                .frame(maxWidth: .infinity).background(Color.card, in: RoundedRectangle(cornerRadius: 18))
            Text(label).font(.caption.weight(.bold)).foregroundColor(.mut)
        }
    }

    var handRow: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Hand positions").font(.headline)
            HStack(spacing: 10) {
                HandGlyph(angle: 0, label: "Fingers forward")
                HandGlyph(angle: 90, label: "Fingers out")
                HandGlyph(angle: 180, label: "Fingers back")
                VStack(spacing: 6) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 12).fill(Color.card2)
                        Image(systemName: "arrow.triangle.2.circlepath").font(.title2).foregroundColor(Color.ac)
                    }.frame(height: 64)
                    Text("Wrist circles").font(.caption2).foregroundColor(.mut)
                }
                .frame(maxWidth: .infinity)
            }
            Text("Rock forward and back in each position for 5 to 8 slow reps. Go gently with fingers back.")
                .font(.footnote).foregroundColor(.mut)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                Text(ex.name).font(.system(size: 28, weight: .heavy, design: .rounded)).multilineTextAlignment(.center).padding(.top, 24)
                FigureView(ex: ex).frame(height: 320)
                    .frame(maxWidth: .infinity).background(Color.card, in: RoundedRectangle(cornerRadius: 24))
                if showThumbs {
                    HStack(spacing: 12) {
                        thumb("Start", false)
                        thumb("End", true)
                    }
                }
                VStack(alignment: .leading, spacing: 10) {
                    Text("How to do it").font(.headline)
                    ForEach(steps.indices, id: \.self) { i in
                        HStack(alignment: .top, spacing: 10) {
                            Text("\(i + 1)").font(.footnote.bold()).frame(width: 24, height: 24)
                                .background(Color.ac, in: Circle()).foregroundColor(Color.bg)
                            Text(steps[i])
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                if ex.name == "Wrist prep" { handRow }
                Text(meta).foregroundColor(.mut)
                Button("Got it") { dismiss() }.buttonStyle(.borderedProminent)
            }
            .padding(20)
        }
        .background(Color.bg.ignoresSafeArea())
    }
}
