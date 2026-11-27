//
//  RecipeViewModel.swift
//  Assignment 6
//
//  Created by Danny Muñoz on 11/27/26.
//

import Foundation
import SwiftUI
import UIKit
import Combine

@MainActor
final class RecipeViewModel: ObservableObject {
    @Published var recipes: [Recipe] = []
    @Published var draftTitle: String = ""
    @Published var draftText: String = ""
    @Published var draftCategory: RecipeCategory = .dinner
    @Published var selectedFilter: RecipeFilter = .all
    @Published var isLoading: Bool = false
    @Published var isScanning: Bool = false
    @Published var errorMessage: String?
    
    private let storage = RecipeStorage()
    private let textRecognitionService = TextRecognitionService()
    private var hasLoaded = false

    
    var filteredRecipes: [Recipe] {
        recipes.filter { selectedFilter.matches($0) }
    }
    
    var favoriteCount: Int {
        recipes.filter { $0.isFavorite }.count
    }
    
    var summaryText: String {
        let recipeWord = recipes.count == 1 ? "recipe" : "recipes"
        let favoriteWord = favoriteCount == 1 ? "favorite" : "favorites"
        return "\(recipes.count) \(recipeWord) · \(favoriteCount) \(favoriteWord)"
    }

    
    // returns an error message if the input is invalid, or nil if it is fine
    func validate(title: String, text: String) -> String? {
        if title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return "Give your recipe a title before saving!"
        }
        if text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return "Write or scan the recipe text before saving!"
        }
        return nil
    }
    
    
    func loadRecipes() {
        guard !hasLoaded else { return }
        isLoading = true
        recipes = storage.loadRecipes()
        hasLoaded = true
        isLoading = false
    }
    
    // returns true if the recipe was saved
    @discardableResult
    func addRecipe() -> Bool {
        if let problem = validate(title: draftTitle, text: draftText) {
            errorMessage = problem
            return false
        }
        
        let recipe = Recipe(
            title: draftTitle.trimmingCharacters(in: .whitespacesAndNewlines),
            text: draftText.trimmingCharacters(in: .whitespacesAndNewlines),
            category: draftCategory
        )
        
        recipes.insert(recipe, at: 0)
        clearDraft()
        storage.saveRecipes(recipes)
        return true
    }
    
    func clearDraft() {
        draftTitle = ""
        draftText = ""
        draftCategory = .dinner
        errorMessage = nil
    }
    
    // returns true if the update succeeded
    @discardableResult
    func updateRecipe(id: UUID, title: String, text: String, category: RecipeCategory) -> Bool {
        guard validate(title: title, text: text) == nil,
              let index = recipes.firstIndex(where: { $0.id == id }) else {
            return false
        }
        
        recipes[index].title = title.trimmingCharacters(in: .whitespacesAndNewlines)
        recipes[index].text = text.trimmingCharacters(in: .whitespacesAndNewlines)
        recipes[index].category = category
        storage.saveRecipes(recipes)
        return true
    }
    
    func toggleFavorite(_ recipe: Recipe) {
        guard let index = recipes.firstIndex(where: { $0.id == recipe.id }) else { return }
        recipes[index].isFavorite.toggle()
        storage.saveRecipes(recipes)
    }
    
    func deleteRecipe(id: UUID) {
        recipes.removeAll { $0.id == id }
        storage.saveRecipes(recipes)
    }
    
    
    func recognizeText(from image: UIImage) async {
        isScanning = true
        errorMessage = nil
        
        do {
            let text = try await textRecognitionService.recognizeText(from: image)
            let cleanedText = text.trimmingCharacters(in: .whitespacesAndNewlines)
            
            if cleanedText.isEmpty {
                errorMessage = "No text was found in this image!"
            } else {
                draftText = cleanedText
                
                // Suggest the first line as the title if the user hasn't typed one.
                if draftTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
                   let firstLine = cleanedText.components(separatedBy: .newlines).first {
                    draftTitle = String(firstLine.prefix(60))
                }
            }
        } catch {
            errorMessage = "Text scan failed: \(error.localizedDescription)"
        }
        
        isScanning = false
    }
}
