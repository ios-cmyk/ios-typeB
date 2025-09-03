import SwiftUI

struct ContentView: View {
    @StateObject private var sessionManager = SessionManager.shared
    @State private var selectedTab: TabItem = .home

    var body: some View {
        ZStack {
            if sessionManager.isInitializing {
                SplashScreenView()
            } else if sessionManager.isAuthenticated {
                CustomTabView(selectedTab: $selectedTab)
                    .accentColor(.primary)
            } else {
                LoginView()
                    .withToast()
            }
        }
        .environmentObject(sessionManager)
        .onAppear {
            logDebugInfo()
            refreshAuthenticationIfNeeded()
        }
    }

    private func logDebugInfo() {
        #if DEBUG
        print("🔥 ContentView appeared!")
        print("🔥 SessionManager isAuthenticated: \(sessionManager.isAuthenticated)")
        print("🔥 SessionManager isInitializing: \(sessionManager.isInitializing)")
        print("🔥 SessionManager currentUser: \(sessionManager.currentUser?.email ?? "nil")")
        #endif
    }

    private func refreshAuthenticationIfNeeded() {
        Task {
            #if DEBUG
            print("🔥 Manually triggering fetchCurrentUser...")
            #endif
            await sessionManager.fetchCurrentUser()
        }
    }
}

// MARK: - Splash Screen View

struct CustomTabView: View {
    @Binding var selectedTab: TabItem

    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView()
                .tabItem {
                    TabItemView(
                        item: .home,
                        isSelected: selectedTab == .home
                    )
                }
                .tag(TabItem.home)

            TopRatedView()
                .tabItem {
                    TabItemView(
                        item: .topRated,
                        isSelected: selectedTab == .topRated
                    )
                }
                .tag(TabItem.topRated)

            NewsView()
                .tabItem {
                    TabItemView(
                        item: .news,
                        isSelected: selectedTab == .news
                    )
                }
                .tag(TabItem.news)

            ChatView()
                .tabItem {
                    TabItemView(
                        item: .chat,
                        isSelected: selectedTab == .chat
                    )
                }
                .tag(TabItem.chat)

            ProfileView()
                .tabItem {
                    TabItemView(
                        item: .profile,
                        isSelected: selectedTab == .profile
                    )
                }
                .tag(TabItem.profile)
        }
    }
}

// MARK: - Tab Item Enum

enum TabItem: CaseIterable {
    case home
    case topRated
    case news
    case chat
    case profile

    var title: String {
        switch self {
        case .home: return "Home"
        case .topRated: return "Top Rated"
        case .news: return "News"
        case .chat: return "Chat"
        case .profile: return "Profile"
        }
    }

    var iconName: String {
        switch self {
        case .home: return "home_icon"
        case .topRated: return "star_icon"
        case .news: return "news_icon"
        case .chat: return "chat_icon"
        case .profile: return "profile_icon"
        }
    }

    var selectedIconName: String {
        switch self {
        case .home: return "home_icon_selected"
        case .topRated: return "star_icon"
        case .news: return "news_icon"
        case .chat: return "chat_icon"
        case .profile: return "profile_icon_selected"
        }
    }
}

// MARK: - Tab Item View

struct TabItemView: View {
    let item: TabItem
    let isSelected: Bool

    var body: some View {
        VStack(spacing: 4) {
            Image(isSelected ? item.selectedIconName : item.iconName)
                .font(.system(size: 20))

            Text(item.title)
                .tabText()
                .foregroundColor(isSelected ? .primary : .secondary)
        }
    }
}

extension Text {
    func tabText() -> some View {
        font(.caption2)
            .fontWeight(.medium)
    }
}

// MARK: - Preview

#Preview {
    ContentView()
}
