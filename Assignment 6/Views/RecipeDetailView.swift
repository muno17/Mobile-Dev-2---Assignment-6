//
//  RecipeDetailView.swift
//  Assignment 6
//
//  Created by Danny Muñoz on 11/27/26.
//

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
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 12) {
                Image(systemName: recipe.category.systemImage)
                    .font(.title)
                    .padding(12)
                    .background(Circle().fill(.white.opacity(0.25)))
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(recipe.category.rawValue)
                        .font(.subheadline)
                        .opacity(0.9)
                    Text(recipe.title)
                        .font(.title2)
                        .fontWeight(.bold)
                        .multilineTextAlignment(.leading)
                }
                
                Spacer()
                
                Button {
                    viewModel.toggleFavorite(recipe)
                } label: {
                    Image(systemName: recipe.isFavorite ? "heart.fill" : "heart")
                        .font(.title2)
                }
                .buttonStyle(.plain)
            }
            .foregroundStyle(.white)
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(
                        LinearGradient(
                            colors: [recipe.category.color, recipe.category.color.opacity(0.6)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            )
            
            Text("Saved \(recipe.createdAt.formatted(date: .abbreviated, time: .shortened))")
                .font(.caption)
                .foregroundStyle(.secondary)
            
            Text(recipe.text)
                .font(.body)
                .lineSpacing(4)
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
