import SwiftUI

struct GoalView: View {
    @EnvironmentObject private var store: JournalStore
    @State private var month = Date()
    @State private var calories = "2500"
    @State private var carbs = "310"
    @State private var protein = "125"
    @State private var fat = "85"
    @State private var fiber = "28"
    @State private var sugar = "50"
    @State private var sodium = "2300"
    @State private var start = "60"
    @State private var change = "2"
    @State private var saved = false
    var body: some View {
        Form {
            Section {
                DatePicker("Tháng áp dụng", selection: $month, displayedComponents: .date)
                Text("Áp dụng cho toàn bộ \(DayKey.title(month, format: "MMMM yyyy")).")
                    .font(.footnote).foregroundColor(.secondary)
            }
            Section(header: Text("Mục tiêu cân nặng"), footer: Text("Nhập số dương để tăng cân, số âm để giảm cân, 0 để giữ cân. Mục tiêu kg và calo được đặt độc lập; app không cam kết số kg tăng/giảm từ mức calo này.")) {
                DecimalRow(title: "Cân nặng đầu tháng", text: $start, unit: "kg")
                HStack {
                    Text("Thay đổi trong tháng")
                    Spacer()
                    TextField("+2 hoặc -2", text: $change).keyboardType(.numbersAndPunctuation)
                        .multilineTextAlignment(.trailing).frame(maxWidth: 100)
                    Text("kg").foregroundColor(.secondary)
                }
            }
            Section(header: Text("Mỗi ngày"), footer: Text("Theo yêu cầu của bạn: calo dưới mục tiêu hiện đỏ, bằng hoặc cao hơn hiện xanh, kể cả khi đặt mục tiêu giảm cân. Xanh thể hiện đạt mức nhập vào, không đánh giá chất lượng bữa ăn.")) {
                DecimalRow(title: "Năng lượng", text: $calories, unit: "kcal")
                DecimalRow(title: "Tinh bột", text: $carbs)
                DecimalRow(title: "Đạm · Protein", text: $protein)
                DecimalRow(title: "Chất béo", text: $fat)
                DecimalRow(title: "Chất xơ", text: $fiber)
            }
            Section(header: Text("Mốc tham khảo bổ sung")) {
                DecimalRow(title: "Đường", text: $sugar)
                DecimalRow(title: "Natri", text: $sodium, unit: "mg")
                Text("Các mốc là giá trị khởi tạo để chỉnh theo nhu cầu cá nhân, không phải kế hoạch dinh dưỡng được cá nhân hóa.").font(.footnote).foregroundColor(.secondary)
            }
            Section {
                Button("Lưu mục tiêu tháng") {
                    if let goal = draft, store.setGoal(goal, on: month) { saved = true }
                }.disabled(draft == nil || store.locked)
                if draft == nil { Text("Kiểm tra số nhập: calo 500–10.000, cân nặng 20–400 kg, thay đổi từ -20 đến 20 kg; các chỉ số còn lại không âm.").font(.caption).foregroundColor(.red) }
            }
        }.navigationTitle("Mục tiêu của bạn")
            .keyboardDoneButton()
            .onAppear(perform: load).onChange(of: DayKey.month(month)) { _ in load() }
            .alert("Đã lưu mục tiêu", isPresented: $saved) { Button("Xong", role: .cancel) {} }
            message: { Text("Lịch và nhật ký của tháng đã cập nhật theo mục tiêu mới.") }
    }
    private func load() {
        let goal = store.goal(month), n = goal.daily
        calories = n.calories.whole; carbs = n.carbs.whole; protein = n.protein.whole
        fat = n.fat.whole; fiber = n.fiber.whole; sugar = n.sugar.whole; sodium = n.sodium.whole
        start = goal.startingWeight.formattedOne; change = goal.weightChange.formattedOne
    }
    private var draft: MonthGoal? {
        guard let kcal = NumberInput.parse(calories), let c = NumberInput.parse(carbs), let p = NumberInput.parse(protein),
              let f = NumberInput.parse(fat), let fi = NumberInput.parse(fiber), let su = NumberInput.parse(sugar),
              let so = NumberInput.parse(sodium), let s = NumberInput.parse(start), let ch = NumberInput.parse(change) else { return nil }
        let goal = MonthGoal(daily: Nutrients(calories: kcal, carbs: c, protein: p, fat: f, fiber: fi, sugar: su, sodium: so), weightChange: ch, startingWeight: s)
        return goal.isValid ? goal : nil
    }
}
