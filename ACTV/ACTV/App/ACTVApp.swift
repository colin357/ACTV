import SwiftUI

@main
struct ACTVApp: App {
    @StateObject private var authService = AuthService.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
