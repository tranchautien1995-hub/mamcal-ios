import Foundation
import UserNotifications

enum ReminderService {
    private static let id = "mamcal.weekly"
    static func setEnabled(_ enabled: Bool) async throws -> Bool {
        let center = UNUserNotificationCenter.current()
        if !enabled {
            center.removePendingNotificationRequests(withIdentifiers: [id])
            UserDefaults.standard.set(false, forKey: "weeklyReminder")
            return false
        }
        let allowed = try await center.requestAuthorization(options: [.alert, .sound])
        UserDefaults.standard.set(allowed, forKey: "weeklyReminder")
        return allowed
    }
    @MainActor static func refresh(store: JournalStore) {
        let center = UNUserNotificationCenter.current()
        guard UserDefaults.standard.bool(forKey: "weeklyReminder") else { return }
        // iOS cannot guarantee background computation. A local reminder opens the latest on-device review.
        let content = UNMutableNotificationContent()
        content.title = "Nhìn lại tuần cùng MầmCal 🌱"
        content.body = "Đến lúc ghi cân và xem nhận xét 7 ngày mới nhất trong app."
        content.sound = .default
        var parts = DateComponents()
        parts.weekday = 1; parts.hour = 20; parts.minute = 0
        let request = UNNotificationRequest(identifier: id, content: content,
                                             trigger: UNCalendarNotificationTrigger(dateMatching: parts, repeats: true))
        center.add(request) { error in
            if error != nil { DispatchQueue.main.async { store.error = "Chưa đặt được nhắc tuần. Bạn có thể bật lại trong Cài đặt." } }
        }
    }
}
