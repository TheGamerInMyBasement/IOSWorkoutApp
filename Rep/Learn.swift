import SwiftUI

struct Lesson: Identifiable {
    let id: String
    let topic: String
    let mins: Int
    let body: String
    let points: [String]
}

enum Learn {
    static func L(_ t: String, _ topic: String, _ mins: Int, _ body: String, _ pts: [String]) -> Lesson {
        Lesson(id: t, topic: topic, mins: mins, body: body, points: pts)
    }
    static let topics = ["Basics", "Strength", "Skills", "Core", "Mobility", "Recovery", "Fuel", "Mindset"]

    static let tips = [
        "Squeeze your glutes in every plank. It protects your back.",
        "Lower slowly. The way down builds as much strength as the way up.",
        "Stop a set one or two reps before you fail.",
        "Warm up your wrists before any skill work.",
        "Shorter holds with more sets beat one long shaky hold.",
        "Rest days are when you actually get stronger.",
        "Film or photograph yourself monthly. Progress is easy to miss day to day.",
        "Exhale on the hardest part of the rep.",
        "Straight arms, locked elbows, shoulders pushed away from the ears.",
        "Drink water before you feel thirsty.",
        "Three average workouts a week beat one heroic one.",
        "Look at the floor ahead of you in a handstand, not at your hands.",
        "Hollow body shape is the secret behind almost every skill.",
        "If a move hurts a joint, back off and make it easier."
    ]

