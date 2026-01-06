import SwiftUI
import SwiftData

@main
struct PetParentApp: App {
    @StateObject private var appState = AppState()
    @StateObject private var subscriptionManager = SubscriptionManager()
    @StateObject private var notificationManager = NotificationManager()

    init() {
        // Configure app on launch
        configureAppearance()
        registerBackgroundTasks()
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(appState)
                .environmentObject(subscriptionManager)
                .environmentObject(notificationManager)
                .modelContainer(for: [
                    Pet.self,
                    Reminder.self,
                    RecallItem.self,
                    LostPost.self,
                    FoundPost.self,
                    Sighting.self,
                    PetFood.self
                ])
                .onAppear {
                    setupApp()
                }
        }
    }

    private func configureAppearance() {
        // Configure global appearance
        let appearance = UINavigationBarAppearance()
        appearance.configureWithOpaqueBackground()
        UINavigationBar.appearance().standardAppearance = appearance
        UINavigationBar.appearance().scrollEdgeAppearance = appearance
    }

    private func registerBackgroundTasks() {
        BackgroundTaskManager.shared.registerTasks()
    }

    private func setupApp() {
        // Request permissions on first launch
        Task {
            await notificationManager.requestAuthorization()
        }

        // Start subscription monitoring
        Task {
            await subscriptionManager.startMonitoring()
        }

        // Schedule background tasks
        BackgroundTaskManager.shared.scheduleRecallCheck()
    }
}

// MARK: - App State
class AppState: ObservableObject {
    @Published var hasCompletedOnboarding: Bool {
        didSet {
            UserDefaults.standard.set(hasCompletedOnboarding, forKey: "hasCompletedOnboarding")
        }
    }

    @Published var selectedTab: TabItem = .home
    @Published var isOfflineMode: Bool = false

    enum TabItem: String, CaseIterable {
        case home = "Home"
        case lostFound = "Lost & Found"
        case reminders = "Reminders"
        case safety = "Safety"
        case account = "Account"

        var icon: String {
            switch self {
            case .home: return "house.fill"
            case .lostFound: return "mappin.and.ellipse"
            case .reminders: return "bell.fill"
            case .safety: return "shield.fill"
            case .account: return "person.fill"
            }
        }
    }

    init() {
        self.hasCompletedOnboarding = UserDefaults.standard.bool(forKey: "hasCompletedOnboarding")
    }
}
