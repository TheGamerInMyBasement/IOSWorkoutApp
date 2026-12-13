import SwiftUI
import Charts

struct ActDay: Identifiable { let day: Date; let v: Double; var id: Date { day } }

struct ActivityEntry: Codable, Identifiable {
    var id = UUID()
    var date: Date
    var name: String
    var value: Double
    var unit: String
}

func fmtAmount(_ v: Double) -> String {
    v.truncatingRemainder(dividingBy: 1) == 0 ? "\(Int(v))" : String(format: "%.1f", v)
}

struct ActivityCard: View {
    @EnvironmentObject var store: Store
    @State var adding = false
    @State var series = ""

    var recent: [ActivityEntry] { Array(store.s.activities.sorted { $0.date > $1.date }.prefix(8)) }

    var week: [String] {
        let cal = Calendar.current
        let from = cal.date(byAdding: .day, value: -6, to: cal.startOfDay(for: Date()))!
        var totals: [String: Double] = [:]
        for a in store.s.activities where a.date >= from { totals[a.name + "|" + a.unit, default: 0] += a.value }
        return totals.keys.sorted().map { k in
            let p = k.split(separator: "|").map(String.init)
            return "\(p[0]): \(fmtAmount(totals[k] ?? 0)) \(p.count > 1 ? p[1] : "")"
        }
    }

    func key(_ a: ActivityEntry) -> String { a.name + "|" + a.unit }

    var seriesKeys: [String] {
        var seen: [String] = []
        for a in store.s.activities.sorted(by: { $0.date > $1.date }) {
            let k = key(a)
            if !seen.contains(k) { seen.append(k) }
        }
        return seen
    }
    var selected: String { seriesKeys.contains(series) ? series : (seriesKeys.first ?? "") }
    func label(_ k: String) -> String {
        let p = k.split(separator: "|").map(String.init)
        return p.count > 1 ? "\(p[0]) (\(p[1]))" : k
    }
    var days: [ActDay] {
        let cal = Calendar.current
        let sel = selected
        return (0..<14).reversed().map { off in
            let d = cal.startOfDay(for: cal.date(byAdding: .day, value: -off, to: Date())!)
            let v = store.s.activities.filter { key($0) == sel && cal.isDate($0.date, inSameDayAs: d) }.reduce(0) { $0 + $1.value }
            return ActDay(day: d, v: v)
        }
    }

    func dayLabel(_ d: Date) -> String {
        let cal = Calendar.current
        if cal.isDateInToday(d) { return "Today" }
        if cal.isDateInYesterday(d) { return "Yesterday" }
        return d.formatted(.dateTime.month(.abbreviated).day())
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Activities").font(.headline)
                Spacer()
                Button { adding = true } label: { Label("Log", systemImage: "plus.circle.fill") }
            }
            if recent.isEmpty {
                Text("Log runs, walks, rides or anything else. Tap Log to add one, and pick an earlier date to add past days.")
                    .font(.footnote).foregroundColor(.mut)
            } else {
                if !week.isEmpty {
                    Text("Last 7 days").font(.caption).foregroundColor(.mut)
                    ForEach(week, id: \.self) { w in Text(w).font(.subheadline.weight(.semibold)) }
                }
                HStack {
                    Text("Last 14 days").font(.caption).foregroundColor(.mut)
                    Spacer()
                    Picker("Chart", selection: Binding(get: { selected }, set: { series = $0 })) {
                        ForEach(seriesKeys, id: \.self) { k in Text(label(k)).tag(k) }
                    }.pickerStyle(.menu)
                }
                Chart(days) { d in
                    BarMark(x: .value("Day", d.day, unit: .day), y: .value("Amount", d.v)).foregroundStyle(Color.ac).cornerRadius(4)
                }.frame(height: 160)
                ForEach(recent) { a in
                    HStack {
                        Text(a.name).font(.subheadline)
                        Spacer()
                        Text("\(fmtAmount(a.value)) \(a.unit) · \(dayLabel(a.date))").font(.subheadline).foregroundColor(.mut)
                    }
                    .padding(12).background(Color.card2, in: RoundedRectangle(cornerRadius: 12))
                    .contextMenu {
                        Button("Delete", role: .destructive) { store.s.activities.removeAll { $0.id == a.id } }
                    }
                }
                Text("Press and hold an entry to delete it.").font(.caption2).foregroundColor(.mut)
            }
        }
        .padding(16)
        .background(Color.card, in: RoundedRectangle(cornerRadius: 20))
        .sheet(isPresented: $adding) { LogActivitySheet() }
    }
}

struct LogActivitySheet: View {
    @EnvironmentObject var store: Store
    @Environment(\.dismiss) var dismiss
    @State var name = "Run"
    @State var valueText = "1"
    @State var unit = "miles"
    @State var date: Date
    init(date: Date = Date()) { _date = State(initialValue: date) }
    let names = ["Run", "Walk", "Bike", "Swim", "Hike", "Stretch"]
    let units = ["miles", "km", "minutes", "reps", "steps"]

    var amount: Double { Double(valueText.replacingOccurrences(of: ",", with: ".")) ?? 0 }
    var cleanName: String { name.trimmingCharacters(in: .whitespaces) }

    func save() {
        guard amount > 0, !cleanName.isEmpty else { return }
        store.s.activities.append(ActivityEntry(date: date, name: cleanName, value: amount, unit: unit))
        dismiss()
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("What did you do?") {
                    TextField("Activity name", text: $name)
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(names, id: \.self) { n in
                                Button { name = n } label: {
                                    Text(n).font(.subheadline.weight(.semibold)).padding(.horizontal, 12).padding(.vertical, 7)
                                        .background(name == n ? Color.ac : Color.card2, in: Capsule())
                                        .foregroundColor(name == n ? Color.bg : Color.white)
                                }.buttonStyle(.plain)
                            }
                        }
                    }
                }
                Section("How much?") {
                    TextField("Amount", text: $valueText).keyboardType(.decimalPad)
                    Picker("Unit", selection: $unit) {
                        ForEach(units, id: \.self) { u in Text(u).tag(u) }
                    }
                }
                Section("When?") {
                    DatePicker("Date", selection: $date, in: ...Date(), displayedComponents: .date)
                    HStack {
                        Button("Today") { date = Date() }.buttonStyle(.bordered)
                        Button("Yesterday") { date = Calendar.current.date(byAdding: .day, value: -1, to: Date()) ?? Date() }.buttonStyle(.bordered)
                    }
                }
                Section {
                    Button("Save") { save() }.font(.headline).disabled(amount <= 0 || cleanName.isEmpty)
                }
            }
            .navigationTitle("Log activity")
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } } }
            .scrollContentBackground(.hidden)
            .background(Color.bg.ignoresSafeArea())
        }
    }
}
