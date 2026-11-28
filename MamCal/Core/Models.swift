import Foundation

enum DayKey {
    static var calendar: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.firstWeekday = 2
        return c
    }
    static func string(_ date: Date) -> String {
        let parts = calendar.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", parts.year!, parts.month!, parts.day!)
    }
    static func date(_ key: String) -> Date? {
        let p = key.split(separator: "-").compactMap { Int($0) }
        guard p.count == 3 else { return nil }
        let c = DateComponents(year: p[0], month: p[1], day: p[2], hour: 12)
        guard let d = calendar.date(from: c), string(d) == key else { return nil }
        return d
    }
    static func month(_ date: Date) -> String { String(string(date).prefix(7)) }
    static func adding(_ days: Int, to date: Date) -> Date {
        calendar.date(byAdding: .day, value: days, to: date)!
    }
    static func title(_ date: Date, format: String = "d MMMM, yyyy") -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "vi_VN")
        f.calendar = calendar
        f.dateFormat = format
        return f.string(from: date)
    }
}

struct Nutrients: Codable, Equatable {
    var calories: Double = 0
    var carbs: Double = 0
    var protein: Double = 0
    var fat: Double = 0
    var fiber: Double = 0
    var sugar: Double = 0
    var sodium: Double = 0
    static let zero = Nutrients()
    static func + (lhs: Self, rhs: Self) -> Self {
        Nutrients(calories: lhs.calories + rhs.calories, carbs: lhs.carbs + rhs.carbs,
                  protein: lhs.protein + rhs.protein, fat: lhs.fat + rhs.fat,
                  fiber: lhs.fiber + rhs.fiber, sugar: lhs.sugar + rhs.sugar,
                  sodium: lhs.sodium + rhs.sodium)
    }
    func scaled(_ scale: Double) -> Self {
        Nutrients(calories: calories * scale, carbs: carbs * scale, protein: protein * scale,
                  fat: fat * scale, fiber: fiber * scale, sugar: sugar * scale, sodium: sodium * scale)
    }
    var isValid: Bool {
        [calories, carbs, protein, fat, fiber, sugar, sodium].allSatisfy { $0.isFinite && $0 >= 0 && $0 <= 100_000 }
    }
}

enum MealKind: String, Codable, CaseIterable, Identifiable {
    case breakfast = "Bữa sáng", lunch = "Bữa trưa", dinner = "Bữa tối", snack = "Bữa phụ"
    var id: String { rawValue }
    var symbol: String {
        switch self {
        case .breakfast: return "sunrise.fill"
        case .lunch: return "sun.max.fill"
        case .dinner: return "moon.stars.fill"
        case .snack: return "leaf.fill"
        }
    }
}

struct MenuServing: Codable, Equatable {
    var menuID: String
    var size: MenuSize
    var unit: String
    var quantity: Double
    var label: String { "\(quantity.portionAmount) \(unit) \(size.rawValue.lowercased())" }
    var isValid: Bool {
        !menuID.isEmpty && menuID.count <= 200 && !unit.isEmpty && unit.count <= 30 &&
        quantity.isFinite && quantity > 0 && quantity <= 20
    }
}

struct FoodEntry: Codable, Identifiable, Equatable {
    var id = UUID()
    var name: String
    var grams: Double
    var nutrients: Nutrients // Values for the entire consumed portion, not per 100 g.
    var meal: MealKind
    var estimated = false
    var serving: MenuServing? = nil
    var portionDescription: String { serving?.label ?? "\(grams.whole) g" }
    var isValid: Bool {
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && name.count <= 200 &&
        grams.isFinite && grams > 0 && grams <= 20_000 && nutrients.isValid && (serving?.isValid ?? true)
    }
}

struct DailyLog: Codable, Equatable {
    var foods: [FoodEntry] = []
    var weight: Double?
    var total: Nutrients { foods.reduce(.zero) { $0 + $1.nutrients } }
}

struct MonthGoal: Codable, Equatable {
    // User-set targets, never inferred from a promised weight outcome.
    var daily = Nutrients(calories: 2500, carbs: 310, protein: 125, fat: 85, fiber: 28, sugar: 50, sodium: 2300)
    var weightChange: Double = 2
    var startingWeight: Double = 60
    var isValid: Bool {
        daily.isValid && daily.calories >= 500 && daily.calories <= 10_000 &&
        weightChange.isFinite && abs(weightChange) <= 20 &&
        startingWeight.isFinite && (20...400).contains(startingWeight)
    }
    func reached(_ total: Double) -> Bool { total >= daily.calories }
}

struct Journal: Codable {
    var version = 1
    var days: [String: DailyLog] = [:]
    var goals: [String: MonthGoal] = [:]
    var isValid: Bool {
        guard version == 1, days.count <= 40_000, goals.count <= 2_000 else { return false }
        return days.allSatisfy { key, log in
            DayKey.date(key) != nil && log.foods.count <= 500 &&
            Set(log.foods.map(\.id)).count == log.foods.count && log.foods.allSatisfy(\.isValid) &&
            (log.weight == nil || (log.weight!.isFinite && (20...400).contains(log.weight!)))
        } && goals.allSatisfy { key, goal in
            DayKey.date(key + "-01") != nil && goal.isValid
        }
    }
}

struct WeekReview {
    let recentAverage: Double
    let previousAverage: Double
    let recentCount: Int
    let previousCount: Int
    var change: Double { recentAverage - previousAverage }
    var commentary: String {
        let direction = change > 0.05 ? "tăng" : (change < -0.05 ? "giảm" : "ổn định")
        let amount = abs(change) < 0.05 ? "" : " \(abs(change).formattedOne) kg"
        return "Cân nặng trung bình \(direction)\(amount) so với 7 ngày trước. Đã ghi \(recentCount)/7 ngày tuần này và \(previousCount)/7 ngày tuần trước. Hãy theo dõi thêm để nhận ra xu hướng; nước và thời điểm cân có thể làm số đo thay đổi."
    }
    static func calculate(days: [String: DailyLog], ending: Date) -> WeekReview? {
        func weights(_ range: Range<Int>) -> [Double] {
            range.compactMap { days[DayKey.string(DayKey.adding(-$0, to: ending))]?.weight }
        }
        let recent = weights(0..<7), previous = weights(7..<14)
        guard recent.count >= 2, previous.count >= 2 else { return nil }
        return WeekReview(recentAverage: recent.reduce(0, +) / Double(recent.count),
                          previousAverage: previous.reduce(0, +) / Double(previous.count),
                          recentCount: recent.count, previousCount: previous.count)
    }
}

extension Double {
    var portionAmount: String { self == rounded() ? whole : String(self) }
    var formattedOne: String { String(format: "%.1f", self) }
    var whole: String { String(format: "%.0f", self) }
}

enum NumberInput {
    static func parse(_ text: String) -> Double? {
        guard let value = Double(text.trimmingCharacters(in: .whitespacesAndNewlines).replacingOccurrences(of: ",", with: ".")), value.isFinite else { return nil }
        return value
    }
}
