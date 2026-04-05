import SwiftUI

@main
struct GojuuonApp: App {
    @StateObject private var gameModel = GameModel()

    var body: some Scene {
        WindowGroup {
            HomeView()
                .environmentObject(gameModel)
                .preferredColorScheme(.dark)
        }
    }
}
