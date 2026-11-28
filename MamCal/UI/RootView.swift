import SwiftUI

struct RootView: View {
    @State private var menuPreview = false
    var body: some View {
        TabView {
            NavigationView { CalendarHome() }.navigationViewStyle(.stack)
                .tabItem { Label("Nhật ký", systemImage: "calendar") }
            NavigationView { WeightView() }.navigationViewStyle(.stack)
                .tabItem { Label("Cân nặng", systemImage: "chart.xyaxis.line") }
            NavigationView { GoalView() }.navigationViewStyle(.stack)
                .tabItem { Label("Mục tiêu", systemImage: "target") }
            NavigationView { SettingsView() }.navigationViewStyle(.stack)
                .tabItem { Label("Cài đặt", systemImage: "slider.horizontal.3") }
        }
        .onAppear {
            #if DEBUG
            menuPreview = ProcessInfo.processInfo.arguments.contains("--menu-preview")
            #endif
        }
        .sheet(isPresented: $menuPreview) {
            NavigationView { FoodComposer(date: Date()) }.navigationViewStyle(.stack)
        }
    }
}
