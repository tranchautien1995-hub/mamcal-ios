import Foundation
import Combine

@MainActor final class JournalStore: ObservableObject {
    @Published private(set) var journal = Journal()
    @Published var error: String?
    @Published private(set) var locked = false
    private let url: URL

    init(url: URL? = nil) {
        #if DEBUG
        if ProcessInfo.processInfo.arguments.contains("--screenshots") {
            self.url = FileManager.default.temporaryDirectory.appendingPathComponent("mamcal-screenshot-preview.json")
            self.journal = ScreenshotData.journal()
            return
        }
        #endif
        self.url = url ?? FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("MamCal", isDirectory: true).appendingPathComponent("journal.json")
        guard FileManager.default.fileExists(atPath: self.url.path) else { return }
        do {
            let loaded = try JSONDecoder().decode(Journal.self, from: Data(contentsOf: self.url))
            guard loaded.isValid else { throw StoreError.invalidBackup }
            journal = loaded
        } catch {
            locked = true
            self.error = "Không đọc được dữ liệu. File gốc được giữ nguyên. Hãy khôi phục bản sao lưu trong Cài đặt."
        }
    }
    func log(_ date: Date) -> DailyLog { journal.days[DayKey.string(date)] ?? DailyLog() }
    func goal(_ date: Date) -> MonthGoal { journal.goals[DayKey.month(date)] ?? MonthGoal() }
    func hasGoal(_ date: Date) -> Bool { journal.goals[DayKey.month(date)] != nil }

    @discardableResult private func commit(_ updated: Journal) -> Bool {
        do {
            guard updated.isValid else { throw StoreError.invalidBackup }
            let data = try JSONEncoder().encode(updated)
            try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
            try data.write(to: url, options: .atomic)
            journal = updated
            return true
        } catch {
            self.error = "Chưa lưu được: \(error.localizedDescription)"
            return false
        }
    }
    @discardableResult func put(_ food: FoodEntry, on date: Date) -> Bool {
        guard !locked, food.isValid else { return false }
        var next = journal
        let key = DayKey.string(date)
        var log = next.days[key] ?? DailyLog()
        if let i = log.foods.firstIndex(where: { $0.id == food.id }) { log.foods[i] = food }
        else { log.foods.append(food) }
        next.days[key] = log
        return commit(next)
    }
    func remove(_ id: UUID, on date: Date) {
        guard !locked else { return }
        var next = journal
        next.days[DayKey.string(date)]?.foods.removeAll { $0.id == id }
        _ = commit(next)
    }
    @discardableResult func setWeight(_ weight: Double?, on date: Date) -> Bool {
        guard !locked, weight == nil || (weight!.isFinite && (20...400).contains(weight!)) else { return false }
        var next = journal
        let key = DayKey.string(date)
        var log = next.days[key] ?? DailyLog()
        log.weight = weight
        next.days[key] = log
        return commit(next)
    }
    @discardableResult func setGoal(_ goal: MonthGoal, on date: Date) -> Bool {
        guard !locked else { return false }
        var next = journal
        next.goals[DayKey.month(date)] = goal
        return commit(next)
    }
    func export() throws -> Data {
        if locked { return try Data(contentsOf: url) }
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        return try encoder.encode(journal)
    }
    @discardableResult func restore(_ data: Data) -> Bool {
        do {
            guard data.count < 30_000_000 else { throw StoreError.invalidBackup }
            let imported = try JSONDecoder().decode(Journal.self, from: data)
            guard imported.isValid else { throw StoreError.invalidBackup }
            // Keep the original before replacement, including unreadable originals.
            if FileManager.default.fileExists(atPath: url.path) {
                let backup = url.deletingPathExtension().appendingPathExtension("before-restore-\(UUID().uuidString).json")
                try FileManager.default.copyItem(at: url, to: backup)
            }
            guard commit(imported) else { return false }
            locked = false
            return true
        } catch {
            self.error = "Không thể khôi phục: \(error.localizedDescription)"
            return false
        }
    }
}

enum StoreError: LocalizedError {
    case invalidBackup
    var errorDescription: String? { "Dữ liệu không hợp lệ hoặc phiên bản sao lưu chưa được hỗ trợ." }
}
