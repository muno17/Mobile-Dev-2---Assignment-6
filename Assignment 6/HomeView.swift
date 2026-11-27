//
//  HomeView.swift
//  Assignment 6
//
//  Created by Danny Muñoz on 11/27/26.
//

import SwiftUI

struct HomeView: View {
    @StateObject private var viewModel = RecipeViewModel()
    @State private var showingAddSheet = false
    
    private let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]
    
    var body: some View {
        NavigationStack {
            Group {
                if viewModel.isLoading {
                    ProgressView()
                } else if viewModel.recipes.isEmpty {
                    emptyState
                } else {
                    cookbook
                }
            }
            .navigationTitle("My Cookbook")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        showingAddSheet = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                    }
                }
            }
            .task {
                viewModel.loadRecipes()
            }
            .sheet(isPresented: $showingAddSheet) {
                AddRecipeView(viewModel: viewModel)
            }
        }
    }
    
    // MARK: - Empty state
    
    private var emptyState: some View {
        VStack(spacing: 14) {
            Image(systemName: "book.closed")
                .font(.system(size: 64))
                .foregroundStyle(.secondary)
            
            Text("Your cookbook is empty")
                .font(.title2)
                .fontWeight(.semibold)
            
            Text("Snap a photo or screenshot of a recipe and we'll read it for you.")
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
            
            Button {
                showingAddSheet = true
            } label: {
                Label("Add a Recipe", systemImage: "plus")
            }
            .buttonStyle(.borderedProminent)
            .padding(.top, 6)
        }
        .padding(32)
    }
    
    // MARK: - Cookbook
    
    private var cookbook: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                statsRow
                filterBar
                
                if viewModel.filteredRecipes.isEmpty {
                    Text("No recipes match this filter.")
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity)
                        .padding(.top, 40)
                } else {
                    LazyVGrid(columns: columns, spacing: 12) {
                        ForEach(viewModel.filteredRecipes) { recipe in
                            NavigationLink {
                                RecipeDetailView(viewModel: viewModel, recipeID: recipe.id)
                            } label: {
                                RecipeCardView(recipe: recipe) {
                                    viewModel.toggleFavorite(recipe)
                                }
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
            .padding(16)
        }
    }
    
    private var statsRow: some View {
        HStack(spacing: 12) {
            statTile(value: viewModel.recipes.count, label: "Recipes", systemImage: "book")
            statTile(value: viewModel.favoriteCount, label: "Favorites", systemImage: "heart.fill")
        }
    }
    
    private func statTile(value: Int, label: String, systemImage: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: systemImage)
                .font(.title3)
                .foregroundStyle(Color.accentColor)
            
            VStack(alignment: .leading, spacing: 0) {
                Text("\(value)")
                    .font(.title3)
                    .fontWeight(.bold)
                Text(label)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            
            Spacer()
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.secondarySystemBackground))
        )
    }
    
    private var filterBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(RecipeFilter.allOptions) { filter in
                    let isSelected = viewModel.selectedFilter == filter
                    
                    Button {
                        viewModel.selectedFilter = filter
                    } label: {
                        Text(filter.title)
                            .font(.subheadline)
                            .fontWeight(isSelected ? .semibold : .regular)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 7)
                            .background(
                                Capsule().fill(isSelected ? Color.accentColor : Color(.secondarySystemBackground))
                            )
                            .foregroundStyle(isSelected ? Color.white : Color.primary)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
}

#Preview {
    HomeView()
}
