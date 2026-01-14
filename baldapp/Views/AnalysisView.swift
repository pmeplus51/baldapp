//
//  AnalysisView.swift
//  baldapp
//
//  Created by Théophile toulemonde on 27/12/2025.
//

import SwiftUI
import PhotosUI

struct AnalysisView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var imageService = ImageService()
    @StateObject private var networkService = NetworkService.shared
    @State private var isAnalyzing = false
    @State private var analysisResult: AnalysisResult?
    @State private var errorMessage: String?
    @State private var showCameraPicker = false
    @State private var showPhotoPicker = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Titre - style viral
                    VStack(spacing: 8) {
                        Text("analysis.title".localized)
                            .font(.system(size: 32, weight: .bold))
                            .foregroundStyle(
                                LinearGradient(
                                    gradient: Gradient(colors: [
                                        Color.blue,
                                        Color(red: 0.6, green: 0.3, blue: 0.9)
                                    ]),
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                        
                        Text("analysis.subtitle".localized)
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(.primary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                    }
                    .padding(.top)
                    
                    // Zone d'upload d'images (jusqu'à 2)
                    if !imageService.selectedImages.isEmpty {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 12) {
                                ForEach(Array(imageService.selectedImages.enumerated()), id: \.offset) { index, image in
                                    ZStack(alignment: .topTrailing) {
                                        Image(uiImage: image)
                                            .resizable()
                                            .aspectRatio(contentMode: .fill)
                                            .frame(width: 280, height: 280)
                                            .cornerRadius(16)
                                            .clipped()
                                        
                                        Button(action: {
                                            imageService.removeImage(at: index)
                                        }) {
                                            Image(systemName: "xmark.circle.fill")
                                                .font(.system(size: 30))
                                                .foregroundColor(.white)
                                                .background(Circle().fill(Color.black.opacity(0.5)))
                                        }
                                        .padding(8)
                                    }
                                }
                                
                                // Bouton pour ajouter une image si moins de 2
                                if imageService.selectedImages.count < 2 {
                                    Button(action: {
                                        showPhotoPicker = true
                                    }) {
                                        RoundedRectangle(cornerRadius: 16)
                                            .fill(Color(.systemGray6))
                                            .frame(width: 280, height: 280)
                                            .overlay(
                                                VStack(spacing: 12) {
                                                    Image(systemName: "plus.circle.fill")
                                                        .font(.system(size: 40))
                                                        .foregroundColor(.gray)
                                                    Text("analysis.add.photo".localized)
                                                        .font(.system(size: 14, weight: .medium))
                                                        .foregroundColor(.primary)
                                                }
                                            )
                                    }
                                }
                            }
                            .padding(.horizontal)
                        }
                    } else {
                        // Zone de sélection d'image
                        VStack(spacing: 16) {
                            RoundedRectangle(cornerRadius: 16)
                                .fill(Color(.systemGray6))
                                .frame(height: 200)
                                .overlay(
                                    VStack(spacing: 16) {
                                        Image(systemName: "camera.fill")
                                            .font(.system(size: 50))
                                            .foregroundColor(.gray)
                                        
                                        Text("analysis.no.image".localized)
                                            .font(.system(size: 16, weight: .medium))
                                            .foregroundColor(.primary)
                                        
                                        Text("analysis.choose.option".localized)
                                            .font(.system(size: 14))
                                            .foregroundColor(.secondary)
                                            .multilineTextAlignment(.center)
                                    }
                                )
                            
                            // Boutons de sélection
                            HStack(spacing: 12) {
                                // Bouton caméra
                                Button(action: {
                                    if UIImagePickerController.isSourceTypeAvailable(.camera) {
                                        showCameraPicker = true
                                    } else {
                                        errorMessage = "analysis.camera.unavailable".localized
                                    }
                                }) {
                                    HStack {
                                        Image(systemName: "camera.fill")
                                        Text("analysis.take.photo".localized)
                                    }
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .background(Color.blue)
                                    .cornerRadius(12)
                                }
                                
                                // Bouton galerie
                                Button(action: {
                                    showPhotoPicker = true
                                }) {
                                    HStack {
                                        Image(systemName: "photo.on.rectangle")
                                        Text("analysis.gallery".localized)
                                    }
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(.primary)
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .background(Color(.systemGray5))
                                    .cornerRadius(12)
                                }
                                
                                // Afficher le nombre d'images sélectionnées
                                if !imageService.selectedImages.isEmpty {
                                    Text(String(format: "analysis.photos.count".localized, imageService.selectedImages.count))
                                        .font(.system(size: 12))
                                        .foregroundColor(.secondary)
                                        .padding(.top, 4)
                                }
                            }
                        }
                        .padding(.horizontal)
                    }
                    
                    // Avantages de l'app - style viral
                    VStack(alignment: .leading, spacing: 16) {
                        Text("analysis.benefits.title".localized)
                            .font(.system(size: 20, weight: .bold))
                            .foregroundStyle(
                                LinearGradient(
                                    gradient: Gradient(colors: [
                                        Color(red: 0.6, green: 0.3, blue: 0.9),
                                        Color(red: 0.9, green: 0.4, blue: 0.6)
                                    ]),
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .padding(.horizontal, 4)
                        
                        VStack(spacing: 12) {
                            ViralBenefitRow(
                                emoji: "⚡",
                                title: "analysis.benefit.diagnostic.title".localized,
                                description: "analysis.benefit.diagnostic.desc".localized,
                                gradientColors: [Color.blue, Color(red: 0.6, green: 0.3, blue: 0.9)]
                            )
                            
                            ViralBenefitRow(
                                emoji: "🤖",
                                title: "analysis.benefit.ai.title".localized,
                                description: "analysis.benefit.ai.desc".localized,
                                gradientColors: [Color(red: 0.6, green: 0.3, blue: 0.9), Color(red: 0.9, green: 0.4, blue: 0.6)]
                            )
                            
                            ViralBenefitRow(
                                emoji: "🛍️",
                                title: "analysis.benefit.shop.title".localized,
                                description: "analysis.benefit.shop.desc".localized,
                                gradientColors: [Color(red: 0.9, green: 0.4, blue: 0.6), Color(red: 1.0, green: 0.5, blue: 0.3)]
                            )
                            
                            ViralBenefitRow(
                                emoji: "📅",
                                title: "analysis.benefit.routine.title".localized,
                                description: "analysis.benefit.routine.desc".localized,
                                gradientColors: [Color(red: 0.6, green: 0.3, blue: 0.9), Color.purple]
                            )
                            
                            ViralBenefitRow(
                                emoji: "📊",
                                title: "analysis.benefit.profile.title".localized,
                                description: "analysis.benefit.profile.desc".localized,
                                gradientColors: [Color.blue, Color(red: 0.6, green: 0.3, blue: 0.9)]
                            )
                        }
                    }
                    .padding(20)
                    .background(
                        LinearGradient(
                            gradient: Gradient(colors: [
                                Color(red: 0.6, green: 0.3, blue: 0.9).opacity(0.08),
                                Color(red: 0.9, green: 0.4, blue: 0.6).opacity(0.05)
                            ]),
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .cornerRadius(22)
                    .overlay(
                        RoundedRectangle(cornerRadius: 22)
                            .stroke(
                                LinearGradient(
                                    gradient: Gradient(colors: [
                                        Color(red: 0.6, green: 0.3, blue: 0.9).opacity(0.3),
                                        Color(red: 0.9, green: 0.4, blue: 0.6).opacity(0.2)
                                    ]),
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 1.5
                            )
                    )
                    .padding(.horizontal)
                    
                    // Bouton d'analyse - style viral
                    if !imageService.selectedImages.isEmpty && !isAnalyzing {
                        Button(action: analyzeImages) {
                            HStack(spacing: 12) {
                                ZStack {
                                    Circle()
                                        .fill(Color.white.opacity(0.25))
                                        .frame(width: 44, height: 44)
                                    
                                    Image(systemName: "sparkles")
                                        .font(.system(size: 20, weight: .bold))
                                        .foregroundColor(.white)
                                }
                                
                                Text(imageService.selectedImages.count == 1 ? "analysis.analyze.one".localized : "analysis.analyze.multiple".localized)
                                    .font(.system(size: 17, weight: .bold))
                                    .foregroundColor(.white)
                                
                                Spacer()
                                
                                Image(systemName: "arrow.right.circle.fill")
                                    .font(.system(size: 24))
                                    .foregroundColor(.white)
                            }
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .padding(.horizontal, 20)
                            .background(
                                LinearGradient(
                                    gradient: Gradient(colors: [
                                        Color.blue,
                                        Color(red: 0.6, green: 0.3, blue: 0.9),
                                        Color(red: 0.9, green: 0.4, blue: 0.6)
                                    ]),
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .cornerRadius(18)
                            .shadow(color: Color(red: 0.6, green: 0.3, blue: 0.9).opacity(0.5), radius: 12, x: 0, y: 6)
                        }
                        .buttonStyle(PlainButtonStyle())
                        .padding(.horizontal)
                    }
                    
                    if isAnalyzing {
                        VStack(spacing: 16) {
                            ProgressView()
                                .scaleEffect(1.5)
                                .tint(Color(red: 0.6, green: 0.3, blue: 0.9))
                            
                            Text("analysis.analyzing.full".localized)
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(.primary)
                        }
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(
                            LinearGradient(
                                gradient: Gradient(colors: [
                                    Color(red: 0.6, green: 0.3, blue: 0.9).opacity(0.1),
                                    Color(red: 0.9, green: 0.4, blue: 0.6).opacity(0.05)
                                ]),
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .cornerRadius(18)
                        .padding(.horizontal)
                    }
                    
                    if let error = errorMessage {
                        Text(error)
                            .foregroundColor(.red)
                            .padding()
                    }
                }
                .padding(.bottom)
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("analysis.close.button".localized) {
                        dismiss()
                    }
                }
            }
            .sheet(item: $analysisResult) { result in
                DiagnosticView(analysisResult: result)
                    .onDisappear {
                        // Quand le diagnostic est fermé, fermer aussi AnalysisView
                        // Le DiagnosticTabView affichera automatiquement le résultat sauvegardé
                        dismiss()
                    }
            }
            .sheet(isPresented: $showCameraPicker) {
                ImagePicker(selectedImage: Binding(
                    get: { imageService.selectedImage },
                    set: { if let img = $0 { imageService.addImage(img) } }
                ), sourceType: .camera)
            }
            .photosPicker(isPresented: $showPhotoPicker, selection: $imageService.imageSelection, matching: .images)
        }
    }
    
    private func analyzeImages() {
        guard !imageService.selectedImages.isEmpty else { return }
        
        isAnalyzing = true
        errorMessage = nil
        
        Task {
            do {
                let result = try await networkService.analyzeImages(imageService.selectedImages)
                await MainActor.run {
                    analysisResult = result
                    isAnalyzing = false
                    // Sauvegarder le résultat pour l'onglet Diagnostic
                    if let encoded = try? JSONEncoder().encode(result) {
                        UserDefaults.standard.set(encoded, forKey: "lastAnalysisResult")
                        // Notifier les autres vues
                        NotificationCenter.default.post(name: NSNotification.Name("AnalysisResultUpdated"), object: nil)
                    }
                    // Sauvegarder dans l'historique avec les photos
                    let historyService = AnalysisHistoryService.shared
                    historyService.addAnalysis(result, images: imageService.selectedImages)
                    // Mettre à jour les statistiques de l'utilisateur
                    let authService = AuthService.shared
                    if let currentUser = authService.currentUser {
                        let newAnalysisCount = currentUser.analysisCount + 1
                        // Calculer le progrès (exemple : basé sur la densité globale)
                        let newProgress = result.diagnostic.globalDensity
                        authService.updateUserStatistics(analysisCount: newAnalysisCount, progress: newProgress, updateLastAnalysisDate: true)
                    }
                }
            } catch {
                await MainActor.run {
                    errorMessage = "Erreur lors de l'analyse: \(error.localizedDescription)"
                    isAnalyzing = false
                }
            }
        }
    }
}

struct TipRow: View {
    let text: String
    
    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            Text("•")
                .foregroundColor(.secondary)
            Text(text)
                .font(.system(size: 14))
                .foregroundColor(.primary)
        }
    }
}

struct ViralTipRow: View {
    let emoji: String
    let text: String
    
    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Text(emoji)
                .font(.system(size: 18))
            
            Text(text)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.primary)
        }
        .padding(.vertical, 2)
    }
}

#Preview {
    AnalysisView()
}

