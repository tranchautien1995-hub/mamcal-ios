import Foundation

enum MenuCategory: String, CaseIterable, Identifiable {
    case noodles = "Phở, bún & món nước", rice = "Cơm & món đĩa"
    case bread = "Bánh mì & xôi", light = "Cháo & món nhẹ", snacks = "Ăn vặt & đồ uống"
    var id: String { rawValue }
}

enum MenuSize: String, Codable, CaseIterable, Identifiable {
    case small = "Nhỏ", regular = "Vừa", large = "Lớn"
    var id: String { rawValue }
    // App-defined sample sizes; restaurant serving sizes vary.
    var factor: Double {
        switch self { case .small: return 0.8; case .regular: return 1; case .large: return 1.25 }
    }
}

struct MenuPortion: Identifiable {
    let size: MenuSize
    let grams: Double
    let nutrients: Nutrients
    var id: String { size.id }
}

struct CatalogFood: Identifiable {
    var id: String { name }
    let name: String
    let emoji: String
    let category: MenuCategory
    let unit: String
    let detail: String
    let referenceGrams: Double
    let referenceNutrients: Nutrients
    var portions: [MenuPortion] { MenuSize.allCases.map { portion($0) } }
    func portion(_ size: MenuSize) -> MenuPortion {
        MenuPortion(size: size, grams: referenceGrams * size.factor,
                    nutrients: referenceNutrients.scaled(size.factor))
    }
    func entry(size: MenuSize, quantity: Double, meal: MealKind) -> FoodEntry {
        let chosen = portion(size)
        return FoodEntry(name: "\(name) · \(size.rawValue.lowercased())", grams: chosen.grams * quantity,
                         nutrients: chosen.nutrients.scaled(quantity), meal: meal, estimated: true,
                         serving: MenuServing(menuID: id, size: size, unit: unit, quantity: quantity))
    }
}

