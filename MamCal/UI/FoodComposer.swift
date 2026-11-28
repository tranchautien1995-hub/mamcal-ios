import SwiftUI

struct FoodComposer: View {
    @Environment(\.dismiss) private var dismiss
    let date: Date
    @State private var query = ""
    @State private var category: MenuCategory?
    @State private var mode = 0
    private var results: [CatalogFood] { FoodCatalog.search(query, category: category) }
    var body: some View {
        VStack(spacing: 0) {
            Picker("Cách thêm", selection: $mode) {
                Text("Menu món ăn").tag(0)
                Text("Từ ảnh").tag(1)
            }.pickerStyle(.segmented).padding()
            if mode == 0 {
                List {
                    Section {
                        TextField("Tìm bún bò, phở tái lớn, cơm tấm…", text: $query)
                            .accessibilityIdentifier("menuSearch")
                        Picker("Nhóm món", selection: $category) {
                            Text("Tất cả").tag(nil as MenuCategory?)
                            ForEach(MenuCategory.allCases) { group in Text(group.rawValue).tag(Optional(group)) }
                        }
                        NavigationLink { FoodEditor(date: date) } label: {
                            Label("Thêm món khác", systemImage: "square.and.pencil").foregroundColor(Theme.green)
                        }
                    }
                    Section(header: Text("\(results.count) món · chọn cỡ khẩu phần"), footer: Text("Calo và dưỡng chất tính cho cả tô, đĩa hoặc phần, gồm các thành phần mô tả. Cỡ nhỏ/vừa/lớn là khẩu phần mẫu, có thể khác từng quán; bạn có thể sửa trước khi lưu.")) {
                        ForEach(results) { food in menuRow(food) }
                        if results.isEmpty { Text("Chưa tìm thấy món. Thử tên ngắn hơn, đổi nhóm hoặc chọn Thêm món khác.").foregroundColor(.secondary) }
                    }
                }.listStyle(.insetGrouped)
            } else { PhotoMealView(date: date) }
        }.navigationTitle("Chọn món trong menu").navigationBarTitleDisplayMode(.inline)
            .keyboardDoneButton()
            .toolbar { ToolbarItem(placement: .navigationBarLeading) { Button("Xong") { dismiss() } } }
    }
    private func menuRow(_ food: CatalogFood) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top, spacing: 12) {
                Text(food.emoji).font(.title2).frame(width: 34)
                VStack(alignment: .leading, spacing: 4) {
                    Text(food.name).font(.headline)
                    Text(food.detail).font(.caption).foregroundColor(.secondary)
                }
            }
            HStack(spacing: 8) {
                ForEach(FoodCatalog.matchingPortions(of: food, query: query)) { portion in
                    NavigationLink { FoodEditor(date: date, catalog: food, portion: portion) } label: {
                        VStack(spacing: 4) {
                            Text("\(food.unit.capitalized) \(portion.size.rawValue.lowercased())").font(.caption.weight(.semibold))
                            Text("≈ \(portion.nutrients.calories.whole) kcal").font(.system(size: 11))
                        }.frame(maxWidth: .infinity).padding(.vertical, 11)
                            .background(Theme.green.opacity(0.10)).foregroundColor(Theme.green)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }.buttonStyle(.plain)
                        .accessibilityLabel("\(food.name), \(portion.size.rawValue), khoảng \(portion.nutrients.calories.whole) kcal")
                }
            }
        }.padding(.vertical, 8)
    }
}
