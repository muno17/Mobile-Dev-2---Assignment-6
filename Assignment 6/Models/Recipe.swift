//
//  Recipe.swift
//  Assignment 6
//
//  Created by Danny Muñoz on 11/27/26.
//

import Foundation

struct Recipe: Identifiable, Codable {
    let id: UUID
    var title: String
    var text: String
    var category: RecipeCategory
    var isFavorite: Bool
    let createdAt: Date
    
    init(
        id: UUID = UUID(),
        title: String,
        text: String,
        category: RecipeCategory,
        isFavorite: Bool = false,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.title = title
        self.text = text
        self.category = category
        self.isFavorite = isFavorite
        self.createdAt = createdAt
    }
}
