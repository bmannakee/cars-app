import SwiftData
import SwiftUI

@main
struct CarsApp: App {
    private let container: ModelContainer
    private let storageMode: StorageMode
    @State private var notificationManager = NotificationManager()

    init() {
        let setup = ModelContainerFactory.makeLive()
        self.container = setup.container
        self.storageMode = setup.mode

        // Match navigation bar surfaces to the Nightpass deep navy ground.
        let navAppearance = UINavigationBarAppearance()
        navAppearance.configureWithOpaqueBackground()
        navAppearance.backgroundColor = UIColor(red: 0.043, green: 0.063, blue: 0.125, alpha: 1)
        navAppearance.titleTextAttributes = [
            .foregroundColor: UIColor(red: 0.949, green: 0.937, blue: 0.902, alpha: 1)
        ]
        navAppearance.largeTitleTextAttributes = [
            .foregroundColor: UIColor(red: 0.949, green: 0.937, blue: 0.902, alpha: 1)
        ]
        navAppearance.shadowColor = UIColor(red: 0.165, green: 0.208, blue: 0.400, alpha: 0.6)

        UINavigationBar.appearance().standardAppearance = navAppearance
        UINavigationBar.appearance().scrollEdgeAppearance = navAppearance
        UINavigationBar.appearance().compactAppearance = navAppearance
    }

    var body: some Scene {
        WindowGroup {
            ContentView(storageMode: storageMode)
                .environment(notificationManager)
                .preferredColorScheme(.dark)
        }
        .modelContainer(container)
    }
}
