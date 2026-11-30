import SwiftData
import SwiftUI

/// Application entry point configuring SwiftData persistence, first-launch seeding, and root navigation.
@main
struct GearTrackApp: App {
    @State private var appState = AppState()

    private let modelContainer: ModelContainer

    init() {
        do {
            let container = try StorageService.makeModelContainer(inMemory: false)
            self.modelContainer = container
            StorageService.shared.seedInitialDataIfNeeded(context: container.mainContext)
        } catch {
            fatalError("Failed to initialize GearTrack persistent store: \(error.localizedDescription)")
        }
    }

    var body: some Scene {
        WindowGroup {
            Group {
                if appState.isAuthenticated {
                    MainTabView()
                } else {
                    LoginView()
                }
            }
            .environment(appState)
            .preferredColorScheme(.light)
        }
        .modelContainer(modelContainer)
    }
}
