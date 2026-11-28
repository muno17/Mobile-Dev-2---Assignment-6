//
//  RecipeCategory.swift
//  Assignment 6
//
//  Created by Danny Muñoz on 11/27/26.
//

import SwiftUI

enum RecipeCategory: String, CaseIterable, Codable, Identifiable {
    case breakfast = "Breakfast"
    case dinner = "Dinner"
    case dessert = "Dessert"
    case snack = "Snack"
    case other = "Other"
    
    var id: String { rawValue }
    
    var color: Color {
        switch self {
        case .breakfast: return .orange
        case .dinner: return .indigo
        case .dessert: return .pink
        case .snack: return .green
        case .other: return .gray
        }
    }
    
    var systemImage: String {
        switch self {
        case .breakfast: return "sun.max"
        case .dinner: return "fork.knife"
        case .dessert: return "birthday.cake"
        case .snack: return "carrot"
        case .other: return "book"
        }
    }
}
