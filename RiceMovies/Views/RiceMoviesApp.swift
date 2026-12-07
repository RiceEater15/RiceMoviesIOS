import SwiftUI

@main
struct RiceMoviesApp: App {
    @StateObject private var library = MovieLibrary()
    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(library)
                .preferredColorScheme(.dark)
                .tint(Color.riceRed)
        }
    }
}

extension Color {
    static let riceRed = Color(red: 0.90, green: 0.035, blue: 0.08)
    static let riceBlack = Color(red: 0.035, green: 0.035, blue: 0.04)
    static let riceSurface = Color(red: 0.09, green: 0.09, blue: 0.10)
}
