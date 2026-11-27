import SwiftUI

struct RecipeDetailView: View {
    @ObservedObject var viewModel: RecipeViewModel
    let recipeID: UUID
    
    @Environment(\.dismiss) private var dismiss
    
    @State private var isEditing = false
    @State private var editTitle = ""
    @State private var editText = ""
    @State private var editCategory: RecipeCategory = .other
    @State private var showDeleteConfirmation = false
    @State private var editError: String?
    
    private var recipe: Recipe? {
        viewModel.recipes.first { $0.id == recipeID }
    }
    
    var body: some View {
        Group {
            if let recipe {
                content(for: recipe)
            } else {
                Text("This recipe no longer exists.")
                    .foregroundStyle(.secondary)
            }
        }
        .navigationTitle(isEditing ? "Edit Recipe" : "Recipe")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(isEditing)
        .toolbar {
            if recipe != nil {
                if isEditing {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cancel") {
                            isEditing = false
                        }
                    }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Save") {
                            saveEdits()
                        }
                    }
                } else {
                    ToolbarItem(placement: .primaryAction) {
                        Button("Edit") {
                            startEditing()
                        }
                    }
                }
            }
        }
        .alert(
            "Recipe",
            isPresented: Binding(
                get: { editError != nil },
                set: { if !$0 { editError = nil } }
            )
        ) {
            Button("OK", role: .cancel) {
                editError = nil
            }
        } message: {
            Text(editError ?? "")
        }
        .confirmationDialog(
            "Delete this recipe?",
            isPresented: $showDeleteConfirmation,
            titleVisibility: .visible
        ) {
            Button("Delete", role: .destructive) {
                viewModel.deleteRecipe(id: recipeID)
                dismiss()
            }
            Button("Cancel", role: .cancel) { }
        }
    }
    
    @ViewBuilder
    private func content(for recipe: Recipe) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                if isEditing {
                    editingFields
                } else {
                    displayFields(for: recipe)
                }
                
                if !isEditing {
                    Button(role: .destructive) {
                        showDeleteConfirmation = true
                    } label: {
                        Label("Delete Recipe", systemImage: "trash")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                    .padding(.top, 8)
                }
            }
            .padding(16)
        }
    }
    
    private func displayFields(for recipe: Recipe) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top) {
                Text(recipe.title)
                    .font(.title)
                    .fontWeight(.bold)
                
                Spacer()
                
                Button {
                    viewModel.toggleFavorite(recipe)
                } label: {
                    Image(systemName: recipe.isFavorite ? "star.fill" : "star")
                        .font(.title2)
                        .foregroundStyle(recipe.isFavorite ? Color.yellow : Color.secondary)
                }
                .buttonStyle(.plain)
            }
            
            HStack(spacing: 6) {
                Label(recipe.category.rawValue, systemImage: recipe.category.systemImage)
                Text("·")
                Text(recipe.createdAt.formatted(date: .abbreviated, time: .shortened))
            }
            .font(.subheadline)
            .foregroundStyle(.secondary)
            
            Divider()
            
            Text(recipe.text)
                .font(.body)
                .textSelection(.enabled)
        }
    }
    
    private var editingFields: some View {
        VStack(alignment: .leading, spacing: 12) {
            TextField("Title", text: $editTitle)
                .textFieldStyle(.roundedBorder)
            
            Picker("Category", selection: $editCategory) {
                ForEach(RecipeCategory.allCases) { category in
                    Text(category.rawValue).tag(category)
                }
            }
            .pickerStyle(.menu)
            
            TextEditor(text: $editText)
                .frame(minHeight: 300)
                .padding(8)
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(Color(.separator), lineWidth: 1)
                )
        }
    }
    
    private func startEditing() {
        guard let recipe else { return }
        editTitle = recipe.title
        editText = recipe.text
        editCategory = recipe.category
        isEditing = true
    }
    
    private func saveEdits() {
        if let problem = viewModel.validate(title: editTitle, text: editText) {
            editError = problem
            return
        }
        
        viewModel.updateRecipe(
            id: recipeID,
            title: editTitle,
            text: editText,
            category: editCategory
        )
        isEditing = false
    }
}
