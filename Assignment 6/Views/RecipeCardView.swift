import SwiftUI

struct RecipeCardView: View {
    let recipe: Recipe
    let onToggleFavorite: () -> Void
    
    private var formattedDate: String {
        recipe.createdAt.formatted(date: .abbreviated, time: .omitted)
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .top) {
                Text(recipe.title)
                    .font(.headline)
                    .multilineTextAlignment(.leading)
                
                Spacer()
                
                Button(action: onToggleFavorite) {
                    Image(systemName: recipe.isFavorite ? "star.fill" : "star")
                        .foregroundStyle(recipe.isFavorite ? Color.yellow : Color.secondary)
                }
                .buttonStyle(.plain)
            }
            
            HStack(spacing: 6) {
                Label(recipe.category.rawValue, systemImage: recipe.category.systemImage)
                Text("·")
                Text(formattedDate)
            }
            .font(.caption)
            .foregroundStyle(.secondary)
            
            Text(recipe.text)
                .font(.body)
                .foregroundStyle(.primary)
                .lineLimit(3)
                .multilineTextAlignment(.leading)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color(.secondarySystemBackground))
        )
    }
}
