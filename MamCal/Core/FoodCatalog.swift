import Foundation

struct CatalogFood: Identifiable {
    var id: String { name }
    let name: String
    let emoji: String
    let per100: Nutrients
    let portion: Double
    var subtitle: String { "\(per100.calories.whole) kcal / 100 g" }
}

enum FoodCatalog {
    // Rounded generic reference values; preparation and brands change nutrition.
    // Foods are cooked unless the name says otherwise. Values are per 100 g edible portion.
    static let all: [CatalogFood] = [
        food("Cơm trắng", "🍚", 130, 28.2, 2.7, 0.3, 0.4, 0.1, 1, 150),
        food("Cơm gạo lứt", "🍚", 123, 25.6, 2.7, 1, 1.6, 0.2, 4, 150),
        food("Ức gà chín, bỏ da", "🍗", 165, 0, 31, 3.6, 0, 0, 74, 150),
        food("Thịt bò nạc chín", "🥩", 217, 0, 26, 12, 0, 0, 60, 100),
        food("Thịt heo nạc chín", "🥩", 196, 0, 29, 8, 0, 0, 62, 100),
        food("Cá hồi chín", "🐟", 206, 0, 22, 12, 0, 0, 61, 120),
        food("Cá ngừ ngâm nước, để ráo", "🐟", 116, 0, 26, 0.8, 0, 0, 247, 100),
        food("Tôm luộc", "🦐", 99, 0.2, 24, 0.3, 0, 0, 111, 100),
        food("Trứng luộc", "🥚", 155, 1.1, 12.6, 10.6, 0, 1.1, 124, 50),
        food("Đậu phụ", "🧊", 76, 1.9, 8.1, 4.8, 0.3, 0.6, 7, 100),
        food("Khoai lang luộc", "🍠", 76, 17.7, 1.4, 0.1, 2.5, 5.7, 27, 150),
        food("Khoai tây luộc", "🥔", 87, 20.1, 1.9, 0.1, 1.8, 0.9, 4, 150),
        food("Yến mạch khô", "🥣", 379, 67.7, 13.2, 6.5, 10.1, 1, 6, 50),
        food("Bánh mì trắng", "🥖", 266, 49.4, 8.9, 3.3, 2.7, 5.7, 490, 60),
        food("Bánh mì nguyên cám", "🍞", 247, 41, 13, 4.2, 7, 5, 400, 60),
        food("Bún tươi", "🍜", 109, 24.9, 0.9, 0.2, 1, 0, 19, 150),
        food("Mì pasta luộc", "🍝", 158, 30.9, 5.8, 0.9, 1.8, 0.6, 1, 150),
        food("Chuối", "🍌", 89, 22.8, 1.1, 0.3, 2.6, 12.2, 1, 120),
        food("Táo có vỏ", "🍎", 52, 13.8, 0.3, 0.2, 2.4, 10.4, 1, 180),
        food("Cam", "🍊", 47, 11.8, 0.9, 0.1, 2.4, 9.4, 0, 150),
        food("Bơ quả", "🥑", 160, 8.5, 2, 14.7, 6.7, 0.7, 7, 100),
        food("Xoài", "🥭", 60, 15, 0.8, 0.4, 1.6, 13.7, 1, 150),
        food("Đu đủ", "🍈", 43, 10.8, 0.5, 0.3, 1.7, 7.8, 8, 150),
        food("Dưa hấu", "🍉", 30, 7.6, 0.6, 0.2, 0.4, 6.2, 1, 200),
        food("Bông cải xanh luộc", "🥦", 35, 7.2, 2.4, 0.4, 3.3, 1.4, 41, 100),
        food("Cà rốt luộc", "🥕", 35, 8.2, 0.8, 0.2, 3, 3.5, 58, 100),
        food("Rau bina luộc", "🥬", 23, 3.8, 3, 0.3, 2.4, 0.4, 70, 100),
        food("Dưa leo có vỏ", "🥒", 15, 3.6, 0.7, 0.1, 0.5, 1.7, 2, 100),
        food("Cà chua", "🍅", 18, 3.9, 0.9, 0.2, 1.2, 2.6, 5, 100),
        food("Đậu đỏ luộc", "🫘", 127, 22.8, 8.7, 0.5, 6.4, 0.3, 1, 100),
        food("Sữa bò nguyên kem", "🥛", 61, 4.8, 3.2, 3.3, 0, 5.1, 43, 200),
        food("Sữa chua không đường", "🥛", 61, 4.7, 3.5, 3.3, 0, 4.7, 46, 100),
        food("Sữa chua Hy Lạp không béo", "🥛", 59, 3.6, 10.2, 0.4, 0, 3.2, 36, 100),
        food("Đậu phộng rang không muối", "🥜", 587, 21.3, 24.4, 49.7, 8.4, 4.9, 6, 30),
        food("Hạnh nhân", "🥜", 579, 21.6, 21.2, 49.9, 12.5, 4.4, 1, 30),
        food("Bơ đậu phộng", "🥜", 588, 20, 25, 50, 6, 9, 460, 20),
        food("Dầu ô liu", "🫒", 884, 0, 0, 100, 0, 0, 2, 10),
        food("Đường cát", "🍬", 387, 100, 0, 0, 0, 100, 1, 10)
    ]
    private static func food(_ name: String, _ emoji: String, _ kcal: Double, _ c: Double,
                             _ p: Double, _ f: Double, _ fiber: Double, _ sugar: Double,
                             _ sodium: Double, _ portion: Double) -> CatalogFood {
        CatalogFood(name: name, emoji: emoji, per100: Nutrients(calories: kcal, carbs: c,
                    protein: p, fat: f, fiber: fiber, sugar: sugar, sodium: sodium), portion: portion)
    }
    static func search(_ query: String) -> [CatalogFood] {
        guard !query.isEmpty else { return all }
        return all.filter { $0.name.folding(options: [.diacriticInsensitive, .caseInsensitive], locale: .current)
            .contains(query.folding(options: [.diacriticInsensitive, .caseInsensitive], locale: .current)) }
    }
}
