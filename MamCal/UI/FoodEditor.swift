import SwiftUI

struct FoodEditor: View {
    @EnvironmentObject private var store: JournalStore
    @Environment(\.dismiss) private var dismiss
    let date: Date
    let existing: FoodEntry?
    private let menu: CatalogFood?
    private let originalServing: MenuServing?
    private let estimated: Bool
    @State private var size: MenuSize
    @State private var quantity: String
    @State private var reference: Nutrients
    @State private var referenceGrams: Double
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

    init(date: Date, existing: FoodEntry? = nil, catalog: CatalogFood? = nil,
         portion: MenuPortion? = nil, estimate: FoodEntry? = nil) {
        self.date = date
        self.existing = existing
        let entry = existing ?? estimate ?? catalog?.entry(size: portion?.size ?? .regular, quantity: 1, meal: .breakfast)
        let weight = entry?.grams ?? 100
        let n = entry?.nutrients ?? .zero
        let count = entry?.serving?.quantity ?? 1
        self.menu = catalog ?? FoodCatalog.all.first { $0.id == entry?.serving?.menuID }
        self.originalServing = entry?.serving
        self.estimated = entry?.estimated ?? (catalog != nil)
        _size = State(initialValue: entry?.serving?.size ?? .regular)
        _quantity = State(initialValue: count.portionAmount)
        _reference = State(initialValue: n.scaled(1 / count))
        _referenceGrams = State(initialValue: weight / count)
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
                if tracksServings {
                    if menu != nil {
                        Picker("Cỡ khẩu phần", selection: $size) {
                            ForEach(MenuSize.allCases) { Text($0.rawValue).tag($0) }
                        }.pickerStyle(.segmented)
                    } else { Text("Cỡ khẩu phần: \(size.rawValue)") }
                    DecimalRow(title: "Số lượng", text: $quantity, unit: servingUnit)
                    Text("Khối lượng mẫu khoảng \(grams) g. Có thể nhập 0,5 \(servingUnit) nếu ăn nửa phần.")
                        .font(.caption).foregroundColor(.secondary)
                } else { DecimalRow(title: "Khối lượng", text: $grams) }
            }
            Section(header: Text("Dinh dưỡng của toàn bộ khẩu phần"), footer: Text(tracksServings ? "Đổi cỡ hoặc số lượng sẽ tính lại theo khẩu phần mẫu. Nhập số lượng lớn hơn 0 đến 20. Bạn có thể chỉnh từng chỉ số cho đúng món của quán." : "Các số bên dưới là tổng của khẩu phần bạn ăn. Nếu đổi khối lượng, hãy cập nhật dinh dưỡng tương ứng.")) {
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
            .onChange(of: quantity) { _ in recalculateServing() }
            .onChange(of: size) { value in
                guard let menu = menu else { return }
                let chosen = menu.portion(value)
                reference = chosen.nutrients; referenceGrams = chosen.grams
                name = "\(menu.name) · \(value.rawValue.lowercased())"
                recalculateServing()
            }
    }
    private var tracksServings: Bool { menu != nil || originalServing != nil }
    private var servingUnit: String { menu?.unit ?? originalServing?.unit ?? "phần" }
    private func recalculateServing() {
        guard tracksServings, let count = NumberInput.parse(quantity), count > 0, count <= 20 else { return }
        let n = reference.scaled(count)
        grams = (referenceGrams * count).formattedOne
        calories = n.calories.formattedOne; carbs = n.carbs.formattedOne
        protein = n.protein.formattedOne; fat = n.fat.formattedOne
        fiber = n.fiber.formattedOne; sugar = n.sugar.formattedOne; sodium = n.sodium.formattedOne
    }
    private var draft: FoodEntry? {
        guard let g = NumberInput.parse(grams), let kcal = NumberInput.parse(calories),
              let c = NumberInput.parse(carbs), let p = NumberInput.parse(protein),
              let f = NumberInput.parse(fat), let fi = NumberInput.parse(fiber),
              let su = NumberInput.parse(sugar), let so = NumberInput.parse(sodium) else { return nil }
        var serving: MenuServing?
        if tracksServings {
            guard let count = NumberInput.parse(quantity), count > 0, count <= 20 else { return nil }
            serving = MenuServing(menuID: menu?.id ?? originalServing!.menuID,
                                  size: size, unit: servingUnit, quantity: count)
        }
        let entry = FoodEntry(id: existing?.id ?? UUID(), name: name.trimmingCharacters(in: .whitespacesAndNewlines), grams: g,
                              nutrients: Nutrients(calories: kcal, carbs: c, protein: p, fat: f, fiber: fi, sugar: su, sodium: so),
                              meal: meal, estimated: estimated, serving: serving)
        return entry.isValid ? entry : nil
    }
}
