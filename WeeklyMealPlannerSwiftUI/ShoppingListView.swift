import SwiftUI

/// Shopping list grouped by category, with check-off, custom items and Clear Completed.
struct ShoppingListView: View {
    @ObservedObject private var store = DataStore.shared
    @State private var showingAddItem = false
    @State private var newItemName = ""

    // Grouped into a dedicated Identifiable struct rather than a [(category:, indices:)]
    // tuple array: ForEach(id:) over a labeled-tuple keypath isn't reliably supported by Swift.
    private var sections: [CategorySection] {
        let items = store.shoppingItems
        return IngredientCategory.allCases.compactMap { category in
            let indices = items.indices.filter { items[$0].category == category }
            return indices.isEmpty ? nil : CategorySection(category: category, indices: indices)
        }
    }

    private var checkedCount: Int { store.shoppingItems.filter { $0.isChecked }.count }

    var body: some View {
        VStack(spacing: 0) {
            if store.shoppingItems.isEmpty {
                Spacer()
                Text("Your shopping list is empty.\nPlan some meals or add a custom item.")
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 32)
                Spacer()
            } else {
                List {
                    ForEach(sections) { section in
                        Section(section.category.rawValue) {
                            ForEach(section.indices, id: \.self) { index in
                                let item = store.shoppingItems[index]
                                ShoppingRow(item: item)
                                    .contentShape(Rectangle())
                                    .onTapGesture { store.toggleChecked(at: index) }
                            }
                            // Deleted highest index first: removing a lower index would shift
                            // the store's array and invalidate the remaining indices to delete.
                            .onDelete { offsets in
                                let indicesToDelete = offsets.map { section.indices[$0] }
                                for index in indicesToDelete.sorted(by: >) {
                                    store.deleteShoppingItem(at: index)
                                }
                            }
                        }
                    }
                }
                .listStyle(.insetGrouped)
            }

            HStack {
                Text("\(checkedCount) of \(store.shoppingItems.count) checked")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Spacer()
                Button {
                    store.clearCompleted()
                } label: {
                    Label("Clear Completed", systemImage: "trash")
                }
                .buttonStyle(.borderedProminent)
                .tint(.orange)
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 12)
        }
        .navigationTitle("Shopping List")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    showingAddItem = true
                } label: {
                    Image(systemName: "plus")
                }
            }
        }
        .alert("Add Item", isPresented: $showingAddItem) {
            TextField("Item name", text: $newItemName)
            Button("Cancel", role: .cancel) { newItemName = "" }
            Button("Add") {
                let name = newItemName.trimmingCharacters(in: .whitespaces)
                if !name.isEmpty { store.addCustomItem(name: name) }
                newItemName = ""
            }
        } message: {
            Text("Add something that isn't in a recipe.")
        }
    }
}

private struct CategorySection: Identifiable {
    let category: IngredientCategory
    let indices: [Int]
    var id: String { category.rawValue }
}

private struct ShoppingRow: View {
    let item: ShoppingItem

    var body: some View {
        HStack {
            Image(systemName: item.isChecked ? "checkmark.circle.fill" : "circle")
                .foregroundStyle(item.isChecked ? .green : .gray)
            VStack(alignment: .leading) {
                if item.isChecked {
                    Text(item.name)
                        .strikethrough()
                        .foregroundStyle(.secondary)
                } else {
                    Text(item.name)
                }
                if !item.detail.isEmpty {
                    Text(item.detail)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }
        }
    }
}
