import SwiftUI

struct DayDetail: View {
    @EnvironmentObject private var store: JournalStore
    @Environment(\.dismiss) private var dismiss
    let date: Date
    @State private var add = false
    @State private var editing: FoodEntry?
    @State private var deleting: FoodEntry?
    private var log: DailyLog { store.log(date) }
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                EnergyCard(total: log.total, goal: store.goal(date))
                MacroGrid(total: log.total, goal: store.goal(date).daily)
                HStack {
                    Text("Đường: \(log.total.sugar.whole) g")
                    Spacer()
                    Text("Natri: \(log.total.sodium.whole) mg")
                }.font(.caption).foregroundColor(.secondary)
                if log.foods.isEmpty {
                    EmptyMessage(symbol: "fork.knife", title: "Ngày mới, bữa ăn mới", detail: "Tìm món ăn, tự nhập dinh dưỡng hoặc thêm từ ảnh.")
                }
                ForEach(MealKind.allCases) { meal in
                    let foods = log.foods.filter { $0.meal == meal }
                    if !foods.isEmpty {
                        Card {
                            VStack(alignment: .leading, spacing: 16) {
                                HStack {
                                    Label(meal.rawValue, systemImage: meal.symbol).font(.headline)
                                    Spacer()
                                    Text("\(foods.reduce(0) { $0 + $1.nutrients.calories }.whole) kcal").font(.caption).foregroundColor(Theme.green)
                                }
                                ForEach(foods) { food in
                                    HStack(alignment: .top) {
                                        Button { editing = food } label: {
                                            VStack(alignment: .leading, spacing: 5) {
                                                Text(food.name).foregroundColor(.primary).font(.subheadline.weight(.medium))
                                                Text("\(food.portionDescription) · \(food.nutrients.calories.whole) kcal\(food.estimated ? " · Ước tính" : "")")
                                                    .font(.caption).foregroundColor(.secondary)
                                            }.frame(maxWidth: .infinity, alignment: .leading)
                                        }.buttonStyle(.plain)
                                        Button { deleting = food } label: { Image(systemName: "trash").foregroundColor(.secondary).padding(5) }.accessibilityLabel("Xóa \(food.name)")
                                    }
                                }
                            }
                        }
                    }
                }
                PrimaryButton(title: "Thêm món ăn") { add = true }.disabled(store.locked)
                if let weight = log.weight {
                    Label("Cân nặng đã ghi: \(weight.formattedOne) kg", systemImage: "scalemass").font(.subheadline).foregroundColor(.secondary)
                }
            }.padding(20)
        }.background(Theme.background.ignoresSafeArea())
            .navigationTitle(DayKey.title(date, format: "EEEE, d/M")).navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .navigationBarLeading) { Button("Xong") { dismiss() } } }
            .sheet(isPresented: $add) { NavigationView { FoodComposer(date: date) }.navigationViewStyle(.stack) }
            .sheet(item: $editing) { food in NavigationView { FoodEditor(date: date, existing: food) }.navigationViewStyle(.stack) }
            .alert("Xóa món ăn?", isPresented: Binding(get: { deleting != nil }, set: { if !$0 { deleting = nil } })) {
                Button("Xóa", role: .destructive) { if let food = deleting { store.remove(food.id, on: date) }; deleting = nil }
                Button("Hủy", role: .cancel) { deleting = nil }
            } message: { Text(deleting?.name ?? "") }
    }
}
