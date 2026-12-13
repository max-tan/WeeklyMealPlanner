import SwiftUI

/// Saved favorite recipes. Tap for details, swipe right to plan, swipe left to remove.
struct FavoritesView: View {
    // Shared singleton, not view-owned state, so @ObservedObject rather than @StateObject.
    @ObservedObject private var store = DataStore.shared

    private var favorites: [Recipe] { store.favoriteRecipes }

    var body: some View {
        Group {
            if favorites.isEmpty {
                VStack {
                    Spacer()
                    Text("No favorites yet.\nTap the heart on a recipe to save it here.")
                        .multilineTextAlignment(.center)
                        .foregroundStyle(.secondary)
                        .padding(.horizontal, 32)
                    Spacer()
                }
            } else {
                List {
                    ForEach(favorites, id: \.id) { recipe in
                        NavigationLink {
                            RecipeDetailView(recipe: recipe)
                        } label: {
                            FavoriteRow(recipe: recipe)
                        }
                        // Leading (non-destructive) and trailing (destructive) swipes are kept on
                        // opposite edges to match the system convention users already expect.
                        .swipeActions(edge: .leading) {
                            NavigationLink {
                                AddMealView(recipe: recipe)
                            } label: {
                                Label("Plan", systemImage: "calendar.badge.plus")
                            }
                            .tint(.orange)
                        }
                        .swipeActions(edge: .trailing) {
                            Button(role: .destructive) {
                                store.removeFavorite(recipe.id)
                            } label: {
                                Label("Remove", systemImage: "trash")
                            }
                        }
                    }
                }
                .listStyle(.plain)
            }
        }
        .navigationTitle("Favorites")
    }
}

private struct FavoriteRow: View {
    let recipe: Recipe

    var body: some View {
        HStack {
            Image(systemName: recipe.symbolName)
                .foregroundStyle(.orange)
                .frame(width: 44, height: 44)
            VStack(alignment: .leading) {
                Text(recipe.name)
                Text("\(recipe.cuisine) · \(recipe.prepMinutes) min · serves \(recipe.servings)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
    }
}
