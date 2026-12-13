import SwiftUI

@main
struct RepApp: App {
    @StateObject var store = Store()
    var body: some Scene {
        WindowGroup {
            RootView().environmentObject(store).preferredColorScheme(.dark)
        }
    }
}

struct RootView: View {
    @EnvironmentObject var store: Store
    @Environment(\.scenePhase) var phase
    var body: some View {
        Group {
            if store.s.profile == nil {
                Onboarding()
            } else {
                TabView {
                    HomeView().tabItem { Label("Today", systemImage: "flame.fill") }
                    LibraryView().tabItem { Label("Workouts", systemImage: "list.bullet.rectangle") }
                    ProgressTab().tabItem { Label("Progress", systemImage: "chart.bar.fill") }
                    SkillsView().tabItem { Label("Skills", systemImage: "star.fill") }
                    SettingsView().tabItem { Label("Settings", systemImage: "gearshape.fill") }
                }
            }
        }
        .tint(Color.ac)
        .background(Color.bg.ignoresSafeArea())
        .onAppear { if store.s.profile != nil && store.s.startDate == nil { store.s.startDate = Date() } }
        .onChange(of: phase) { p in
            if p == .active { Notifier.reschedule(store) }
        }
    }
}

struct PlanForm: View {
    @Binding var p: Profile
    var body: some View {
        Picker("Level", selection: $p.level) {
            Text("Beginner").tag(1)
            Text("Intermediate").tag(2)
        }.pickerStyle(.segmented)
        Picker("Goal", selection: $p.goal) {
            ForEach(Goal.allCases, id: \.self) { g in Text(g.rawValue).tag(g) }
        }
        Stepper("Training days: \(p.days) per week", value: $p.days, in: 3...6)
        ForEach(Gear.allCases, id: \.self) { g in
            Toggle(g.rawValue, isOn: Binding(
                get: { p.gear.contains(g) },
                set: { on in if on { p.gear.insert(g) } else { p.gear.remove(g) } }))
        }
    }
}

struct Onboarding: View {
    @EnvironmentObject var store: Store
    @State var p = Profile()
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Let’s build your plan").font(.system(size: 34, weight: .heavy, design: .rounded)).padding(.horizontal).padding(.top, 40)
            Text("Pick your level, goal and gear. Change it any time.").foregroundColor(.mut).padding(.horizontal)
            Form {
                Section { PlanForm(p: $p) }
                Section {
                    Button("Build my plan") {
                        store.s.profile = p
                        store.s.startDate = Date()
                        Notifier.ask()
                        Notifier.reschedule(store)
                    }.font(.headline)
                }
            }
            .scrollContentBackground(.hidden)
        }
        .background(Color.bg.ignoresSafeArea())
    }
}
