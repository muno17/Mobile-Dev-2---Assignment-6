import Foundation

enum RecipeCategory: String, CaseIterable, Codable, Identifiable {
    case breakfast = "Breakfast"
    case dinner = "Dinner"
    case dessert = "Dessert"
    case snack = "Snack"
    case other = "Other"
    
    var id: String { rawValue }
    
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
