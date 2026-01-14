//
//  ImageService.swift
//  baldapp
//
//  Created by Théophile toulemonde on 27/12/2025.
//

import SwiftUI
import PhotosUI

class ImageService: ObservableObject {
    @Published var selectedImages: [UIImage] = []
    @Published var imageSelections: [PhotosPickerItem] = []
    
    // Support rétrocompatibilité pour une seule image
    var selectedImage: UIImage? {
        get { selectedImages.first }
        set { 
            if let image = newValue {
                selectedImages = [image]
            } else {
                selectedImages = []
            }
        }
    }
    
    var imageSelection: PhotosPickerItem? {
        get { imageSelections.first }
        set {
            if let item = newValue {
                imageSelections = [item]
                Task {
                    await loadImageAndAdd(from: item)
                }
            } else {
                imageSelections = []
            }
        }
    }
    
    @MainActor
    func loadImage(from item: PhotosPickerItem?) async {
        guard let item = item else { return }
        
        if let data = try? await item.loadTransferable(type: Data.self) {
            if let uiImage = UIImage(data: data) {
                selectedImage = uiImage
            }
        }
    }
    
    @MainActor
    func loadImageAndAdd(from item: PhotosPickerItem?) async {
        guard let item = item, selectedImages.count < 2 else { return }
        
        if let data = try? await item.loadTransferable(type: Data.self) {
            if let uiImage = UIImage(data: data) {
                selectedImages.append(uiImage)
            }
        }
    }
    
    func removeImage(at index: Int) {
        guard index < selectedImages.count else { return }
        selectedImages.remove(at: index)
        if index < imageSelections.count {
            imageSelections.remove(at: index)
        }
    }
    
    func addImage(_ image: UIImage) {
        guard selectedImages.count < 2 else { return }
        selectedImages.append(image)
    }
}



