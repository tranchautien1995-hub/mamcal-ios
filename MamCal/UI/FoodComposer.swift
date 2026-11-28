import SwiftUI

struct FoodComposer: View {
    @Environment(\.dismiss) private var dismiss
    let date: Date
    @State private var query = ""
    @State private var mode = 0
    var body: some View {
        VStack(spacing: 0) {
            Picker("Cách thêm", selection: $mode) {
                Text("Tìm món").tag(0)
                Text("Từ ảnh").tag(1)
            }.pickerStyle(.segmented).padding()
            if mode == 0 {
                List {
                    Section {
                        TextField("Tìm món, ví dụ: cơm, ức gà…", text: $query)
                        NavigationLink { FoodEditor(date: date) } label: {
                            Label("Tự nhập món và dinh dưỡng", systemImage: "square.and.pencil").foregroundColor(Theme.green)
                        }
                    }
                    Section(header: Text("Thực phẩm tham khảo · mỗi 100 g"), footer: Text("Giá trị phổ thông được làm tròn, thay đổi theo cách chế biến và nhãn hàng. Có thể chỉnh trước khi lưu.")) {
                        ForEach(FoodCatalog.search(query)) { food in
                            NavigationLink { FoodEditor(date: date, catalog: food) } label: {
                                HStack(spacing: 14) {
                                    Text(food.emoji).font(.title2).frame(width: 36)
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(food.name).font(.subheadline.weight(.medium))
                                        Text(food.subtitle).font(.caption).foregroundColor(.secondary)
                                    }
                                }.padding(.vertical, 3)
                            }
                        }
                        if FoodCatalog.search(query).isEmpty { Text("Chưa có món này. Bạn có thể tự nhập ở trên.").foregroundColor(.secondary) }
                    }
                }.listStyle(.insetGrouped)
            } else { PhotoMealView(date: date) }
        }.navigationTitle("Ghi lại bữa ăn").navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .navigationBarLeading) { Button("Xong") { dismiss() } } }
    }
}
