import SwiftUI

struct FoodEditor: View {
    @EnvironmentObject private var store: JournalStore
    @Environment(\.dismiss) private var dismiss
    let date: Date
    let existing: FoodEntry?
    private let per100: Nutrients?
    private let estimated: Bool
    @State private var name: String
    @State private var grams: String
    @State private var meal: MealKind
    @State private var calories: String
    @State private var carbs: String
    @State private var protein: String
    @State private var fat: String
    @State private var fiber: String
    @State private var sugar: String
    @State private var sodium: String

    init(date: Date, existing: FoodEntry? = nil, catalog: CatalogFood? = nil, estimate: FoodEntry? = nil) {
        self.date = date
        self.existing = existing
        let entry = existing ?? estimate
        let weight = entry?.grams ?? catalog?.portion ?? 100
        let n = entry?.nutrients ?? catalog?.per100.scaled(weight / 100) ?? .zero
        self.per100 = catalog?.per100
        self.estimated = entry?.estimated ?? (catalog != nil)
        _name = State(initialValue: entry?.name ?? catalog?.name ?? "")
        _grams = State(initialValue: weight.formattedOne)
        _meal = State(initialValue: entry?.meal ?? .breakfast)
        _calories = State(initialValue: n.calories.formattedOne)
        _carbs = State(initialValue: n.carbs.formattedOne)
        _protein = State(initialValue: n.protein.formattedOne)
        _fat = State(initialValue: n.fat.formattedOne)
        _fiber = State(initialValue: n.fiber.formattedOne)
        _sugar = State(initialValue: n.sugar.formattedOne)
        _sodium = State(initialValue: n.sodium.formattedOne)
    }

    var body: some View {
        Form {
            Section(header: Text("Món ăn")) {
                TextField("Tên món ăn", text: $name)
                Picker("Bữa ăn", selection: $meal) { ForEach(MealKind.allCases) { Text($0.rawValue).tag($0) } }
                DecimalRow(title: "Khối lượng", text: $grams)
            }
            Section(header: Text("Dinh dưỡng của toàn bộ khẩu phần"), footer: Text(per100 != nil ? "Đổi khối lượng sẽ tính lại theo dữ liệu /100 g. Bạn vẫn có thể chỉnh từng chỉ số." : "Các số bên dưới là tổng của khẩu phần bạn ăn. Nếu đổi khối lượng, hãy cập nhật dinh dưỡng tương ứng.")) {
                DecimalRow(title: "Năng lượng", text: $calories, unit: "kcal")
                DecimalRow(title: "Tinh bột", text: $carbs)
                DecimalRow(title: "Đạm · Protein", text: $protein)
                DecimalRow(title: "Chất béo", text: $fat)
                DecimalRow(title: "Chất xơ", text: $fiber)
                DecimalRow(title: "Đường", text: $sugar)
                DecimalRow(title: "Natri", text: $sodium, unit: "mg")
            }
            if estimated {
                Section { Label("Dữ liệu ước tính. Kiểm tra lại khẩu phần, dầu và nước sốt trước khi lưu.", systemImage: "info.circle").font(.footnote).foregroundColor(.secondary) }
            }
            Section {
                Button(existing == nil ? "Lưu vào ngày \(DayKey.title(date, format: "d/M"))" : "Lưu thay đổi") {
                    if let entry = draft, store.put(entry, on: date) { dismiss() }
                }.disabled(draft == nil || store.locked)
            }
        }.navigationTitle(existing == nil ? "Thêm món ăn" : "Sửa món ăn").navigationBarTitleDisplayMode(.inline)
            .keyboardDoneButton()
            .toolbar { ToolbarItem(placement: .navigationBarTrailing) { Button("Đóng") { dismiss() } } }
            .onChange(of: grams) { value in
                guard let per100 = per100, let g = NumberInput.parse(value), g > 0, g <= 20_000 else { return }
                let n = per100.scaled(g / 100)
                calories = n.calories.formattedOne; carbs = n.carbs.formattedOne
                protein = n.protein.formattedOne; fat = n.fat.formattedOne
                fiber = n.fiber.formattedOne; sugar = n.sugar.formattedOne; sodium = n.sodium.formattedOne
            }
    }
    private var draft: FoodEntry? {
        guard let g = NumberInput.parse(grams), let kcal = NumberInput.parse(calories),
              let c = NumberInput.parse(carbs), let p = NumberInput.parse(protein),
              let f = NumberInput.parse(fat), let fi = NumberInput.parse(fiber),
              let su = NumberInput.parse(sugar), let so = NumberInput.parse(sodium) else { return nil }
        let entry = FoodEntry(id: existing?.id ?? UUID(), name: name.trimmingCharacters(in: .whitespacesAndNewlines), grams: g,
                              nutrients: Nutrients(calories: kcal, carbs: c, protein: p, fat: f, fiber: fi, sugar: su, sodium: so),
                              meal: meal, estimated: estimated)
        return entry.isValid ? entry : nil
    }
}
