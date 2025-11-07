import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var store: WineStore

    var body: some View {
        TabView {
            WineListView()
                .environmentObject(store)
                .tabItem {
                    Label("Cellar", systemImage: "wineglass")
                }

            CellarSummaryView()
                .environmentObject(store)
                .tabItem {
                    Label("Summary", systemImage: "chart.bar")
                }

            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gear")
                }
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(WineStore())
}
