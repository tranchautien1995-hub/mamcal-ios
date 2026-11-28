#if DEBUG
import Foundation

// Only used by the CI simulator with an explicit launch argument. Never included in Release IPA.
enum ScreenshotData {
    static func journal() -> Journal {
        var journal = Journal()
        journal.goals[DayKey.month(Date())] = MonthGoal()
        for i in 0..<28 {
            let date = DayKey.adding(-i, to: Date())
            let kcal: Double = i == 0 ? 2360 : (i % 3 == 0 ? 2230 : 2640)
            let food = FoodEntry(name: "Cơm gà, rau xanh & trái cây", grams: 900,
                                 nutrients: Nutrients(calories: kcal, carbs: 284, protein: 112,
                                                      fat: 76, fiber: 23, sugar: 32, sodium: 1750),
                                 meal: .lunch, estimated: true)
            journal.days[DayKey.string(date)] = DailyLog(foods: [food], weight: 60 + Double(28 - i) * 0.035)
        }
        return journal
    }
}
#endif
