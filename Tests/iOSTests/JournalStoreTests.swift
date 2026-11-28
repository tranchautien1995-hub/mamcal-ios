import XCTest
@testable import MamCal

final class JournalStoreTests: XCTestCase {
    @MainActor func testSaveEditDeleteAndReload() throws {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString).appendingPathComponent("journal.json")
        defer { try? FileManager.default.removeItem(at: url.deletingLastPathComponent()) }
        let store = JournalStore(url: url)
        let day = DayKey.date("2026-11-28")!
        var food = FoodEntry(name: "Cơm", grams: 100, nutrients: Nutrients(calories: 130), meal: .lunch)
        XCTAssertTrue(store.put(food, on: day))
        food.nutrients.calories = 260
        XCTAssertTrue(store.put(food, on: day))
        XCTAssertEqual(store.log(day).foods.count, 1)
        XCTAssertTrue(store.setWeight(62.5, on: day))
        let reloaded = JournalStore(url: url)
        XCTAssertEqual(reloaded.log(day).total.calories, 260)
        XCTAssertEqual(reloaded.log(day).weight, 62.5)
        reloaded.remove(food.id, on: day)
        XCTAssertEqual(reloaded.log(day).total.calories, 0)
        XCTAssertEqual(reloaded.log(day).weight, 62.5)
    }
    @MainActor func testInvalidRestoreKeepsExistingData() throws {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString).appendingPathComponent("journal.json")
        defer { try? FileManager.default.removeItem(at: url.deletingLastPathComponent()) }
        let store = JournalStore(url: url)
        let day = DayKey.date("2026-11-28")!
        XCTAssertTrue(store.setWeight(60, on: day))
        let before = try Data(contentsOf: url)
        XCTAssertFalse(store.restore(Data("{}".utf8)))
        XCTAssertEqual(try Data(contentsOf: url), before)
        XCTAssertEqual(store.log(day).weight, 60)
    }
    @MainActor func testCorruptOriginalIsPreservedUntilValidRecovery() throws {
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: dir) }
        let url = dir.appendingPathComponent("journal.json")
        let broken = Data("broken data".utf8)
        try broken.write(to: url)
        let store = JournalStore(url: url)
        XCTAssertTrue(store.locked)
        XCTAssertFalse(store.setWeight(60, on: Date()))
        XCTAssertEqual(try Data(contentsOf: url), broken)
        XCTAssertTrue(store.restore(try JSONEncoder().encode(Journal())))
        XCTAssertFalse(store.locked)
        let backups = try FileManager.default.contentsOfDirectory(at: dir, includingPropertiesForKeys: nil).filter { $0.lastPathComponent.contains("before-restore") }
        XCTAssertEqual(backups.count, 1)
        XCTAssertEqual(try Data(contentsOf: backups[0]), broken)
    }
}
