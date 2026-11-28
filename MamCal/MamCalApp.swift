import SwiftUI

@main struct MamCalApp: App {
    @StateObject private var store = JournalStore()
    @AppStorage("appearance") private var appearance = "system"
    @Environment(\.scenePhase) private var scenePhase
    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(store)
                .accentColor(Theme.green)
                .preferredColorScheme(appearance == "light" ? .light : (appearance == "dark" ? .dark : nil))
                .environment(\.locale, Locale(identifier: "vi_VN"))
                .onAppear { ReminderService.refresh(store: store) }
                .onChange(of: scenePhase) { phase in
                    if phase == .active { ReminderService.refresh(store: store) }
                }
                .alert("Thông báo", isPresented: Binding(get: { store.error != nil }, set: { if !$0 { store.error = nil } })) {
                    Button("Đã hiểu") { store.error = nil }
                } message: { Text(store.error ?? "") }
        }
    }
}