enum FoodCatalog {
    // Editable estimates for ONE complete medium serving including the stated accompaniments.
    // These are sample recipes, not measured nutrition for a particular restaurant.
    // Sodium is mg. Other macros are grams. Small=0.8x, large=1.25x medium.
    static let all: [CatalogFood] = [
        dish("Bún bò Huế", "🍜", .noodles, "tô", "Bún, bò, chả, rau và nước dùng", 650, 560, 65, 29, 20, 3, 5, 1900),
        dish("Phở tái bò", "🍜", .noodles, "tô", "Bánh phở, bò tái, rau và nước dùng", 600, 430, 62, 25, 9, 2, 4, 1600),
        dish("Phở nạm bò", "🍜", .noodles, "tô", "Bánh phở, nạm bò, rau và nước dùng", 620, 490, 62, 27, 15, 2, 4, 1650),
        dish("Phở tái nạm", "🍜", .noodles, "tô", "Bò tái và nạm, bánh phở, rau, nước dùng", 650, 530, 65, 31, 16, 2, 4, 1750),
        dish("Phở bò viên", "🍜", .noodles, "tô", "Bánh phở, bò viên, rau và nước dùng", 620, 500, 65, 24, 16, 2, 5, 1900),
        dish("Phở gà", "🍜", .noodles, "tô", "Bánh phở, thịt gà, rau và nước dùng", 600, 450, 61, 29, 10, 2, 4, 1550),
        dish("Bún bò giò heo", "🍜", .noodles, "tô", "Bún bò kèm giò heo, rau và nước dùng", 700, 650, 66, 33, 28, 3, 5, 2100),
        dish("Bún bò đặc biệt", "🍜", .noodles, "tô", "Bò, giò heo, chả, bún và rau", 780, 760, 76, 40, 33, 3.5, 6, 2400),
        dish("Bún riêu cua", "🍜", .noodles, "tô", "Bún, riêu cua, đậu hũ, cà chua và rau", 650, 480, 60, 24, 16, 4, 6, 1800),
        dish("Bún mắm", "🍜", .noodles, "tô", "Bún, cá, tôm, thịt, rau và nước dùng mắm", 700, 580, 66, 32, 21, 4, 7, 2300),
        dish("Bún chả Hà Nội", "🍜", .noodles, "phần", "Bún, thịt nướng, chả, rau và nước chấm", 500, 650, 78, 31, 24, 4, 13, 1800),
        dish("Bún thịt nướng", "🍜", .noodles, "tô", "Bún, thịt nướng, rau, lạc và nước chấm", 450, 610, 78, 27, 21, 4, 12, 1600),
        dish("Bún thịt nướng chả giò", "🍜", .noodles, "tô", "Bún thịt nướng kèm chả giò và nước chấm", 520, 760, 92, 31, 30, 4, 13, 1900),
        dish("Bún đậu mắm tôm", "🍜", .noodles, "phần", "Bún, đậu rán, thịt luộc, chả cốm, rau, mắm tôm", 520, 800, 82, 35, 37, 4, 7, 2200),
        dish("Hủ tiếu Nam Vang", "🍜", .noodles, "tô", "Hủ tiếu, thịt, tôm, trứng cút và rau", 650, 520, 68, 28, 15, 2.5, 5, 1800),
        dish("Hủ tiếu khô", "🍜", .noodles, "tô", "Hủ tiếu, thịt, tôm, sốt trộn và canh kèm", 550, 570, 75, 29, 17, 2.5, 9, 1850),
        dish("Mì Quảng gà", "🍜", .noodles, "tô", "Mì Quảng, gà, lạc, rau và bánh tráng", 500, 600, 73, 30, 21, 3.5, 5, 1600),
        dish("Mì Quảng tôm thịt", "🍜", .noodles, "tô", "Mì, tôm, thịt, lạc, rau và bánh tráng", 520, 620, 75, 31, 22, 3.5, 5, 1750),
        dish("Bánh canh cua", "🍜", .noodles, "tô", "Bánh canh, cua, tôm, thịt và nước dùng", 650, 540, 75, 28, 14, 2, 5, 1900),
        dish("Bánh canh giò heo", "🍜", .noodles, "tô", "Bánh canh, giò heo, rau và nước dùng", 680, 610, 73, 28, 23, 2, 4, 1900),
        dish("Cao lầu", "🍜", .noodles, "tô", "Sợi cao lầu, thịt xá xíu, rau và tóp giòn", 450, 580, 76, 27, 19, 3, 8, 1600),
        dish("Mì hoành thánh", "🍜", .noodles, "tô", "Mì, hoành thánh, xá xíu, rau và nước dùng", 650, 590, 79, 28, 18, 2.5, 6, 2000),

        dish("Cơm tấm sườn bì chả", "🍛", .rice, "đĩa", "Cơm, sườn nướng, bì, chả, rau và nước mắm", 500, 780, 98, 35, 28, 3, 12, 1800),
        dish("Cơm tấm sườn trứng", "🍛", .rice, "đĩa", "Cơm, sườn nướng, trứng ốp la và rau", 480, 760, 91, 34, 29, 2.5, 10, 1700),
        dish("Cơm sườn nướng", "🍛", .rice, "đĩa", "Cơm, sườn, đồ chua và nước chấm", 430, 670, 88, 30, 22, 2.5, 10, 1500),
        dish("Cơm gà xối mỡ", "🍗", .rice, "đĩa", "Cơm, đùi gà chiên, rau và nước chấm", 500, 820, 92, 38, 33, 2, 7, 1700),
        dish("Cơm gà luộc", "🍗", .rice, "đĩa", "Cơm, thịt gà luộc, rau và nước chấm", 450, 620, 81, 36, 17, 2, 5, 1300),
        dish("Cơm gà Hội An", "🍗", .rice, "đĩa", "Cơm gà, gà xé, rau răm và nước trộn", 450, 650, 83, 34, 20, 2.5, 6, 1450),
        dish("Cơm bò lúc lắc", "🥩", .rice, "đĩa", "Cơm, bò xào, hành, ớt chuông và sốt", 480, 720, 88, 35, 25, 3, 9, 1650),
        dish("Cơm thịt kho trứng", "🍛", .rice, "đĩa", "Cơm, thịt kho, trứng, rau và nước kho", 480, 760, 86, 31, 32, 2.5, 9, 1700),
        dish("Cơm cá kho", "🐟", .rice, "đĩa", "Cơm, cá kho, rau luộc và nước kho", 450, 610, 83, 31, 17, 3, 7, 1600),
        dish("Cơm chiên Dương Châu", "🍛", .rice, "đĩa", "Cơm chiên với trứng, tôm, thịt và rau củ", 420, 740, 98, 27, 27, 3, 5, 1700),
        dish("Cơm chiên hải sản", "🍤", .rice, "đĩa", "Cơm chiên, tôm, mực, trứng và rau củ", 450, 710, 93, 32, 23, 3, 4, 1700),
        dish("Cơm chay thập cẩm", "🥬", .rice, "đĩa", "Cơm, đậu hũ, nấm và rau củ", 480, 590, 91, 19, 17, 7, 9, 1350),
        dish("Mì xào bò", "🍝", .rice, "đĩa", "Mì xào với bò, cải và sốt", 450, 700, 85, 31, 26, 4, 6, 1800),
        dish("Nui xào bò", "🍝", .rice, "đĩa", "Nui, bò, cà chua, rau và sốt", 450, 680, 85, 30, 24, 4, 8, 1500),
        dish("Bò né bánh mì", "🥩", .rice, "phần", "Bò, trứng ốp la, pâté và một ổ bánh mì", 400, 750, 65, 39, 37, 3, 6, 1700),

        dish("Bánh mì thịt", "🥖", .bread, "ổ", "Bánh mì, thịt, pâté, rau, đồ chua và sốt", 230, 490, 60, 22, 18, 3, 7, 1250),
        dish("Bánh mì chả", "🥖", .bread, "ổ", "Bánh mì, chả lụa, rau, pâté và sốt", 220, 460, 58, 19, 17, 2.5, 6, 1300),
        dish("Bánh mì ốp la", "🥖", .bread, "ổ", "Bánh mì, hai trứng, rau và sốt", 250, 510, 59, 22, 21, 3, 6, 1100),
        dish("Bánh mì gà xé", "🥖", .bread, "ổ", "Bánh mì, gà xé, rau và sốt", 240, 480, 60, 27, 15, 3, 7, 1200),
        dish("Bánh mì xíu mại", "🥖", .bread, "phần", "Một ổ bánh mì kèm xíu mại và sốt cà", 350, 560, 65, 25, 22, 3, 9, 1450),
        dish("Xôi mặn", "🍙", .bread, "phần", "Xôi, chả, lạp xưởng, ruốc và mỡ hành", 300, 650, 93, 22, 21, 2, 6, 1300),
        dish("Xôi gà", "🍙", .bread, "phần", "Xôi, gà xé, hành phi và sốt", 300, 600, 88, 27, 16, 2, 5, 1100),
        dish("Xôi đậu xanh", "🍙", .bread, "phần", "Xôi đậu xanh kèm muối mè", 250, 500, 94, 13, 8, 4, 3, 350),
        dish("Xôi đậu phộng", "🍙", .bread, "phần", "Xôi đậu phộng và muối mè", 250, 540, 90, 14, 14, 4, 3, 400),
        dish("Xôi xéo", "🍙", .bread, "phần", "Xôi, đậu xanh, hành phi và mỡ", 280, 590, 99, 13, 16, 3.5, 3, 600),
        dish("Bánh bao thịt trứng", "🥟", .bread, "cái", "Bánh bao nhân thịt, miến và trứng", 180, 350, 48, 15, 11, 2, 8, 650),

        dish("Cháo gà", "🥣", .light, "tô", "Cháo, thịt gà, hành và gia vị", 550, 360, 49, 24, 8, 1, 2, 1100),
        dish("Cháo thịt bằm", "🥣", .light, "tô", "Cháo, thịt heo bằm và hành", 550, 350, 48, 20, 9, 1, 2, 1100),
        dish("Cháo sườn", "🥣", .light, "tô", "Cháo sườn heo kèm hành phi", 550, 390, 51, 22, 11, 1, 2, 1150),
        dish("Cháo lòng", "🥣", .light, "tô", "Cháo, lòng, dồi, huyết và rau thơm", 600, 460, 54, 25, 16, 1.5, 2, 1450),
        dish("Cháo cá", "🥣", .light, "tô", "Cháo, cá, rau và gia vị", 550, 340, 48, 25, 6, 1.5, 2, 1100),
        dish("Miến gà", "🍲", .light, "tô", "Miến, thịt gà, rau và nước dùng", 600, 410, 57, 25, 9, 2, 3, 1450),
        dish("Miến lươn", "🍲", .light, "tô", "Miến, lươn, rau và nước dùng", 600, 460, 58, 27, 13, 2, 3, 1550),
        dish("Bánh cuốn chả lụa", "🥟", .light, "đĩa", "Bánh cuốn nhân thịt, chả lụa và nước chấm", 350, 480, 62, 20, 17, 2, 7, 1400),
        dish("Bánh ướt thịt nướng", "🥟", .light, "đĩa", "Bánh ướt, thịt nướng, rau và nước chấm", 380, 530, 69, 24, 18, 3, 9, 1500),

        dish("Bánh xèo", "🥞", .snacks, "phần", "Một bánh xèo tôm thịt, rau cuốn và nước chấm", 350, 550, 56, 20, 27, 5, 7, 1200),
        dish("Gỏi cuốn tôm thịt", "🥬", .snacks, "phần", "Ba cuốn kèm một phần nước chấm", 240, 330, 45, 18, 9, 3, 8, 850),
        dish("Chả giò", "🥟", .snacks, "phần", "Ba cuốn chả giò, rau và nước chấm", 210, 450, 42, 16, 24, 3, 6, 1050),
        dish("Bột chiên trứng", "🍳", .snacks, "đĩa", "Bột chiên, trứng, đu đủ bào và nước chấm", 350, 610, 80, 16, 25, 2, 9, 1400),
        dish("Bánh tráng trộn", "🥗", .snacks, "phần", "Bánh tráng, xoài, trứng cút, khô bò và sốt", 220, 520, 68, 16, 20, 3, 11, 1700),
        dish("Bánh tráng nướng", "🥞", .snacks, "cái", "Bánh tráng, trứng, ruốc, xúc xích và sốt", 150, 350, 35, 12, 18, 1, 5, 900),
        dish("Súp cua", "🥣", .snacks, "tô", "Súp cua, trứng, nấm và bắp", 300, 230, 27, 16, 7, 2, 3, 950),
        dish("Chè đậu xanh", "🍨", .snacks, "ly", "Đậu xanh, đường và nước cốt dừa", 250, 300, 52, 7, 7, 4, 28, 90),
        dish("Chè thập cẩm", "🍨", .snacks, "ly", "Các loại đậu, thạch, đường và nước cốt dừa", 300, 390, 70, 7, 9, 5, 38, 120),
        dish("Bánh flan", "🍮", .snacks, "cái", "Trứng, sữa và caramel", 100, 170, 26, 5, 5, 0, 24, 75),
        dish("Cà phê sữa đá", "☕️", .snacks, "ly", "Cà phê pha sữa đặc, tính cả sữa", 250, 160, 28, 4, 4, 0, 27, 70),
        dish("Trà sữa trân châu", "🧋", .snacks, "ly", "Trà sữa có đường và trân châu", 500, 450, 80, 5, 12, 0.5, 55, 180),
        dish("Sinh tố bơ", "🥑", .snacks, "ly", "Bơ, sữa đặc, sữa tươi và đá", 350, 380, 43, 7, 20, 6, 32, 100),
        dish("Sinh tố xoài", "🥭", .snacks, "ly", "Xoài, sữa đặc, sữa tươi và đá", 350, 290, 55, 5, 6, 2.5, 48, 85),
        dish("Nước mía", "🥤", .snacks, "ly", "Nước mía nguyên vị, chưa thêm topping", 400, 240, 60, 0, 0, 0, 0, 56, 25)
    ]
    private static func dish(_ name: String, _ emoji: String, _ category: MenuCategory,
                             _ unit: String, _ detail: String, _ grams: Double, _ kcal: Double,
                             _ carbs: Double, _ protein: Double, _ fat: Double,
                             _ fiber: Double, _ sugar: Double, _ sodium: Double) -> CatalogFood {
        CatalogFood(name: name, emoji: emoji, category: category, unit: unit, detail: detail,
                    referenceGrams: grams, referenceNutrients: Nutrients(calories: kcal,
                    carbs: carbs, protein: protein, fat: fat, fiber: fiber, sugar: sugar, sodium: sodium))
    }
    static func normalize(_ text: String) -> String {
        text.folding(options: [.diacriticInsensitive, .caseInsensitive], locale: Locale(identifier: "vi_VN"))
            .replacingOccurrences(of: "đ", with: "d")
    }
    static func search(_ query: String, category: MenuCategory? = nil) -> [CatalogFood] {
        let tokens = normalize(query).split(whereSeparator: { $0.isWhitespace }).map(String.init)
        return all.filter { food in
            guard category == nil || food.category == category else { return false }
            let text = normalize("\(food.name) \(food.detail) \(food.unit) nhỏ vừa lớn bé")
            return tokens.allSatisfy { text.contains($0) }
        }
    }
    static func matchingPortions(of food: CatalogFood, query: String) -> [MenuPortion] {
        let tokens = Set(normalize(query).split(whereSeparator: { $0.isWhitespace }).map(String.init))
        if tokens.contains("lon") { return [food.portion(.large)] }
        if tokens.contains("nho") || tokens.contains("be") { return [food.portion(.small)] }
        if tokens.contains("vua") { return [food.portion(.regular)] }
        return food.portions
    }
}
