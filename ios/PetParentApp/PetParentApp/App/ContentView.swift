import SwiftUI

struct ContentView: View {
    @EnvironmentObject var appState: AppState

    var body: some View {
        Group {
            if appState.hasCompletedOnboarding {
                MainTabView()
            } else {
                OnboardingView()
            }
        }
    }
}

struct MainTabView: View {
    @EnvironmentObject var appState: AppState

    var body: some View {
        TabView(selection: $appState.selectedTab) {
            HomeView()
                .tabItem {
                    Label(AppState.TabItem.home.rawValue,
                          systemImage: AppState.TabItem.home.icon)
                }
                .tag(AppState.TabItem.home)

            LostFoundView()
                .tabItem {
                    Label(AppState.TabItem.lostFound.rawValue,
                          systemImage: AppState.TabItem.lostFound.icon)
                }
                .tag(AppState.TabItem.lostFound)

            RemindersView()
                .tabItem {
                    Label(AppState.TabItem.reminders.rawValue,
                          systemImage: AppState.TabItem.reminders.icon)
                }
                .tag(AppState.TabItem.reminders)

            SafetyView()
                .tabItem {
                    Label(AppState.TabItem.safety.rawValue,
                          systemImage: AppState.TabItem.safety.icon)
                }
                .tag(AppState.TabItem.safety)

            AccountView()
                .tabItem {
                    Label(AppState.TabItem.account.rawValue,
                          systemImage: AppState.TabItem.account.icon)
                }
                .tag(AppState.TabItem.account)
        }
        .tint(Theme.Colors.primary)
    }
}

#Preview {
    ContentView()
        .environmentObject(AppState())
        .environmentObject(SubscriptionManager())
        .environmentObject(NotificationManager())
}
