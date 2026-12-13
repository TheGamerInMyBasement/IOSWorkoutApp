import SwiftUI
import Charts

struct WeightEntry: Codable, Identifiable {
    var id = UUID()
    var date: Date
    var kg: Double
}

struct WeightCard: View {
    @EnvironmentObject var store: Store
    @State var adding = false

    var lb: Bool { store.s.useLB }
    var unit: String { lb ? "lb" : "kg" }
    func disp(_ kg: Double) -> Double { lb ? kg * 2.20462 : kg }
    var sorted: [WeightEntry] { store.s.weights.sorted { $0.date < $1.date } }
    var change: Double? {
        guard sorted.count >= 2, let f = sorted.first, let l = sorted.last else { return nil }
        return disp(l.kg) - disp(f.kg)
    }
    var domain: ClosedRange<Double> {
        let v = sorted.map { disp($0.kg) }
        let lo = v.min() ?? 0, hi = v.max() ?? 1
        return (lo - 2)...(hi + 2)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Weight").font(.headline)
                Spacer()
                Button { adding = true } label: { Label("Log", systemImage: "plus.circle.fill") }
            }
            if let l = sorted.last {
                HStack(alignment: .lastTextBaseline) {
                    Text(String(format: "%.1f", disp(l.kg))).font(.system(size: 34, weight: .heavy, design: .rounded))
                    Text(unit).foregroundColor(.mut)
                    Spacer()
                    if let c = change {
                        Text(String(format: "%+.1f", c) + " \(unit) since first entry").font(.caption).foregroundColor(.mut)
                    }
                }
                if sorted.count >= 2 {
                    Chart(sorted) { e in
                        LineMark(x: .value("Date", e.date), y: .value("Weight", disp(e.kg))).foregroundStyle(Color.ac)
                        PointMark(x: .value("Date", e.date), y: .value("Weight", disp(e.kg))).foregroundStyle(Color.ac)
                    }
                    .chartYScale(domain: domain)
                    .frame(height: 150)
                }
                ForEach(Array(sorted.reversed().prefix(5))) { e in
                    HStack {
                        Text(e.date.formatted(.dateTime.month(.abbreviated).day().year())).font(.subheadline)
                        Spacer()
                        Text(String(format: "%.1f", disp(e.kg)) + " \(unit)").font(.subheadline).foregroundColor(.mut)
                    }
                    .padding(12).background(Color.card2, in: RoundedRectangle(cornerRadius: 12))
                    .contextMenu {
                        Button("Delete", role: .destructive) { store.s.weights.removeAll { $0.id == e.id } }
                    }
                }
                Text("Press and hold an entry to delete it.").font(.caption2).foregroundColor(.mut)
            } else {
                Text("Track your bodyweight over time. Tap Log to add today’s weight, or pick an earlier date.")
                    .font(.footnote).foregroundColor(.mut)
            }
        }
        .padding(16)
        .background(Color.card, in: RoundedRectangle(cornerRadius: 20))
        .sheet(isPresented: $adding) { LogWeightSheet() }
    }
}

struct LogWeightSheet: View {
    @EnvironmentObject var store: Store
    @Environment(\.dismiss) var dismiss
    @State var text = ""
    @State var date = Date()
    var amount: Double { Double(text.replacingOccurrences(of: ",", with: ".")) ?? 0 }

    func save() {
        guard amount > 0 else { return }
        let kg = store.s.useLB ? amount / 2.20462 : amount
        store.s.weights.append(WeightEntry(date: date, kg: kg))
        dismiss()
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Weight") {
                    TextField("Amount", text: $text).keyboardType(.decimalPad)
                    Picker("Unit", selection: $store.s.useLB) {
                        Text("lb").tag(true)
                        Text("kg").tag(false)
                    }.pickerStyle(.segmented)
                }
                Section("When?") {
                    DatePicker("Date", selection: $date, in: ...Date(), displayedComponents: .date)
                }
                Section {
                    Button("Save") { save() }.font(.headline).disabled(amount <= 0)
                }
            }
            .navigationTitle("Log weight")
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } } }
            .scrollContentBackground(.hidden)
            .background(Color.bg.ignoresSafeArea())
        }
    }
}
