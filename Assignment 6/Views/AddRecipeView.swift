//
//  AddRecipeView.swift
//  Assignment 6
//
//  Created by Danny Muñoz on 11/27/26.
//

import SwiftUI
import PhotosUI

struct AddRecipeView: View {
    @ObservedObject var viewModel: RecipeViewModel
    
    @Environment(\.dismiss) private var dismiss
    @State private var selectedPhotoItem: PhotosPickerItem?
    
    var body: some View {
        NavigationStack {
            Form {
                Section {
                    PhotosPicker(
                        selection: $selectedPhotoItem,
                        matching: .images,
                        photoLibrary: .shared()
                    ) {
                        Label("Choose a Recipe Photo", systemImage: "photo.on.rectangle")
                    }
                    .disabled(viewModel.isScanning)
                    
                    if viewModel.isScanning {
                        HStack(spacing: 10) {
                            ProgressView()
                            Text("Reading recipe...")
                                .foregroundStyle(.secondary)
                        }
                    }
                } header: {
                    Text("Scan")
                } footer: {
                    Text("Pick a photo or screenshot and the text will be filled in below.")
                }
                
                Section("Details") {
                    TextField("Recipe title", text: $viewModel.draftTitle)
                    
                    Picker("Category", selection: $viewModel.draftCategory) {
                        ForEach(RecipeCategory.allCases) { category in
                            Label(category.rawValue, systemImage: category.systemImage)
                                .tag(category)
                        }
                    }
                }
                
                Section {
                    TextEditor(text: $viewModel.draftText)
                        .frame(minHeight: 220)
                } header: {
                    Text("Recipe Text")
                } footer: {
                    Text("You can fix any scanning mistakes here before saving.")
                }
            }
            .navigationTitle("New Recipe")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        viewModel.clearDraft()
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        if viewModel.addRecipe() {
                            dismiss()
                        }
                    }
                    .disabled(viewModel.isScanning)
                }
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
        .interactiveDismissDisabled(viewModel.isScanning)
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
