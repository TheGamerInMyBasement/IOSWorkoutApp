import SwiftUI

struct CustomWeekView: View {
    @EnvironmentObject var store: Store
    @State var next = false
    let order = [1, 2, 3, 4, 5, 6, 0]

    func monday(_ nextWeek: Bool) -> Date {
        var c = Calendar(identifier: .gregorian)
        c.firstWeekday = 2
        let start = c.dateInterval(of: .weekOfYear, for: Date())!.start
        return nextWeek ? c.date(byAdding: .day, value: 7, to: start)! : start
    }
    func items(_ d: Int) -> [CustomItem] { store.s.custom?.days[d] ?? [] }
    func put(_ d: Int, _ v: [CustomItem]) {
        var c = store.s.custom ?? CustomWeek(start: monday(next), days: [:])
        c.days[d] = v
        store.s.custom = c
    }

    var body: some View {
        Form {
            Section {
                Picker("Week", selection: $next) {
                    Text("This week").tag(false)
                    Text("Next week").tag(true)
                }.pickerStyle(.segmented)
                Toggle("Repeat every week", isOn: $store.s.customRepeat)
                Text("Pick a day's starting point (a type or a routine), then change any exercise, sets or reps. Or build it from scratch with Add exercise.")
                    .font(.footnote).foregroundColor(.mut)
                Text("What you build here replaces the automatic plan for that week. Empty days become rest days.")
                    .font(.footnote).foregroundColor(.mut)
            }
            ForEach(order, id: \.self) { d in
                Section(Calendar.current.weekdaySymbols[d]) {
                    ForEach(items(d).indices, id: \.self) { k in row(d, k) }
                        .onDelete { off in
                            var v = items(d)
                            v.remove(atOffsets: off)
                            put(d, v)
                        }
                    Menu("Start this day from...") {
                        ForEach(Store.kinds, id: \.self) { k in Button(k) { put(d, store.templateItems(k)) } }
                        Menu("Routines") {
                            ForEach(Preset.short + Preset.all) { p in
                                Button(p.name) { put(d, p.items.map { CustomItem(name: $0.0, sets: $0.1, target: $0.2) }) }
                            }
                        }
                        Button("Rest day", role: .destructive) { put(d, []) }
                    }
                    NavigationLink("Add exercise") {
                        ExercisePicker { ex in
                            var v = items(d)
                            v.append(CustomItem(name: ex.name, sets: 3, target: store.rx(ex).target))
                            put(d, v)
                        }
                    }
                }
            }
            Section {
                Button("Clear custom week", role: .destructive) { store.s.custom = nil }
            }
        }
        .navigationTitle("Custom week")
        .scrollContentBackground(.hidden)
        .background(Color.bg.ignoresSafeArea())
        .onAppear { if let c = store.s.custom { next = c.start > monday(false) } }
        .onChange(of: next) { n in
            if var c = store.s.custom { c.start = monday(n); store.s.custom = c }
        }
    }

    @ViewBuilder func row(_ d: Int, _ k: Int) -> some View {
        if k < items(d).count {
            let it = items(d)[k]
            let hold = Exercise.all.first { $0.name == it.name }?.hold ?? false
            VStack(alignment: .leading, spacing: 4) {
                Text(it.name).font(.headline)
                Stepper("\(it.sets) sets", value: Binding(
                    get: { k < items(d).count ? items(d)[k].sets : 1 },
                    set: { v in var a = items(d); if k < a.count { a[k].sets = v; put(d, a) } }), in: 1...8)
                Stepper(hold ? "\(it.target) seconds" : "\(it.target) reps", value: Binding(
                    get: { k < items(d).count ? items(d)[k].target : 1 },
                    set: { v in var a = items(d); if k < a.count { a[k].target = v; put(d, a) } }), in: 1...(hold ? 120 : 100))
            }
        }
    }
}

struct ExercisePicker: View {
    let pick: (Exercise) -> Void
    @Environment(\.dismiss) var dismiss
    var body: some View {
        List {
            ForEach(Muscle.allCases, id: \.self) { m in
                Section(m == .skill ? "Skills" : m.rawValue.capitalized) {
                    ForEach(Exercise.all.filter { $0.muscle == m }) { e in
                        Button {
                            pick(e)
                            dismiss()
                        } label: {
                            HStack {
                                Circle().fill(m.color).frame(width: 10, height: 10)
                                Text(e.name)
                                Spacer()
                                Text(e.hold ? "hold" : "reps").font(.caption).foregroundColor(.mut)
                            }
                        }
                    }
                }
            }
        }
        .navigationTitle("Add exercise")
        .scrollContentBackground(.hidden)
        .background(Color.bg.ignoresSafeArea())
    }
}
