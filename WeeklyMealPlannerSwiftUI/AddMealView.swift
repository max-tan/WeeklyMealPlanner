import SwiftUI

/// Add/Edit screen: choose a day, meal, and recipe to put in the weekly plan.
struct AddMealView: View {
    @ObservedObject private var store = DataStore.shared
    @Environment(\.dismiss) private var dismiss

    @State private var day: Weekday
    @State private var mealType: MealType
    @State private var selectedRecipeID: Int
    @State private var wantsReminder = false
    @State private var notes = ""
    @State private var showingConfirmation = false
    @FocusState private var notesFocused: Bool

    init(day: Weekday? = nil, mealType: MealType? = nil, recipe: Recipe? = nil) {
        _day = State(initialValue: day ?? Weekday.today)
        _mealType = State(initialValue: mealType ?? .dinner)
        _selectedRecipeID = State(initialValue: recipe?.id ?? DataStore.shared.recipes.first?.id ?? 0)
    }

    private var selectedRecipe: Recipe {
        store.recipe(withID: selectedRecipeID) ?? store.recipes[0]
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 8) {
                Text("Day").font(.headline)
                Picker("Day", selection: $day) {
                    ForEach(Weekday.allCases, id: \.rawValue) { weekday in
                        Text(weekday.shortTitle).tag(weekday)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.bottom, 20)

                Text("Meal").font(.headline)
                Picker("Meal", selection: $mealType) {
                    ForEach(MealType.allCases, id: \.rawValue) { type in
                        Text(type.title).tag(type)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.bottom, 20)

                Text("Recipe").font(.headline)
                Picker("Recipe", selection: $selectedRecipeID) {
                    ForEach(store.recipes, id: \.id) { recipe in
                        Text(recipe.name).tag(recipe.id)
                    }
                }
                .pickerStyle(.wheel)
                .frame(height: 130)
                .padding(.bottom, 16)

                HStack {
                    Text("Remind me to prepare this meal")
                    Spacer()
                    Toggle("", isOn: $wantsReminder)
                        .labelsHidden()
                        .tint(.orange)
                }
                .padding(.bottom, 16)

                TextField("Notes (optional)", text: $notes)
                    .textFieldStyle(.roundedBorder)
                    .focused($notesFocused)
                    .submitLabel(.done)
                    .onSubmit { notesFocused = false }
                    .padding(.bottom, 24)

                Button {
                    saveTapped()
                } label: {
                    Text("Save Meal")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .tint(.orange)
            }
            .padding(16)
        }
        .navigationTitle("Add Meal")
        .navigationBarTitleDisplayMode(.inline)
        .alert("Meal Added", isPresented: $showingConfirmation) {
            Button("OK") { dismiss() }
        } message: {
            Text("\(selectedRecipe.name) was added to \(day.title) \(mealType.title.lowercased()).")
        }
    }

    private func saveTapped() {
        notesFocused = false
        store.setMeal(PlannedMeal(day: day,
                                   mealType: mealType,
                                   recipeID: selectedRecipeID,
                                   wantsReminder: wantsReminder,
                                   notes: notes))
        showingConfirmation = true
    }
}
