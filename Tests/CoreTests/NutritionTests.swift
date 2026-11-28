import XCTest
@testable import MamCalCore

final class NutritionTests: XCTestCase {
    func testPortionAndMealTotals() {
        let bun = FoodCatalog.all.first { $0.name == "Bún bò Huế" }!
        let pho = FoodCatalog.all.first { $0.name == "Phở tái bò" }!
        let largeBun = bun.entry(size: .large, quantity: 1, meal: .lunch)
        let halfSmallPho = pho.entry(size: .small, quantity: 0.5, meal: .breakfast)
        let total = DailyLog(foods: [largeBun, halfSmallPho]).total
        XCTAssertEqual(total.calories, 872, accuracy: 0.001)
        XCTAssertEqual(total.protein, 46.25, accuracy: 0.001)
        XCTAssertEqual(total.carbs, 106.05, accuracy: 0.001)
    }
    func testGoalEqualityCountsAsReached() {
        let goal = MonthGoal()
        XCTAssertFalse(goal.reached(2499.9))
        XCTAssertTrue(goal.reached(2500))
        XCTAssertTrue(goal.reached(3000))
    }
    func testVietnameseDecimalInputAndValidation() {
        XCTAssertEqual(NumberInput.parse(" 62,5 "), 62.5)
        XCTAssertNil(NumberInput.parse("NaN"))
        XCTAssertNil(NumberInput.parse("inf"))
        XCTAssertNil(NumberInput.parse("1.2.3"))
        XCTAssertFalse(Nutrients(calories: -1).isValid)
        XCTAssertFalse(Nutrients(calories: .infinity).isValid)
    }
    func testCalendarLeapYearAndYearBoundary() {
        XCTAssertNotNil(DayKey.date("2024-02-29"))
        XCTAssertNil(DayKey.date("2025-02-29"))
        XCTAssertNil(DayKey.date("2026-13-01"))
        let newYear = DayKey.date("2027-01-01")!
        XCTAssertEqual(DayKey.string(DayKey.adding(-1, to: newYear)), "2026-12-31")
        XCTAssertEqual(DayKey.month(newYear), "2027-01")
    }
    func testWeeklyAverageUsesTwoAdjacentNonoverlappingWindows() {
        let end = DayKey.date("2026-11-28")!
        var days: [String: DailyLog] = [:]
        for i in 0..<14 {
            days[DayKey.string(DayKey.adding(-i, to: end))] = DailyLog(weight: i < 7 ? 62 : 61)
        }
        // Outside both windows and future entries must not affect the result.
        days["2026-11-14"] = DailyLog(weight: 100)
        days["2026-11-29"] = DailyLog(weight: 200)
        let review = WeekReview.calculate(days: days, ending: end)!
        XCTAssertEqual(review.change, 1, accuracy: 0.001)
        XCTAssertEqual(review.recentCount, 7)
        XCTAssertEqual(review.previousCount, 7)
    }
    func testMissingWeighInsAreNotZero() {
        let end = DayKey.date("2026-11-28")!
        var days = ["2026-11-28": DailyLog(weight: 62), "2026-11-27": DailyLog(weight: 64),
                    "2026-11-21": DailyLog(weight: 61), "2026-11-20": DailyLog(weight: 61)]
        XCTAssertEqual(WeekReview.calculate(days: days, ending: end)!.recentAverage, 63)
        days.removeValue(forKey: "2026-11-20")
        XCTAssertNil(WeekReview.calculate(days: days, ending: end))
    }
    func testBackupRejectsUnknownVersionBadDateAndDuplicateFood() throws {
        var journal = Journal()
        journal.version = 2
        XCTAssertFalse(journal.isValid)
        journal = Journal(days: ["2026-02-30": DailyLog()])
        XCTAssertFalse(journal.isValid)
        let food = FoodEntry(name: "Cơm", grams: 100, nutrients: Nutrients(calories: 130), meal: .lunch)
        journal = Journal(days: ["2026-11-28": DailyLog(foods: [food, food])])
        XCTAssertFalse(journal.isValid)
    }
    func testMonthGoalsAndJSONRoundTrip() throws {
        var journal = Journal()
        journal.goals["2026-11"] = MonthGoal()
        journal.goals["2026-12"] = MonthGoal(daily: Nutrients(calories: 2200), weightChange: -1, startingWeight: 65)
        XCTAssertTrue(journal.isValid)
        let decoded = try JSONDecoder().decode(Journal.self, from: JSONEncoder().encode(journal))
        XCTAssertEqual(decoded.goals["2026-11"]?.daily.calories, 2500)
        XCTAssertEqual(decoded.goals["2026-12"]?.daily.calories, 2200)
    }
    func testCatalogSearchWithoutDiacritics() {
        XCTAssertTrue(FoodCatalog.search("bun bo lon").contains { $0.name == "Bún bò Huế" })
        XCTAssertTrue(FoodCatalog.search("pho nam bo").contains { $0.name == "Phở nạm bò" })
        XCTAssertTrue(FoodCatalog.search("com dia").contains { $0.name == "Cơm tấm sườn bì chả" })
        XCTAssertFalse(FoodCatalog.search("pho").contains { $0.name == "Bún bò Huế" })
        XCTAssertTrue(FoodCatalog.all.allSatisfy { $0.referenceNutrients.isValid && $0.referenceGrams > 0 })
    }
    func testMenuSizeSearchAndCategoryFilter() {
        let pho = FoodCatalog.all.first { $0.name == "Phở tái bò" }!
        XCTAssertEqual(FoodCatalog.matchingPortions(of: pho, query: "phở tái lớn").map(\.size), [.large])
        XCTAssertEqual(FoodCatalog.matchingPortions(of: pho, query: "phở tái nhỏ").map(\.size), [.small])
        XCTAssertEqual(FoodCatalog.matchingPortions(of: pho, query: "tô phở tái").count, 3)
        XCTAssertTrue(FoodCatalog.search("", category: .rice).allSatisfy { $0.category == .rice })
        XCTAssertEqual(Set(FoodCatalog.all.map(\.id)).count, FoodCatalog.all.count)
        XCTAssertGreaterThanOrEqual(FoodCatalog.all.count, 60)
    }
    func testFullDishQuantitiesAndServingSnapshotRoundTrip() throws {
        let pho = FoodCatalog.all.first { $0.name == "Phở nạm bò" }!
        let entry = pho.entry(size: .large, quantity: 2, meal: .dinner)
        XCTAssertEqual(entry.nutrients.calories, 1225, accuracy: 0.001)
        XCTAssertEqual(entry.grams, 1550, accuracy: 0.001)
        XCTAssertEqual(entry.portionDescription, "2 tô lớn")
        XCTAssertEqual(try JSONDecoder().decode(FoodEntry.self, from: JSONEncoder().encode(entry)), entry)
        XCTAssertFalse(pho.entry(size: .small, quantity: 0, meal: .lunch).isValid)
        XCTAssertFalse(pho.entry(size: .small, quantity: -1, meal: .lunch).isValid)
        XCTAssertEqual(pho.entry(size: .small, quantity: 0.25, meal: .lunch).serving?.quantity.portionAmount, "0.25")
    }
    func testVersionOneEntriesWithoutServingStillDecode() throws {
        let old = FoodEntry(name: "Cơm", grams: 100, nutrients: Nutrients(calories: 130), meal: .lunch)
        let data = try JSONEncoder().encode(old)
        let object = try JSONSerialization.jsonObject(with: data) as! [String: Any]
        XCTAssertNil(object["serving"])
        let decoded = try JSONDecoder().decode(FoodEntry.self, from: data)
        XCTAssertNil(decoded.serving)
        XCTAssertEqual(decoded.portionDescription, "100 g")
        XCTAssertTrue(decoded.isValid)
    }
}
