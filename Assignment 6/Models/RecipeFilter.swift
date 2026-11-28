//
//  RecipeFilter.swift
//  Assignment 6
//
//  Created by Danny Muñoz on 11/27/26.
//

import Foundation

enum RecipeFilter: Hashable, Identifiable {
    case all
    case favorites
    case category(RecipeCategory)
    
    var id: Self { self }
    
    static let allOptions: [RecipeFilter] =
        [.all, .favorites] + RecipeCategory.allCases.map { RecipeFilter.category($0) }
    
    var title: String {
        switch self {
        case .all: return "All"
        case .favorites: return "Favorites"
        case .category(let category): return category.rawValue
        }
    }
    
    func matches(_ recipe: Recipe) -> Bool {
        switch self {
        case .all: return true
        case .favorites: return recipe.isFavorite
        case .category(let category): return recipe.category == category
        }
    }
}
