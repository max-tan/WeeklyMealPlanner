import SwiftUI

/// List screen: browse and search recipes, filter by cuisine.
struct RecipeListView: View {
    @ObservedObject private var store = DataStore.shared
    @State private var searchText = ""
    @State private var selectedCuisine = "All"

    private var cuisineOptions: [String] { ["All"] + store.cuisines }

    private var filteredRecipes: [Recipe] {
        let query = searchText.trimmingCharacters(in: .whitespaces)
        return store.recipes.filter { recipe in
            let matchesCuisine = selectedCuisine == "All" || recipe.cuisine == selectedCuisine
            let matchesSearch = query.isEmpty
                || recipe.name.localizedCaseInsensitiveContains(query)
                || recipe.cuisine.localizedCaseInsensitiveContains(query)
            return matchesCuisine && matchesSearch
        }
    }

    var body: some View {
        VStack(spacing: 8) {
            Picker("Cuisine", selection: $selectedCuisine) {
                ForEach(cuisineOptions, id: \.self) { option in
                    Text(option).tag(option)
                }
            }
            .pickerStyle(.segmented)
            .padding(.horizontal, 16)
            .padding(.top, 8)

            List(filteredRecipes, id: \.id) { recipe in
                NavigationLink {
                    RecipeDetailView(recipe: recipe)
                } label: {
                    RecipeRow(recipe: recipe)
                }
            }
            .listStyle(.plain)
        }
        .searchable(text: $searchText, prompt: "Search recipes")
        .navigationTitle("Recipes")
    }
}

private struct RecipeRow: View {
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