    static let all: [Lesson] = [
        L("What is calisthenics?", "Basics", 2, "Calisthenics is strength training with your own bodyweight. You can’t add plates, so you get stronger by changing leverage, tempo and reps. That makes it free, flexible and doable anywhere with just a floor, a wall and a bar.", ["No gym needed", "Make moves harder, not heavier", "Skills like handstands and levers grow from the same basics"]),
        L("Progressive overload", "Basics", 2, "Muscles and tendons only adapt when you ask for a little more than last time. In calisthenics that means more reps, slower lowering, harder variations or shorter rests. Change one thing at a time.", ["Add one rep per set each week", "Lower for 3 to 4 seconds", "Move to a harder variation when you reach the top of your rep range"]),
        L("Your first month", "Basics", 3, "Train three full-body days a week with a rest day between them. Cover push, pull, legs and core each session. Finish every set with one or two reps left in the tank so your form stays clean.", ["Three days a week is plenty", "Learn the movements before chasing numbers", "Log every session so you can see progress"]),
        L("Push-ups, done right", "Strength", 2, "Hands under your shoulders, body in one straight line from head to heels, elbows about 45 degrees from your sides. Lower until your chest nearly touches the floor, then press the ground away.", ["Squeeze glutes and abs", "Elbows at 45 degrees, not flared", "Full range beats more half reps"]),
        L("Your first pull-up", "Strength", 3, "Pulling strength comes from hanging, rowing and lowering slowly. Build dead hangs, bodyweight rows and slow negatives, then move to chin-ups, then pull-ups.", ["Dead hang 3 × 30 seconds", "Negatives: jump up and lower for 5 seconds", "Rows train the same muscles at an easier angle"]),
        L("Single-leg strength", "Strength", 2, "Squats build a base, but single-leg moves fix imbalances and lead to pistol squats. Progress from reverse lunges to split squats, then shrimp squats and pistols.", ["Control the lowering", "Keep the knee tracking over the toes", "Hold a doorframe for balance at first"]),
        L("How to train skills", "Skills", 3, "Skills like planche or handstand are about practice quality. Train them early in the workout while you’re fresh, use short holds, rest 2 to 3 minutes between sets, and stop when your form breaks.", ["Quality over duration", "Practice about 3 times a week", "Move up only when you hit the goal cleanly"]),
        L("Wrists: the forgotten joint", "Skills", 2, "Handstands, planche and levers load your wrists heavily. Prepare them with gentle circles and rocks every session, and build up slowly over weeks.", ["Circles and rocks before every session", "Spread your fingers and press through the whole hand", "Stop if you feel sharp pain"]),
        L("Why straight arms matter", "Skills", 3, "Planche and levers need straight-arm strength in the shoulders and the tendons around the elbows. Those tendons adapt slowly, so keep holds short and add time gradually over months.", ["Short holds, many sets", "Rest days between skill sessions", "Patience prevents elbow pain"]),
        L("The hollow body", "Core", 2, "Lie on your back, press your lower back into the floor, and lift your shoulders and legs slightly. This shape shows up in handstands, levers and planche, so it’s worth mastering early.", ["Lower back stays on the floor", "Reach long with arms and legs", "Bend the knees to make it easier"]),
        L("Abs vs core", "Core", 2, "Abs bend your spine, like in crunches and leg raises. Your core also includes muscles that resist movement, like in planks. Train both for a strong, stable midsection.", ["Dynamic work: leg raises, V-ups", "Stability work: planks, dead bugs", "Mix both every week"]),
        L("Breathing and bracing", "Core", 2, "Brace your core as if you’re about to be tapped in the stomach. Exhale through the hardest part of a rep, and keep your ribs down so your lower back doesn’t arch.", ["Exhale on effort", "Ribs down, glutes tight", "Don’t hold your breath for long"]),
        L("Shoulder mobility", "Mobility", 2, "Healthy shoulders can reach overhead without your back arching. Wall slides, arm circles and hanging from a bar help open the shoulders up.", ["Wall slides 2 × 10", "Hang for 20 to 30 seconds", "Move slowly and never force the range"]),
        L("Hips and deep squats", "Mobility", 2, "Sit in a deep squat for a minute a day, holding a doorframe if needed. Add 90/90 hip switches and a couch stretch to open tight hips.", ["Deep squat hold for 1 minute", "90/90 switches 2 × 8", "Breathe slowly into the stretch"]),
        L("A 5-minute warm-up", "Mobility", 2, "Warm up before every session: arm circles, cat-cow, wrist rocks, bodyweight squats and a few slow push-ups. You’ll feel better and lower your injury risk.", ["Arm circles 10 each way", "Wrist rocks 10", "Squats 10 and slow push-ups 10"]),
        L("Sleep builds muscle", "Recovery", 2, "Most of your recovery happens while you sleep. Most people do best with 7 to 9 hours and a regular bedtime.", ["Keep a regular bedtime", "Screens off 30 minutes before bed", "Dark, cool room"]),
        L("Soreness vs pain", "Recovery", 2, "Dull muscle soreness a day or two after training is normal. Sharp pain or joint pain is not. Back off, rest, and see a doctor if it sticks around.", ["Soreness fades in 1 to 3 days", "Sharp joint pain means stop", "Rest days are part of the plan"]),
        L("Tendons are slow", "Recovery", 3, "Muscles adapt in weeks, but tendons take months. Skill work like levers and planche loads elbows and wrists hardest, so increase volume gradually and take an easier week every 6 to 8 weeks.", ["Add a little at a time", "Easier week every 6 to 8 weeks", "Elbow pain means ease off"]),
        L("Protein basics", "Fuel", 2, "Protein helps muscles repair. Spread it through the day with foods like eggs, chicken, fish, beans, yogurt or tofu. A doctor or dietitian can give advice that fits you personally.", ["Include protein at each meal", "Real food first", "Ask a professional for personal targets"]),
        L("Hydration", "Fuel", 1, "Drink water through the day, not just during workouts. Pale yellow pee is a good sign. Keep water nearby when you train.", ["Sip all day", "Drink more when it’s hot", "Don’t wait until you’re thirsty"]),
        L("Eating around workouts", "Fuel", 2, "Have a light meal one to three hours before training, and eat protein and carbs afterward. Avoid a huge meal right before you train.", ["Light snack if you’re hungry", "Protein plus carbs after", "Listen to your hunger"]),
        L("Consistency beats intensity", "Mindset", 2, "Three average workouts a week beat one heroic workout and then nothing. Make it easy to show up: pick set days, lay out your clothes, and start with just the warm-up.", ["Pick your days in advance", "Start small on low-energy days", "Streaks build momentum"]),
        L("Tracking progress", "Mindset", 2, "What you track improves. Log your reps, take a photo each month, and weigh yourself at the same time of day if you want to follow your weight.", ["Log every set", "Monthly photos", "Look at trends, not single days"]),
        L("Handling plateaus", "Mindset", 2, "Everyone stalls. Try an easier week, a new variation, better sleep, or slightly more food. Progress often returns after a short reset.", ["Take an easier week", "Change the variation", "Be patient: skills take months"])
    ]
}

struct LearnHome: View {
    @EnvironmentObject var store: Store
    @State var topic = "All"
    @State var sel: Lesson?
    @State var current: Plan?
    @State var library = false

    var tip: String {
        let i = Int(Calendar.current.startOfDay(for: Date()).timeIntervalSinceReferenceDate / 86400)
        let n = Learn.tips.count
        return Learn.tips[((i % n) + n) % n]
    }
    var lessons: [Lesson] { Learn.all.filter { topic == "All" || $0.topic == topic } }

    func stat(_ v: String, _ l: String) -> some View {
        VStack { Text(v).font(.title2.bold()); Text(l).font(.caption).foregroundColor(.mut) }
            .frame(maxWidth: .infinity).padding(14).background(Color.card, in: RoundedRectangle(cornerRadius: 16))
    }

