import SwiftUI

struct WeightPoint: Identifiable {
    let key: String
    let date: Date
    let value: Double
    var id: String { key }
}

struct WeightView: View {
    @EnvironmentObject private var store: JournalStore
    @State private var date = Date()
    @State private var weight = ""
    @State private var saved = false
    @State private var deleteDate: Date?
    private var points: [WeightPoint] {
        store.journal.days.compactMap { key, log in
            guard let value = log.weight, let date = DayKey.date(key) else { return nil }
            return WeightPoint(key: key, date: date, value: value)
        }.sorted { $0.key < $1.key }
    }
    private var visiblePoints: [WeightPoint] {
        let start = DayKey.string(DayKey.adding(-29, to: Date()))
        let end = DayKey.string(Date())
        return points.filter { $0.key >= start && $0.key <= end }
    }
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                SectionTitle(title: "Chậm rãi mà bền vững", subtitle: "Cân cùng thời điểm để dễ theo dõi xu hướng.")
                Card {
                    VStack(alignment: .leading, spacing: 16) {
                        HStack {
                            VStack(alignment: .leading, spacing: 5) {
                                Text("LẦN GHI GẦN NHẤT").font(.caption).foregroundColor(.secondary)
                                if let latest = points.last(where: { $0.key <= DayKey.string(Date()) }) {
                                    Text("\(latest.value.formattedOne) kg").font(.system(size: 35, weight: .bold, design: .rounded))
                                    Text(DayKey.title(latest.date, format: "d/M/yyyy")).font(.caption).foregroundColor(.secondary)
                                } else { Text("— kg").font(.largeTitle.bold()) }
                            }
                            Spacer()
                            Image(systemName: "scalemass.fill").font(.system(size: 34)).foregroundColor(Theme.green)
                        }
                        let goal = store.goal(Date())
                        Text("Mục tiêu tháng: \((goal.startingWeight + goal.weightChange).formattedOne) kg (\(goal.weightChange >= 0 ? "+" : "")\(goal.weightChange.formattedOne) kg)")
                            .font(.subheadline).foregroundColor(Theme.green)
                        Text(store.hasGoal(Date()) ? "Theo mục tiêu bạn đã lưu." : "Mốc mặc định. Chỉnh trong tab Mục tiêu.").font(.caption).foregroundColor(.secondary)
                    }
                }
                Card {
                    VStack(alignment: .leading, spacing: 18) {
                        Text("30 ngày gần đây").font(.headline)
                        if visiblePoints.count >= 2 {
                            WeightChart(points: visiblePoints).frame(height: 150)
                            HStack {
                                Text(DayKey.title(visiblePoints.first!.date, format: "d/M"))
                                Spacer()
                                Text(DayKey.title(visiblePoints.last!.date, format: "d/M"))
                            }.font(.caption).foregroundColor(.secondary)
                        } else { Text("Ghi ít nhất 2 ngày để hiện biểu đồ.").font(.subheadline).foregroundColor(.secondary) }
                    }
                }
                Card {
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Ghi cân nặng").font(.headline)
                        DatePicker("Ngày cân", selection: $date, in: ...Date(), displayedComponents: .date)
                        DecimalRow(title: "Cân nặng", text: $weight, unit: "kg")
                        PrimaryButton(title: store.log(date).weight == nil ? "Lưu cân nặng" : "Cập nhật cân nặng", symbol: "checkmark") {
                            if let value = NumberInput.parse(weight), store.setWeight(value, on: date) {
                                saved = true
                                ReminderService.refresh(store: store)
                            }
                        }.disabled(!valid || store.locked)
                    }
                }
                Card {
                    VStack(alignment: .leading, spacing: 12) {
                        Label("Nhận xét mỗi tuần", systemImage: "sparkles").font(.headline).foregroundColor(Theme.green)
                        if let review = WeekReview.calculate(days: store.journal.days, ending: Date()) {
                            Text("\(review.recentAverage.formattedOne) kg trung bình").font(.title3.bold())
                            Text(review.commentary).font(.subheadline).foregroundColor(.secondary)
                            let goal = store.goal(Date())
                            let matches = abs(goal.weightChange) < 0.01 ? abs(review.change) < 0.2 : review.change * goal.weightChange > 0
                            Text(matches ? "Xu hướng hiện tại phù hợp với hướng mục tiêu tháng." : "Xu hướng chưa đi theo hướng mục tiêu tháng. Xem lại nhật ký và tiếp tục ghi đều để đánh giá thêm.")
                                .font(.subheadline)
                        } else {
                            Text("Cần ít nhất 2 lần cân trong 7 ngày gần nhất và 2 lần trong 7 ngày trước đó để so sánh. App tự cập nhật nhận xét khi bạn mở app hoặc ghi cân.")
                                .font(.subheadline).foregroundColor(.secondary)
                        }
                    }
                }
                if !points.isEmpty {
                    SectionTitle(title: "Lịch sử cân")
                    ForEach(Array(points.reversed().prefix(90))) { point in
                        HStack {
                            Text(DayKey.title(point.date, format: "d/M/yyyy"))
                            Spacer()
                            Text("\(point.value.formattedOne) kg").fontWeight(.semibold)
                            Button { date = point.date; weight = point.value.formattedOne } label: { Image(systemName: "pencil").padding(6) }.accessibilityLabel("Sửa cân ngày \(point.key)")
                            Button { deleteDate = point.date } label: { Image(systemName: "trash").foregroundColor(.secondary).padding(6) }.accessibilityLabel("Xóa cân ngày \(point.key)")
                        }.font(.subheadline).padding(16).background(Theme.card).clipShape(RoundedRectangle(cornerRadius: 16))
                    }
                }
            }.padding(20)
        }.background(Theme.background.ignoresSafeArea()).navigationTitle("Cân nặng")
            .keyboardDoneButton()
            .onAppear(perform: load).onChange(of: date) { _ in load() }
            .alert("Đã lưu cân nặng", isPresented: $saved) { Button("Xong", role: .cancel) {} }
            .alert("Xóa lần cân này?", isPresented: Binding(get: { deleteDate != nil }, set: { if !$0 { deleteDate = nil } })) {
                Button("Xóa", role: .destructive) { if let date = deleteDate { _ = store.setWeight(nil, on: date) }; deleteDate = nil; load() }
                Button("Hủy", role: .cancel) { deleteDate = nil }
            }
    }
    private var valid: Bool {
        guard let value = NumberInput.parse(weight) else { return false }
        return (20...400).contains(value)
    }
    private func load() { weight = store.log(date).weight?.formattedOne ?? "" }
}

