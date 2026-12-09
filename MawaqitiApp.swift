import SwiftUI

@main
struct MawaqitiApp: App {
    @StateObject private var store = PrayerStore()
    @StateObject private var loc = LocationManager()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(store)
                .environmentObject(loc)
                .environment(\.layoutDirection, .rightToLeft)
                .environment(\.locale, Locale(identifier: "ar"))
                .tint(Theme.accent)
        }
    }
}

enum Theme {
    static let accent = Color(red: 0.05, green: 0.50, blue: 0.42)
    static let deep = Color(red: 0.03, green: 0.22, blue: 0.20)
}

struct RootView: View {
    @EnvironmentObject var store: PrayerStore
    @EnvironmentObject var loc: LocationManager

    var body: some View {
        TabView {
            HomeView().tabItem { Label("المواقيت", systemImage: "clock.fill") }
            QiblaView().tabItem { Label("القبلة", systemImage: "location.north.line.fill") }
            AzkarView().tabItem { Label("الأذكار", systemImage: "book.fill") }
            TasbihView().tabItem { Label("المسبحة", systemImage: "circle.grid.3x3.fill") }
            SettingsView().tabItem { Label("الإعدادات", systemImage: "gearshape.fill") }
        }
        .onAppear { loc.start() }
        .onReceive(loc.$coordinate) { c in
            store.coordinate = c
            store.scheduleNotifications()
        }
    }
}
