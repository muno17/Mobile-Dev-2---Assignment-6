import SwiftUI
import PhotosUI

struct HomeView: View {
    @StateObject private var viewModel = RecipeViewModel()
    @State private var selectedPhotoItem: PhotosPickerItem?
    
    var body: some View {
        NavigationStack {
            Group {
                if viewModel.isLoading {
                    ProgressView()
                } else {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 16) {
                            headerSection
                            editorSection
                            actionSection
                            recipesSection
                        }
                        .padding(16)
                    }
                }
            }
            .navigationTitle("Recipe Saver")
            .task {
                viewModel.loadRecipes()
            }
            .alert(
                "Recipe Saver",
                isPresented: Binding(
                    get: { viewModel.errorMessage != nil },
                    set: { if !$0 { viewModel.errorMessage = nil } }
                )
            ) {
                Button("OK", role: .cancel) {
                    viewModel.errorMessage = nil
                }
            } message: {
                Text(viewModel.errorMessage ?? "")
            }
            .onChange(of: selectedPhotoItem) { _, newItem in
                guard let newItem else { return }
                
                Task {
                    await loadImageFromPhotoItem(newItem)
                    selectedPhotoItem = nil
                }
            }
        }
    }
    
    
    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Save your favorite recipes.")
                .font(.title)
                .fontWeight(.bold)
            
            Text("Pick a photo or screenshot of a recipe, edit the text, and save it to your collection!")
                .font(.body)
                .foregroundStyle(.secondary)
        }
    }
    
    private var editorSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            TextField("Recipe title", text: $viewModel.draftTitle)
                .textFieldStyle(.roundedBorder)
            
            HStack {
                Text("Category")
                    .foregroundStyle(.secondary)
                
                Spacer()
                
                Picker("Category", selection: $viewModel.draftCategory) {
                    ForEach(RecipeCategory.allCases) { category in
                        Text(category.rawValue).tag(category)
                    }
                }
                .pickerStyle(.menu)
            }
            
            TextEditor(text: $viewModel.draftText)
                .frame(minHeight: 170)
                .padding(8)
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(Color(.separator), lineWidth: 1)
                )
                .overlay(alignment: .topLeading) {
                    if viewModel.draftText.isEmpty {
                        Text("Type a recipe here, or select a recipe image...")
                            .foregroundStyle(.secondary)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 16)
                            .allowsHitTesting(false)
                    }
                }
        }
    }
    
    private var actionSection: some View {
        VStack(spacing: 12) {
            if viewModel.isScanning {
                ProgressView("Reading recipe...")
                    .frame(maxWidth: .infinity)
            }
            
            PhotosPicker(
                selection: $selectedPhotoItem,
                matching: .images,
                photoLibrary: .shared()
            ) {
                Label("Gallery", systemImage: "photo.on.rectangle")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)
            .disabled(viewModel.isScanning)
            
            Button {
                viewModel.addRecipe()
            } label: {
                Label("Save Recipe", systemImage: "square.and.arrow.down")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .disabled(viewModel.isScanning)
        }
    }
    
    private var recipesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("My Recipes")
                .font(.headline)
            
            if !viewModel.recipes.isEmpty {
                Text(viewModel.summaryText)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                
                filterBar
            }
            
            if viewModel.recipes.isEmpty {
                emptyMessage("No recipes yet! Scan or type one above.")
            } else if viewModel.filteredRecipes.isEmpty {
                emptyMessage("No recipes match this filter.")
            } else {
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
    
    private var filterBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(RecipeFilter.allOptions) { filter in
                    Button {
                        viewModel.selectedFilter = filter
                    } label: {
                        Text(filter.title)
                            .font(.subheadline)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(
                                Capsule()
                                    .fill(viewModel.selectedFilter == filter
                                          ? Color.accentColor
                                          : Color(.secondarySystemBackground))
                            )
                            .foregroundStyle(viewModel.selectedFilter == filter
                                             ? Color.white
                                             : Color.primary)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
    
    private func emptyMessage(_ message: String) -> some View {
        Text(message)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(18)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(Color(.secondarySystemBackground))
            )
    }
    
    
    private func loadImageFromPhotoItem(_ item: PhotosPickerItem) async {
        do {
            guard let data = try await item.loadTransferable(type: Data.self),
                  let image = UIImage(data: data) else {
                viewModel.errorMessage = "Could not load the selected image!"
                return
            }
            
            await viewModel.recognizeText(from: image)
        } catch {
            viewModel.errorMessage = "Could not read the selected image!"
        }
    }
}

#Preview {
    HomeView()
}
