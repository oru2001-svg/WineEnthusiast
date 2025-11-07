import SwiftUI

@main
public struct WineEnthusiastApp: App {
    @StateObject private var store = WineStore()

    public init() {}

    public var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(store)
        }
    }
}
