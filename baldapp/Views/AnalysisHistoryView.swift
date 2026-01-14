//
//  AnalysisHistoryView.swift
//  baldapp
//
//  Created by Théophile toulemonde on 27/12/2025.
//

import SwiftUI

struct AnalysisHistoryView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var historyService = AnalysisHistoryService.shared
    @State private var selectedAnalysis: AnalysisHistoryItem?
    
    var body: some View {
        NavigationView {
            ZStack {
                // Fond blanc pour toute la vue (en arrière-plan)
                Color(.systemBackground)
                    .ignoresSafeArea()
                
                if historyService.historyItems.isEmpty {
                    // Fond bleu pour l'état vide
                    LinearGradient(
                        gradient: Gradient(colors: [
                            Color(red: 0.3, green: 0.5, blue: 0.9),
                            Color(red: 0.4, green: 0.6, blue: 0.95)
                        ]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                    .ignoresSafeArea()
                    
                    // État vide
                    VStack(spacing: 24) {
                        Spacer()
                        
                        ZStack {
                            Circle()
                                .fill(Color.white.opacity(0.2))
                                .frame(width: 120, height: 120)
                                .overlay(
                                    Circle()
                                        .stroke(Color.white.opacity(0.3), lineWidth: 2)
                                )
                            
                            Text("📸")
                                .font(.system(size: 60))
                        }
                        .shadow(color: .black.opacity(0.2), radius: 10, x: 0, y: 5)
                        
                        Text("history.empty.title".localized)
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(.white)
                        
                        Text("history.empty.desc".localized)
                            .font(.system(size: 16))
                            .foregroundColor(.white.opacity(0.9))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 40)
                        
                        Spacer()
                    }
                } else {
                    VStack(spacing: 0) {
                        // Zone colorée avec gradient (header + liste)
                        VStack(spacing: 20) {
                            // Spacer pour éviter le Dynamic Island
                            Spacer()
                                .frame(height: 80)
                            
                            // Header
                            VStack(spacing: 12) {
                                Text("history.title.full".localized)
                                    .font(.system(size: 28, weight: .bold))
                                    .foregroundColor(.white)
                                
                                Text(historyService.historyItems.count == 1 ?
                                     String(format: "history.analysis.count".localized, historyService.historyItems.count) :
                                     String(format: "history.analysis.count.plural".localized, historyService.historyItems.count))
                                    .font(.system(size: 16, weight: .medium))
                                    .foregroundColor(.white.opacity(0.9))
                            }
                            .padding(.top, 20)
                            .padding(.bottom, 10)
                            
                            // Liste des analyses
                            ForEach(historyService.historyItems) { item in
                                AnalysisHistoryCard(item: item) {
                                    selectedAnalysis = item
                                }
                                .padding(.horizontal)
                            }
                        }
                        .background(
                            // Background gradient avec transition vers blanc
                            ZStack(alignment: .bottom) {
                                LinearGradient(
                                    gradient: Gradient(colors: [
                                        Color(red: 0.3, green: 0.5, blue: 0.9),
                                        Color(red: 0.4, green: 0.6, blue: 0.95)
                                    ]),
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                                
                                // Transition vers le blanc en bas du gradient
                                LinearGradient(
                                    gradient: Gradient(stops: [
                                        .init(color: Color.clear, location: 0.7),
                                        .init(color: Color(red: 0.4, green: 0.6, blue: 0.95).opacity(0.8), location: 0.85),
                                        .init(color: Color(red: 0.4, green: 0.6, blue: 0.95).opacity(0.5), location: 0.95),
                                        .init(color: Color(.systemBackground), location: 1.0)
                                    ]),
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                                .frame(height: 100)
                            }
                            .ignoresSafeArea(edges: .top)
                        )
                        
                        // Zone de transition supplémentaire pour garantir le blanc
                        Color(.systemBackground)
                            .frame(height: 20)
                        
                        // Zone blanche pour le footer
                        Color(.systemBackground)
                            .frame(height: 100)
                    }
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(.hidden, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: { dismiss() }) {
                        Image(systemName: "chevron.left")
                            .foregroundColor(.white)
                            .font(.system(size: 18, weight: .bold))
                    }
                }
                
                ToolbarItem(placement: .principal) {
                    Text("history.title".localized)
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.white)
                }
            }
            .sheet(item: $selectedAnalysis) { item in
                DiagnosticView(analysisResult: item.result)
            }
        }
    }
}

// Carte d'une analyse dans l'historique
struct AnalysisHistoryCard: View {
    let item: AnalysisHistoryItem
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 0) {
                // Photos en galerie
                if !item.images.isEmpty {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            ForEach(Array(item.images.enumerated()), id: \.offset) { index, image in
                                Image(uiImage: image)
                                    .resizable()
                                    .aspectRatio(contentMode: .fill)
                                    .frame(width: 120, height: 120)
                                    .clipShape(RoundedRectangle(cornerRadius: 12))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12)
                                            .stroke(Color.white.opacity(0.3), lineWidth: 2)
                                    )
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                    }
                }
                
                // Informations de l'analyse
                HStack {
                    VStack(alignment: .leading, spacing: 8) {
                        // Date et heure
                        HStack(spacing: 8) {
                            Text("📅")
                                .font(.system(size: 18))
                            Text(item.dateFormatted)
                                .font(.system(size: 16, weight: .bold))
                                .foregroundColor(.white)
                            
                            Text("•")
                                .foregroundColor(.white.opacity(0.5))
                            
                            Text(item.timeFormatted)
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.white.opacity(0.9))
                        }
                        
                        // Score global
                        HStack(spacing: 8) {
                            Text(scoreEmoji(item.globalScore))
                                .font(.system(size: 24))
                            
                            Text(String(format: "history.global.score".localized, item.globalScore))
                                .font(.system(size: 18, weight: .bold))
                                .foregroundColor(.white)
                        }
                        
                        // Stade
                        HStack(spacing: 6) {
                            Text("🎯")
                                .font(.system(size: 16))
                            Text(String(format: "history.stage".localized, item.result.diagnostic.stage))
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.white.opacity(0.9))
                        }
                    }
                    
                    Spacer()
                    
                    // Bouton voir détails
                    VStack {
                        Image(systemName: "chevron.right")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(.white.opacity(0.8))
                    }
                }
                .padding(16)
                .background(
                    LinearGradient(
                        gradient: Gradient(colors: [
                            gradientColorsForScore(item.globalScore).first ?? Color.gray,
                            gradientColorsForScore(item.globalScore).last ?? Color.gray
                        ]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                    .opacity(0.3)
                )
            }
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color.white.opacity(0.15))
                    .overlay(
                        RoundedRectangle(cornerRadius: 20)
                            .stroke(
                                LinearGradient(
                                    gradient: Gradient(colors: [
                                        Color.white.opacity(0.4),
                                        Color.white.opacity(0.1)
                                    ]),
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 1.5
                            )
                    )
            )
            .shadow(color: .black.opacity(0.2), radius: 12, x: 0, y: 6)
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    private func scoreEmoji(_ score: Int) -> String {
        if score >= 80 {
            return "👑"
        } else if score >= 60 {
            return "😎"
        } else if score >= 50 {
            return "😊"
        } else if score >= 40 {
            return "😄"
        } else if score >= 30 {
            return "🥚"
        } else {
            return "🥚"
        }
    }
    
    private func gradientColorsForScore(_ score: Int) -> [Color] {
        if score >= 80 {
            return [
                Color(red: 0.2, green: 0.9, blue: 0.5),
                Color(red: 0.1, green: 0.7, blue: 0.4)
            ]
        } else if score >= 60 {
            return [
                Color(red: 0.3, green: 0.8, blue: 0.6),
                Color(red: 0.2, green: 0.6, blue: 0.8)
            ]
        } else if score >= 40 {
            return [
                Color(red: 1.0, green: 0.7, blue: 0.3),
                Color(red: 1.0, green: 0.9, blue: 0.4)
            ]
        } else {
            return [
                Color(red: 1.0, green: 0.3, blue: 0.3),
                Color(red: 1.0, green: 0.5, blue: 0.2)
            ]
        }
    }
}

#Preview {
    AnalysisHistoryView()
}

