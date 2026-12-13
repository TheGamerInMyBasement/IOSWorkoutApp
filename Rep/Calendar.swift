import SwiftUI

struct DayPick: Identifiable {
    let date: Date
    var id: Date { date }
}

struct CalendarCard: View {
    @EnvironmentObject var store: Store
    @State var month = Date()
    @State var pick: DayPick?
    let cal = Calendar.current

    var monthStart: Date { cal.date(from: cal.dateComponents([.year, .month], from: month)) ?? month }
    var days: [Date?] {
        let first = monthStart
        let lead = (cal.component(.weekday, from: first) - cal.firstWeekday + 7) % 7
        let n = cal.range(of: .day, in: .month, for: first)?.count ?? 30
        var out: [Date?] = Array(repeating: nil, count: lead)
        for i in 0..<n { out.append(cal.date(byAdding: .day, value: i, to: first)) }
        return out
    }
    var letters: [String] {
        let s = cal.veryShortStandaloneWeekdaySymbols
        let f = cal.firstWeekday - 1
        return Array(s[f...]) + Array(s[..<f])
    }
    func shift(_ m: Int) { month = cal.date(byAdding: .month, value: m, to: month) ?? month }

    @ViewBuilder func cell(_ d: Date?) -> some View {
        if let d = d {
            let done = store.isDone(d)
            let acts = store.s.activities.contains { cal.isDate($0.date, inSameDayAs: d) }
            let planned = store.plan(for: d) != nil
            let today = cal.isDateInToday(d)
            Button { pick = DayPick(date: d) } label: {
                VStack(spacing: 3) {
                    Text("\(cal.component(.day, from: d))").font(.system(size: 15, weight: today ? .heavy : .regular))
                    HStack(spacing: 3) {
                        Group {
                            if done { Circle().fill(Color.ac) }
                            else if planned { Circle().stroke(Color.mut, lineWidth: 1) }
                            else { Circle().fill(Color.clear) }
                        }.frame(width: 6, height: 6)
                        Circle().fill(acts ? Color.orange : Color.clear).frame(width: 6, height: 6)
                    }
                }
                .frame(maxWidth: .infinity).padding(.vertical, 6)
                .background(today ? Color.card2 : Color.clear, in: RoundedRectangle(cornerRadius: 10))
                .overlay(RoundedRectangle(cornerRadius: 10).stroke(today ? Color.ac : Color.clear, lineWidth: 1.5))
            }
            .foregroundColor(.white)
        } else {
            Color.clear.frame(height: 36)
        }
    }

    var body: some View {
        VStack(spacing: 10) {
            HStack {
                Button { shift(-1) } label: { Image(systemName: "chevron.left") }
                Spacer()
                Text(monthStart.formatted(.dateTime.month(.wide).year())).font(.headline)
                Spacer()
                Button { shift(1) } label: { Image(systemName: "chevron.right") }
            }
            HStack(spacing: 4) {
                ForEach(letters.indices, id: \.self) { i in
                    Text(letters[i]).font(.caption2).foregroundColor(.mut).frame(maxWidth: .infinity)
                }
            }
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 4), count: 7), spacing: 4) {
                ForEach(days.indices, id: \.self) { i in cell(days[i]) }
            }
            HStack(spacing: 14) {
                HStack(spacing: 5) { Circle().fill(Color.ac).frame(width: 7, height: 7); Text("Workout done") }
                HStack(spacing: 5) { Circle().stroke(Color.mut, lineWidth: 1).frame(width: 7, height: 7); Text("Planned") }
                HStack(spacing: 5) { Circle().fill(Color.orange).frame(width: 7, height: 7); Text("Activity") }
            }
            .font(.caption2).foregroundColor(.mut)
        }
        .padding(16)
        .background(Color.card, in: RoundedRectangle(cornerRadius: 20))
        .sheet(item: $pick) { p in DaySheet(date: p.date) }
    }
}

struct DaySheet: View {
    @EnvironmentObject var store: Store
    let date: Date
    @State var adding = false
    let cal = Calendar.current

    var grouped: [(String, [SetLog])] {
        var order: [String] = []
        var map: [String: [SetLog]] = [:]
        for l in store.s.logs where cal.isDate(l.date, inSameDayAs: date) {
            if map[l.name] == nil { order.append(l.name) }
            map[l.name, default: []].append(l)
        }
        return order.map { ($0, map[$0] ?? []) }
    }
    var acts: [ActivityEntry] { store.s.activities.filter { cal.isDate($0.date, inSameDayAs: date) } }

    func setText(_ logs: [SetLog]) -> String {
        logs.map { "\($0.value)" + ($0.hold ? "s" : "") }.joined(separator: " · ")
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                Text(date.formatted(.dateTime.weekday(.wide).month(.wide).day()))
                    .font(.system(size: 26, weight: .heavy, design: .rounded)).padding(.top, 24)
                Text("Workout").font(.headline)
                if !grouped.isEmpty {
                    ForEach(grouped, id: \.0) { g in
                        HStack {
                            Text(g.0)
                            Spacer()
                            Text(setText(g.1)).foregroundColor(.mut)
                        }
                        .padding(12).background(Color.card, in: RoundedRectangle(cornerRadius: 12))
                    }
                } else if let p = store.plan(for: date) {
                    Text("Planned: \(p.titleText), \(p.items.count) exercises, about \(p.minutes) min").foregroundColor(.mut)
                    ForEach(p.items) { it in
                        HStack {
                            Text(it.ex.name)
                            Spacer()
                            Text(it.ex.hold ? "\(it.sets) × \(it.target)s" : "\(it.sets) × \(it.target)").foregroundColor(.mut)
                        }
                        .padding(12).background(Color.card, in: RoundedRectangle(cornerRadius: 12))
                    }
                } else {
                    Text("Rest day").foregroundColor(.mut)
                }
                Text("Activities").font(.headline).padding(.top, 6)
                if acts.isEmpty { Text("Nothing logged").foregroundColor(.mut) }
                ForEach(acts) { a in
                    HStack {
                        Text(a.name)
                        Spacer()
                        Text("\(fmtAmount(a.value)) \(a.unit)").foregroundColor(.mut)
                    }
                    .padding(12).background(Color.card, in: RoundedRectangle(cornerRadius: 12))
                }
                Button { adding = true } label: {
                    Text("Log an activity for this day").font(.system(size: 16, weight: .heavy)).frame(maxWidth: .infinity).padding(14)
                        .background(Color.ac, in: RoundedRectangle(cornerRadius: 14)).foregroundColor(Color.bg)
                }
                .padding(.top, 6)
            }
            .padding(20)
        }
        .background(Color.bg.ignoresSafeArea())
        .sheet(isPresented: $adding) { LogActivitySheet(date: min(date, Date())) }
    }
}