    @ViewBuilder var todayCard: some View {
        if let p = store.plan(for: Date()) {
            VStack(alignment: .leading, spacing: 8) {
                Text("Today’s workout").font(.caption).foregroundColor(.mut)
                Text(p.titleText).font(.system(size: 28, weight: .heavy, design: .rounded))
                Text("\(p.items.count) exercises · about \(p.minutes) min").foregroundColor(.mut)
                Button { current = p } label: {
                    Text(store.isDone(Date()) ? "Train again" : "Start workout").font(.system(size: 17, weight: .heavy))
                        .frame(maxWidth: .infinity).padding(14)
                        .background(Color.ac, in: RoundedRectangle(cornerRadius: 14)).foregroundColor(Color.bg)
                }.padding(.top, 4)
            }
            .padding(18).frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.card, in: RoundedRectangle(cornerRadius: 22))
        } else {
            VStack(alignment: .leading, spacing: 6) {
                Text("Rest day").font(.system(size: 28, weight: .heavy, design: .rounded))
                Text("Recover well. Read something below, stretch, and sleep.").foregroundColor(.mut)
            }
            .padding(18).frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.card, in: RoundedRectangle(cornerRadius: 22))
        }
    }

    var chips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(["All"] + Learn.topics, id: \.self) { t in
                    Button { topic = t } label: {
                        Text(t).font(.subheadline.weight(.semibold)).padding(.horizontal, 14).padding(.vertical, 9)
                            .background(topic == t ? Color.ac : Color.card, in: Capsule())
                            .foregroundColor(topic == t ? Color.bg : Color.white)
                    }
                }
            }
        }
    }

    func row(_ l: Lesson) -> some View {
        let read = store.s.read.contains(l.id)
        return Button { sel = l } label: {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(l.topic).font(.caption.weight(.bold)).foregroundColor(Color.ac)
                    Text(l.id).font(.system(size: 17, weight: .semibold))
                    Text((l.body.components(separatedBy: ". ").first ?? l.body) + ".").font(.caption).foregroundColor(.mut).lineLimit(2).multilineTextAlignment(.leading)
                }
                Spacer()
                VStack(spacing: 4) {
                    Image(systemName: read ? "checkmark.circle.fill" : "chevron.right").foregroundColor(read ? Color.ac : Color.mut)
                    Text("\(l.mins) min").font(.caption2).foregroundColor(.mut)
                }
            }
            .padding(14).background(Color.card, in: RoundedRectangle(cornerRadius: 18))
        }
        .foregroundColor(.white)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text(Date.now.formatted(.dateTime.weekday(.wide).month().day())).foregroundColor(.mut)
                Text("Home").font(.system(size: 38, weight: .heavy, design: .rounded))
                HStack(spacing: 10) {
                    stat("\(store.streak)", "day streak")
                    stat("\(store.s.done.count)", "workouts")
                    stat("\(store.s.read.count)/\(Learn.all.count)", "lessons read")
                }
                todayCard
                VStack(alignment: .leading, spacing: 6) {
                    Text("Tip of the day").font(.caption.weight(.bold)).foregroundColor(Color.ac)
                    Text(tip).font(.body)
                }
                .padding(16).frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.card, in: RoundedRectangle(cornerRadius: 18))
                Button { library = true } label: {
                    HStack {
                        Image(systemName: "list.bullet.rectangle")
                        Text("Ready-made workouts").font(.system(size: 16, weight: .semibold))
                        Spacer()
                        Image(systemName: "chevron.right").foregroundColor(.mut)
                    }
                    .padding(16).background(Color.card, in: RoundedRectangle(cornerRadius: 18))
                }
                .foregroundColor(.white)
                Text("Learn").font(.title2.bold()).padding(.top, 6)
                chips
                ForEach(lessons) { l in row(l) }
            }
            .padding(18)
            .sheet(item: $sel) { l in LessonSheet(lesson: l) }
        }
        .background(Color.bg.ignoresSafeArea())
        .sheet(isPresented: $library) { LibraryView() }
        .fullScreenCover(item: $current) { c in
            WorkoutView(plan: c, store: store, close: { current = nil })
        }
    }
}

struct LessonSheet: View {
    @EnvironmentObject var store: Store
    let lesson: Lesson
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text(lesson.topic).font(.subheadline.weight(.bold)).foregroundColor(Color.ac).padding(.top, 24)
                Text(lesson.id).font(.system(size: 30, weight: .heavy, design: .rounded))
                Text("\(lesson.mins) min read").font(.caption).foregroundColor(.mut)
                Text(lesson.body).font(.body).lineSpacing(4)
                Text("Key points").font(.headline).padding(.top, 6)
                ForEach(lesson.points, id: \.self) { p in
                    HStack(alignment: .top, spacing: 10) {
                        Image(systemName: "checkmark.circle.fill").foregroundColor(Color.ac)
                        Text(p)
                    }
                }
            }
            .padding(20)
        }
        .background(Color.bg.ignoresSafeArea())
        .onAppear { if !store.s.read.contains(lesson.id) { store.s.read.append(lesson.id) } }
    }
}
