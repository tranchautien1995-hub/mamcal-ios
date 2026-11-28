import SwiftUI

struct CalendarHome: View {
    @EnvironmentObject private var store: JournalStore
    @State private var month = Date()
    @State private var selected = Date()
    @State private var dayToOpen: SelectedDay?
    @State private var showFood = false
    private let columns = Array(repeating: GridItem(.flexible(), spacing: 3), count: 7)
    private var current: DailyLog { store.log(selected) }
    private var goal: MonthGoal { store.goal(selected) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Một chút tốt hơn, mỗi ngày.").font(.subheadline).foregroundColor(.secondary)
                        Text("Nuôi dưỡng chính mình 🌱").font(.system(.title2, design: .rounded).bold())
                    }
                    Spacer()
                }
                EnergyCard(total: current.total, goal: goal)
                Card {
                    VStack(spacing: 18) {
                        HStack {
                            Button { shift(-1) } label: { Image(systemName: "chevron.left").padding(8) }.accessibilityLabel("Tháng trước")
                            Spacer()
                            Text(DayKey.title(month, format: "MMMM yyyy").capitalized).font(.headline)
                            Spacer()
                            Button { shift(1) } label: { Image(systemName: "chevron.right").padding(8) }.accessibilityLabel("Tháng sau")
                        }
                        LazyVGrid(columns: columns, spacing: 8) {
                            ForEach(["T2", "T3", "T4", "T5", "T6", "T7", "CN"], id: \.self) { Text($0).font(.caption2.weight(.semibold)).foregroundColor(.secondary) }
                            ForEach(Array(monthCells.enumerated()), id: \.offset) { _, date in
                                if let date = date { cell(date) }
                                else { Color.clear.frame(height: 53) }
                            }
                        }
                        HStack(spacing: 12) {
                            Label("Đạt mục tiêu", systemImage: "circle.fill").foregroundColor(Theme.green)
                            Label("Chưa đạt", systemImage: "circle.fill").foregroundColor(.red)
                        }.font(.system(size: 10)).frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
                HStack {
                    SectionTitle(title: "Ngày \(DayKey.title(selected, format: "d/M"))", subtitle: "\(current.foods.count) món đã ghi · \(goal.daily.calories.whole) kcal mục tiêu")
                    Button("Hôm nay") { selected = Date(); month = Date() }.font(.caption.weight(.semibold))
                }
                MacroGrid(total: current.total, goal: goal.daily)
                PrimaryButton(title: "Thêm bữa ăn") { showFood = true }.disabled(store.locked)
                Button { dayToOpen = SelectedDay(date: selected) } label: {
                    HStack { Label("Xem nhật ký ngày này", systemImage: "list.bullet.rectangle"); Spacer(); Image(systemName: "arrow.right") }.font(.subheadline.weight(.medium))
                }
                if let review = WeekReview.calculate(days: store.journal.days, ending: Date()) {
                    Card {
                        VStack(alignment: .leading, spacing: 10) {
                            Label("Nhìn lại 7 ngày", systemImage: "sparkles").font(.headline).foregroundColor(Theme.green)
                            Text(review.commentary).font(.subheadline).foregroundColor(.secondary)
                        }
                    }
                }
            }.padding(20)
        }.background(Theme.background.ignoresSafeArea())
            .navigationTitle("MầmCal").navigationBarTitleDisplayMode(.inline)
            .sheet(item: $dayToOpen) { day in NavigationView { DayDetail(date: day.date) }.navigationViewStyle(.stack) }
            .sheet(isPresented: $showFood) { NavigationView { FoodComposer(date: selected) }.navigationViewStyle(.stack) }
    }
    private func shift(_ offset: Int) {
        month = DayKey.calendar.date(byAdding: .month, value: offset, to: month)!
    }
    private var monthCells: [Date?] {
        let c = DayKey.calendar
        let start = c.date(from: c.dateComponents([.year, .month], from: month))!
        let offset = (c.component(.weekday, from: start) + 5) % 7
        let count = c.range(of: .day, in: .month, for: start)!.count
        return Array(repeating: nil, count: offset) + (0..<count).map { DayKey.adding($0, to: start) }
    }
    private func cell(_ date: Date) -> some View {
        let log = store.log(date)
        let isSelected = DayKey.string(date) == DayKey.string(selected)
        let hasFood = !log.foods.isEmpty
        let color: Color = store.goal(date).reached(log.total.calories) ? Theme.green : .red
        return Button {
            selected = date
            dayToOpen = SelectedDay(date: date)
        } label: {
            VStack(spacing: 5) {
                Text("\(DayKey.calendar.component(.day, from: date))").font(.system(.subheadline, design: .rounded).weight(isSelected ? .bold : .medium))
                    .foregroundColor(isSelected ? Theme.green : .primary)
                Text(hasFood ? log.total.calories.whole : "—")
                    .font(.system(size: 9, weight: .semibold, design: .rounded)).minimumScaleFactor(0.6).lineLimit(1)
                    .foregroundColor(hasFood ? color : Color.secondary.opacity(0.45))
            }.frame(maxWidth: .infinity).frame(height: 53)
                .background(isSelected ? Theme.green.opacity(0.13) : Color.clear)
                .clipShape(RoundedRectangle(cornerRadius: 13))
                .overlay(RoundedRectangle(cornerRadius: 13).stroke(DayKey.calendar.isDateInToday(date) ? Theme.green.opacity(0.6) : Color.clear, lineWidth: 1))
        }.buttonStyle(.plain).accessibilityLabel("Ngày \(DayKey.title(date)), \(hasFood ? log.total.calories.whole + " kcal" : "chưa ghi bữa ăn")")
    }
}

struct SelectedDay: Identifiable {
    var id: String { DayKey.string(date) }
    let date: Date
}
