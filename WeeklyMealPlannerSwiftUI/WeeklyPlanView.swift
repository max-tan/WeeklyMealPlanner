import SwiftUI

/// Home screen: the week at a glance (7 days x breakfast/lunch/dinner).
struct WeeklyPlanView: View {
    @ObservedObject private var store = DataStore.shared

    var body: some View {
        VStack(spacing: 0) {
            List {
                ForEach(Weekday.allCases, id: \.rawValue) { day in
                    Section(day.title) {
                        ForEach(MealType.allCases, id: \.rawValue) { mealType in
                            NavigationLink {
                                destination(day: day, mealType: mealType)
                            } label: {
                                MealRow(day: day, mealType: mealType)
                            }
                        }
                    }
                }
            }
            .listStyle(.insetGrouped)

            HStack(spacing: 12) {
                NavigationLink {
                    AddMealView()
                } label: {
                    Label("Add Meal", systemImage: "plus.circle.fill")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .tint(.orange)

                NavigationLink {
                    ShoppingListView()
                } label: {
                    Label("Shopping List", systemImage: "cart.fill")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
                .tint(.orange)
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 12)
        }
        .navigationTitle("This Week")
    }

    @ViewBuilder
    private func destination(day: Weekday, mealType: MealType) -> some View {
        if let planned = store.plannedMeal(day: day, mealType: mealType),
           let recipe = store.recipe(withID: planned.recipeID) {
            RecipeDetailView(recipe: recipe)
        } else {
            AddMealView(day: day, mealType: mealType)
        }
    }
}

private struct MealRow: View {
    @ObservedObject var store = DataStore.shared
    let day: Weekday
    let mealType: MealType

    var body: some View {
        HStack {
            Image(systemName: mealType.symbolName)
                .foregroundStyle(.orange)
            if let planned = store.plannedMeal(day: day, mealType: mealType),
               let recipe = store.recipe(withID: planned.recipeID) {
                VStack(alignment: .leading) {
                    Text(recipe.name)
                    Text("\(mealType.title) · \(recipe.prepMinutes) min")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            } else {
                VStack(alignment: .leading) {
                    Text("Not planned")
                        .foregroundStyle(.secondary)
                    Text(mealType.title)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }
        }
    }
}
