import SwiftUI

/// Three tabs, each with its own navigation stack — the SwiftUI equivalent of
/// SceneDelegate's UITabBarController + UINavigationController setup.
struct RootTabView: View {
    var body: some View {
        TabView {
            NavigationStack {
                WeeklyPlanView()
            }
            .tabItem { Label("Plan", systemImage: "calendar") }

            NavigationStack {
                RecipeListView()
            }
            .tabItem { Label("Recipes", systemImage: "book.fill") }

            NavigationStack {
                FavoritesView()
            }
            .tabItem { Label("Favorites", systemImage: "heart.fill") }
        }
        .tint(.orange)
    }
}
