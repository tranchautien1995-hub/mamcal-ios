import SwiftUI

struct RootView: View {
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
    }
}
