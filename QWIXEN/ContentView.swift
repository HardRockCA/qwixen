import SwiftUI

struct ContentView: View {
    @EnvironmentObject var state: GameState

    var body: some View {
        ZStack {
            if state.showTitleScreen {
                TitleScreen()
                    .transition(.opacity)
            } else {
                MainGameView()
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.3), value: state.showTitleScreen)
    }
}
