import SwiftUI
import StoreKit

@main
struct QWIXENApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    @StateObject private var state = GameState()
    @StateObject private var storeManager = StoreManager.shared
    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(state)
                .environmentObject(storeManager)
                .preferredColorScheme(state.theme == "light" ? .light : .dark)
                .onChange(of: scenePhase) { newPhase in
                    if newPhase == .active {
                        state.checkForNewDay()
                        Task { await storeManager.checkSubscriptionStatus() }
                    } else if newPhase == .background {
                        state.save()
                    }
                }
                .onChange(of: storeManager.isSubscribed) { subscribed in
                    state.qwixenPlus = subscribed
                    state.save()
                }
        }
    }
}
