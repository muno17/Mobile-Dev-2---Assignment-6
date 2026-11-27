//
//  RecipeStorage.swift
//  Assignment 6
//
//  Created by Danny Muñoz on 11/27/26.
//

import Foundation

final class RecipeStorage {
    private let recipesKey = "saved_recipes"
    
    func saveRecipes(_ recipes: [Recipe]) {
        do {
            let data = try JSONEncoder().encode(recipes)
            UserDefaults.standard.set(data, forKey: recipesKey)
        } catch {
            print("Failed to save recipes: \(error)")
        }
    }
    
    func loadRecipes() -> [Recipe] {
        guard let data = UserDefaults.standard.data(forKey: recipesKey) else {
            return []
        }
        
        do {
            let recipes = try JSONDecoder().decode([Recipe].self, from: data)
            return recipes.sorted { $0.createdAt > $1.createdAt }
        } catch {
            print("Failed to load recipes: \(error)")
            return []
        }
    }
}
