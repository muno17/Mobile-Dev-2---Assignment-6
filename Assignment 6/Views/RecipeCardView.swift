//
//  RecipeCardView.swift
//  Assignment 6
//
//  Created by Danny Muñoz on 11/27/26.
//

import SwiftUI

struct RecipeCardView: View {
    let recipe: Recipe
    let onToggleFavorite: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .top) {
                Image(systemName: recipe.category.systemImage)
                    .font(.title3)
                    .padding(10)
                    .background(Circle().fill(.white.opacity(0.25)))
                
                Spacer()
                
                Button(action: onToggleFavorite) {
                    Image(systemName: recipe.isFavorite ? "heart.fill" : "heart")
                        .font(.title3)
                        .padding(6)
                }
                .buttonStyle(.plain)
            }
            
            Spacer(minLength: 8)
            
            Text(recipe.title)
                .font(.headline)
                .multilineTextAlignment(.leading)
                .lineLimit(2)
            
            Text(recipe.category.rawValue)
                .font(.caption)
                .opacity(0.85)
                .padding(.top, 2)
        }
        .foregroundStyle(.white)
        .padding(12)
        .frame(maxWidth: .infinity, minHeight: 150, alignment: .leading)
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
    }
}