struct WeightChart: View {
    let points: [WeightPoint]
    var body: some View {
        GeometryReader { proxy in
            let minValue = (points.map(\.value).min() ?? 0) - 0.5
            let maxValue = (points.map(\.value).max() ?? 1) + 0.5
            let first = points.first?.date ?? Date()
            let last = points.last?.date ?? first
            let span = max(last.timeIntervalSince(first), 86400)
            let width = max(proxy.size.width - 42, 1)
            let height = max(proxy.size.height - 16, 1)
            let positions = points.map { point in
                CGPoint(x: 4 + CGFloat(point.date.timeIntervalSince(first) / span) * width,
                        y: 8 + CGFloat(1 - (point.value - minValue) / (maxValue - minValue)) * height)
            }
            ZStack(alignment: .topTrailing) {
                Path { path in
                    for fraction in [0.0, 0.5, 1.0] {
                        let y = 8 + fraction * height
                        path.move(to: CGPoint(x: 0, y: y)); path.addLine(to: CGPoint(x: width, y: y))
                    }
                }.stroke(Color.secondary.opacity(0.15), style: StrokeStyle(lineWidth: 1, dash: [4, 4]))
                Path { path in
                    guard let first = positions.first else { return }
                    path.move(to: first)
                    for point in positions.dropFirst() { path.addLine(to: point) }
                }.stroke(Theme.green, style: StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round))
                ForEach(Array(positions.enumerated()), id: \.offset) { _, point in
                    Circle().fill(Theme.green).frame(width: 7, height: 7).position(point)
                }
                VStack { Text(maxValue.formattedOne); Spacer(); Text(minValue.formattedOne) }
                    .font(.system(size: 10)).foregroundColor(.secondary)
            }
        }.accessibilityElement(children: .ignore).accessibilityLabel("Biểu đồ cân nặng gồm \(points.count) lần cân")
    }
}
