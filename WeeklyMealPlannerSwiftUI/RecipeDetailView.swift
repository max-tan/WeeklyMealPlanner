import SwiftUI
// Color(.secondarySystemBackground) below is a UIKit asset-catalog color; SwiftUI exposes it
// through this import rather than its own Color API.
import UIKit

/// Detail screen: one recipe with image, ingredients, instructions and actions.
struct RecipeDetailView: View {
    @ObservedObject private var store = DataStore.shared
    let recipe: Recipe

    private var isFavorite: Bool { store.isFavorite(recipe.id) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                Image(systemName: recipe.symbolName)
                    .font(.system(size: 72))
                    .foregroundStyle(.orange)
                    .frame(maxWidth: .infinity, minHeight: 160)
                    .background(Color(.secondarySystemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 12))

                Text(recipe.name)
                    .font(.title)
                Text("\(recipe.cuisine) · \(recipe.prepMinutes) min · serves \(recipe.servings)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                Text("Ingredients")
                    .font(.headline)
                Text(recipe.ingredients.map { "• \($0.displayText)" }.joined(separator: "\n"))

                Text("Instructions")
                    .font(.headline)
                Text(recipe.instructions.enumerated()
                    .map { "\($0.offset + 1). \($0.element)" }
                    .joined(separator: "\n\n"))

                VStack(spacing: 10) {
                    NavigationLink {
                        AddMealView(recipe: recipe)
                    } label: {
                        Label("Add to Meal Plan", systemImage: "calendar.badge.plus")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.orange)

                    Button {
                        store.toggleFavorite(recipe.id)
                    } label: {
                        Label(isFavorite ? "Remove from Favorites" : "Add to Favorites",
                              systemImage: isFavorite ? "heart.fill" : "heart")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                    .tint(.red)
                }
                .padding(.top, 4)
            }
            .padding(16)
        }
        .navigationTitle(recipe.name)
        .navigationBarTitleDisplayMode(.inline)
    }
}
