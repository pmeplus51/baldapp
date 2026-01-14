//
//  DiagnosticView.swift
//  baldapp
//
//  Created by Théophile toulemonde on 27/12/2025.
//

import SwiftUI
import Foundation

struct DiagnosticView: View {
    let analysisResult: AnalysisResult
    @Environment(\.dismiss) private var dismiss
    let showCloseButton: Bool
    @State private var globalScore: Int = 0
    @State private var showShareSheet = false
    @State private var showNewAnalysis = false
    
    init(analysisResult: AnalysisResult, showCloseButton: Bool = true) {
        self.analysisResult = analysisResult
        self.showCloseButton = showCloseButton
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                // Fond blanc pour toute la vue (en arrière-plan)
                Color(.systemBackground)
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 0) {
                        // Zone colorée avec gradient (header + métriques)
                        VStack(spacing: 24) {
                            // Spacer pour éviter le chevauchement avec le Dynamic Island et la barre de navigation
                            Spacer()
                                .frame(height: 80)
                            
                            // Header avec grand emoji et score global
                            VStack(spacing: 16) {
                                // Grand emoji basé sur le score
                                Text(scoreEmoji(globalScore))
                                    .font(.system(size: 100))
                                    .scaleEffect(1.1)
                                    .shadow(color: .black.opacity(0.2), radius: 10, x: 0, y: 5)
                                
                                // Titre énergique
                                Text(scoreTitle(globalScore))
                                    .font(.system(size: 28, weight: .bold))
                                    .foregroundColor(.white)
                                    .multilineTextAlignment(.center)
                                
                                // Score global en cercle
                                ZStack {
                                    Circle()
                                        .fill(
                                            LinearGradient(
                                                gradient: Gradient(colors: [
                                                    Color.white.opacity(0.3),
                                                    Color.white.opacity(0.1)
                                                ]),
                                                startPoint: .topLeading,
                                                endPoint: .bottomTrailing
                                            )
                                        )
                                        .frame(width: 140, height: 140)
                                        .overlay(
                                            Circle()
                                                .stroke(Color.white.opacity(0.5), lineWidth: 3)
                                        )
                                    
                                    VStack(spacing: 4) {
                                        Text("\(globalScore)")
                                            .font(.system(size: 48, weight: .bold))
                                            .foregroundColor(.white)
                                    Text("/ 100".localized)
                                        .font(.system(size: 18, weight: .medium))
                                        .foregroundColor(.white.opacity(0.8))
                                    }
                                }
                                
                                // Description du score
                                Text(scoreDescription(globalScore))
                                    .font(.system(size: 18, weight: .medium))
                                    .foregroundColor(.white.opacity(0.9))
                                    .multilineTextAlignment(.center)
                                    .padding(.horizontal)
                            }
                            .padding(.top, 20)
                            .padding(.bottom, 30)
                            
                            // Métriques individuelles avec descriptions fun
                            VStack(spacing: 16) {
                            Text("diagnostic.metrics.title".localized)
                                .font(.system(size: 22, weight: .bold))
                                .foregroundColor(.white)
                                .padding(.horizontal)
                                .frame(maxWidth: .infinity, alignment: .leading)
                            
                            ViralMetricCard(
                                title: "diagnostic.metric.frontal".localized,
                                emoji: getMetricEmoji(for: "frontal", value: extractPercentage(from: analysisResult.diagnostic.frontalRecessionDescription) ?? 50),
                                value: extractPercentage(from: analysisResult.diagnostic.frontalRecessionDescription) ?? 50,
                                description: getViralDescription(for: "frontal", value: extractPercentage(from: analysisResult.diagnostic.frontalRecessionDescription) ?? 50),
                                gradientColors: [Color.orange.opacity(0.8), Color.pink.opacity(0.6)]
                            )
                            
                            ViralMetricCard(
                                title: "diagnostic.metric.vertex".localized,
                                emoji: getMetricEmoji(for: "vertex", value: extractPercentage(from: analysisResult.diagnostic.vertexDensityDescription) ?? 50),
                                value: extractPercentage(from: analysisResult.diagnostic.vertexDensityDescription) ?? 50,
                                description: getViralDescription(for: "vertex", value: extractPercentage(from: analysisResult.diagnostic.vertexDensityDescription) ?? 50),
                                gradientColors: [Color.purple.opacity(0.8), Color.blue.opacity(0.6)]
                            )
                            
                            ViralMetricCard(
                                title: "diagnostic.metric.global".localized,
                                emoji: getMetricEmoji(for: "global", value: extractPercentage(from: analysisResult.diagnostic.globalDensityDescription) ?? 50),
                                value: extractPercentage(from: analysisResult.diagnostic.globalDensityDescription) ?? 50,
                                description: getViralDescription(for: "global", value: extractPercentage(from: analysisResult.diagnostic.globalDensityDescription) ?? 50),
                                gradientColors: [Color.green.opacity(0.8), Color.cyan.opacity(0.6)]
                            )
                            }
                            .padding(.horizontal)
                            
                            // Phase préventive avec recommandations (style viral)
                            if analysisResult.diagnostic.phase == "preventive" {
                                ViralRecommendationsCard(
                                    recommendations: analysisResult.routine.steps.first?.description ?? ""
                                )
                                .padding(.horizontal)
                                .padding(.bottom, 24)
                            } else {
                                Spacer()
                                    .frame(height: 24)
                            }
                        }
                        .padding(.top, 20)
                        .background(
                            // Background gradient pour la partie haute uniquement (dynamique selon le score)
                            ZStack(alignment: .bottom) {
                                let gradientColors = gradientColorsForScore(globalScore)
                                let bottomColor = gradientColors.last ?? gradientColors.first ?? Color.gray
                                
                                LinearGradient(
                                    gradient: Gradient(colors: gradientColors),
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                                
                                // Transition vers le blanc en bas du gradient (couleur basée sur le score)
                                LinearGradient(
                                    gradient: Gradient(stops: [
                                        .init(color: Color.clear, location: 0.7),
                                        .init(color: bottomColor.opacity(0.8), location: 0.85),
                                        .init(color: bottomColor.opacity(0.5), location: 0.95),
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
                        
                        // Zone blanche pour le footer et le reste
                        VStack(spacing: 16) {
                            // Section Footer - Style viral Gen Z
                            VStack(spacing: 16) {
                                // Bouton Partager mon score 🔥
                                Button(action: {
                                    showShareSheet = true
                                }) {
                                    HStack(spacing: 12) {
                                        ZStack {
                                            Circle()
                                                .fill(Color.white.opacity(0.25))
                                                .frame(width: 44, height: 44)
                                            
                                            Image(systemName: "flame.fill")
                                                .font(.system(size: 20, weight: .bold))
                                                .foregroundColor(.white)
                                        }
                                        
                                        VStack(alignment: .leading, spacing: 4) {
                                        Text("diagnostic.share.score".localized)
                                            .font(.system(size: 19, weight: .bold))
                                            .foregroundColor(.white)
                                        
                                        Text("diagnostic.share.subtitle".localized)
                                            .font(.system(size: 13, weight: .medium))
                                            .foregroundColor(.white.opacity(0.9))
                                        }
                                        
                                        Spacer()
                                        
                                        Image(systemName: "square.and.arrow.up.fill")
                                            .font(.system(size: 24))
                                            .foregroundColor(.white)
                                    }
                                    .frame(maxWidth: .infinity)
                                    .padding(.horizontal, 22)
                                    .padding(.vertical, 18)
                                    .background(
                                        LinearGradient(
                                            gradient: Gradient(colors: [
                                                Color(red: 1.0, green: 0.4, blue: 0.4),
                                                Color(red: 1.0, green: 0.6, blue: 0.2),
                                                Color(red: 1.0, green: 0.5, blue: 0.3)
                                            ]),
                                            startPoint: .leading,
                                            endPoint: .trailing
                                        )
                                    )
                                    .cornerRadius(22)
                                    .shadow(color: Color(red: 1.0, green: 0.5, blue: 0.3).opacity(0.5), radius: 16, x: 0, y: 8)
                                }
                                .buttonStyle(PlainButtonStyle())
                                
                                // Bouton Nouveau diagnostic 🚀
                                Button(action: {
                                    showNewAnalysis = true
                                }) {
                                    HStack(spacing: 12) {
                                        ZStack {
                                            Circle()
                                                .fill(Color.white.opacity(0.25))
                                                .frame(width: 44, height: 44)
                                            
                                            Image(systemName: "camera.fill")
                                                .font(.system(size: 20, weight: .bold))
                                                .foregroundColor(.white)
                                        }
                                        
                                        VStack(alignment: .leading, spacing: 4) {
                                        Text("diagnostic.newAnalysis.title".localized)
                                            .font(.system(size: 19, weight: .bold))
                                            .foregroundColor(.white)
                                        
                                        Text("diagnostic.newAnalysis.subtitle".localized)
                                            .font(.system(size: 13, weight: .medium))
                                            .foregroundColor(.white.opacity(0.9))
                                        }
                                        
                                        Spacer()
                                        
                                        Image(systemName: "arrow.right.circle.fill")
                                            .font(.system(size: 24))
                                            .foregroundColor(.white)
                                    }
                                    .frame(maxWidth: .infinity)
                                    .padding(.horizontal, 22)
                                    .padding(.vertical, 18)
                                    .background(
                                        LinearGradient(
                                            gradient: Gradient(colors: [
                                                Color(red: 0.6, green: 0.3, blue: 0.9),
                                                Color(red: 0.9, green: 0.4, blue: 0.6),
                                                Color(red: 1.0, green: 0.5, blue: 0.3)
                                            ]),
                                            startPoint: .leading,
                                            endPoint: .trailing
                                        )
                                    )
                                    .cornerRadius(22)
                                    .shadow(color: Color(red: 0.9, green: 0.4, blue: 0.6).opacity(0.5), radius: 16, x: 0, y: 8)
                                }
                                .buttonStyle(PlainButtonStyle())
                            }
                            .padding(.horizontal)
                            .padding(.top, 20)
                            .padding(.bottom, 120) // Padding supplémentaire pour éviter que les boutons soient cachés par la tab bar
                        }
                        .background(Color(.systemBackground))
                    }
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(.hidden, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                if showCloseButton {
                        ToolbarItem(placement: .navigationBarTrailing) {
                        Button("diagnostic.close".localized) {
                            dismiss()
                        }
                        .foregroundColor(.white)
                        .font(.system(size: 16, weight: .semibold))
                    }
                }
            }
            .onAppear {
                calculateGlobalScore()
            }
            .sheet(isPresented: $showShareSheet) {
                ShareSheet(activityItems: [shareText])
            }
            .sheet(isPresented: $showNewAnalysis) {
                AnalysisView()
            }
        }
    }
    
    // Texte de partage formaté
    private var shareText: String {
        let emoji = scoreEmoji(globalScore)
        let title = scoreTitle(globalScore)
        let description = scoreDescription(globalScore)
        
        return """
        \(emoji) Mon score capillaire BaldApp : \(globalScore)/100
        
        \(title)
        \(description)
        
        🎯 Découvre ton score avec BaldApp !
        """
    }
    
    // Calculer le score global basé sur les métriques
    private func calculateGlobalScore() {
        let frontalValue = extractPercentage(from: analysisResult.diagnostic.frontalRecessionDescription) ?? 50
        let vertexValue = extractPercentage(from: analysisResult.diagnostic.vertexDensityDescription) ?? 50
        let globalValue = extractPercentage(from: analysisResult.diagnostic.globalDensityDescription) ?? 50
        
        // Score global = moyenne inversée (plus c'est bon, plus le score est haut)
        // Pour recul frontal : plus bas = meilleur
        // Pour densités : plus haut = meilleur
        let frontalScore = max(0, 100 - frontalValue) // Inversé
        let vertexScore = vertexValue
        let globalScoreValue = globalValue
        
        globalScore = Int((frontalScore + vertexScore + globalScoreValue) / 3)
        
        // Ajuster pour que le score soit entre 0 et 100
        globalScore = max(0, min(100, globalScore))
    }
    
    // Extraire un pourcentage d'une description
    private func extractPercentage(from description: String) -> Int? {
        // Chercher des patterns comme "X%", "X pourcent", nombres suivis de %
        let patterns = [
            "([0-9]+)\\s*%",
            "([0-9]+)\\s*pourcent"
        ]
        
        for pattern in patterns {
            if let regex = try? NSRegularExpression(pattern: pattern, options: .caseInsensitive) {
                let range = NSRange(description.startIndex..., in: description)
                if let match = regex.firstMatch(in: description, options: [], range: range) {
                    if let percentRange = Range(match.range(at: 1), in: description) {
                        return Int(description[percentRange])
                    }
                }
            }
        }
        
        // Si pas de pourcentage, estimer basé sur les mots-clés
        let lowerDescription = description.lowercased()
        if lowerDescription.contains("aucun") || lowerDescription.contains("excellent") {
            return 90
        } else if lowerDescription.contains("léger") || lowerDescription.contains("bon") {
            return 75
        } else if lowerDescription.contains("modéré") || lowerDescription.contains("moyen") {
            return 50
        } else if lowerDescription.contains("avancé") || lowerDescription.contains("faible") {
            return 30
        }
        
        return 50 // Valeur par défaut
    }
    
    // Emoji basé sur le score (style viral Gen Z, drôle)
    private func scoreEmoji(_ score: Int) -> String {
        if score >= 80 {
            return "👑" // Roi/Royale de la chevelure
        } else if score >= 60 {
            return "😎" // Cool et stylé
        } else if score >= 50 {
            return "😊" // Positif et motivé
        } else if score >= 40 {
            return "😄" // Optimiste et souriant
        } else if score >= 30 {
            return "🥚" // Œuf : mode aéro-dynamique activé !
        } else {
            return "🥚" // Œuf : style minimaliste, potentiel max !
        }
    }
    
    // Titre basé sur le score (viral Gen Z, drôle mais jamais défaitiste)
    private func scoreTitle(_ score: Int) -> String {
        if score >= 80 {
            return "diagnostic.score.title.80plus".localized
        } else if score >= 60 {
            return "diagnostic.score.title.60to79".localized
        } else if score >= 50 {
            return "diagnostic.score.title.50to59".localized
        } else if score >= 40 {
            return "diagnostic.score.title.40to49".localized
        } else if score >= 30 {
            return "diagnostic.score.title.30to39".localized
        } else {
            return "diagnostic.score.title.below30".localized
        }
    }
    
    // Description basé sur le score (viral Gen Z, drôle, vraiment encourageant)
    private func scoreDescription(_ score: Int) -> String {
        if score >= 80 {
            return "diagnostic.score.desc.80plus".localized
        } else if score >= 60 {
            return "diagnostic.score.desc.60to79".localized
        } else if score >= 50 {
            return "diagnostic.score.desc.50to59".localized
        } else if score >= 40 {
            return "diagnostic.score.desc.40to49".localized
        } else if score >= 30 {
            return "diagnostic.score.desc.30to39".localized
        } else {
            return "diagnostic.score.desc.below30".localized
        }
    }
    
    // Emoji dynamique pour chaque métrique selon sa valeur (style viral Gen Z)
    private func getMetricEmoji(for metric: String, value: Int) -> String {
        switch metric {
        case "Recul Frontal":
            // Pour le recul frontal, plus c'est haut, plus c'est "aéro" (drôle mais positif)
            if value >= 70 {
                return "🏎️" // F1 mode
            } else if value >= 50 {
                return "🛫" // Avion mode
            } else if value >= 30 {
                return "🏄‍♂️" // Surf mode
            } else {
                return "👌" // Intact
            }
        case "Densité Vertex":
            // Pour les densités, plus c'est haut, mieux c'est
            if value >= 70 {
                return "🏔️" // Montagne luxuriante
            } else if value >= 50 {
                return "🌲" // Forêt moyenne
            } else if value >= 30 {
                return "🌱" // Germination
            } else {
                return "🌱" // Potentiel de croissance
            }
        case "Densité Globale":
            // Pour la densité globale, plus c'est haut, mieux c'est
            if value >= 70 {
                return "🌳" // Forêt dense
            } else if value >= 50 {
                return "🌿" // Végétation
            } else if value >= 30 {
                return "🍀" // Chance de croissance
            } else {
                return "🌱" // Potentiel max
            }
        default:
            return "📊"
        }
    }
    
    // Description virale pour chaque métrique (style Gen Z, drôle et vraiment encourageant)
    private func getViralDescription(for metric: String, value: Int) -> String {
        switch metric {
        case "Recul Frontal", "Frontal Recession":
            // Pour le recul frontal : plus la valeur est BASSE, mieux c'est (inversé)
            if value >= 70 {
                return "metric.frontal.70plus".localized
            } else if value >= 50 {
                return "metric.frontal.50to69".localized
            } else if value >= 30 {
                return "metric.frontal.30to49".localized
            } else {
                return "metric.frontal.below30".localized
            }
        case "Densité Vertex", "Vertex Density":
            // Pour la densité : plus la valeur est haute, mieux c'est
            if value >= 70 {
                return "metric.vertex.70plus".localized
            } else if value >= 50 {
                return "metric.vertex.50to69".localized
            } else if value >= 30 {
                return "metric.vertex.30to49".localized
            } else {
                return "metric.vertex.below30".localized
            }
        case "Densité Globale", "Global Density":
            // Pour la densité globale : plus la valeur est haute, mieux c'est
            if value >= 70 {
                return "metric.global.70plus".localized
            } else if value >= 50 {
                return "metric.global.50to69".localized
            } else if value >= 30 {
                return "metric.global.30to49".localized
            } else {
                return "metric.global.below30".localized
            }
        default:
            return "diagnostic.analyzing".localized
        }
    }
    
    // Couleurs du gradient en fonction du score global
    private func gradientColorsForScore(_ score: Int) -> [Color] {
        if score >= 80 {
            // Excellent : Vert clair / Vert foncé
            return [
                Color(red: 0.2, green: 0.9, blue: 0.5),
                Color(red: 0.1, green: 0.7, blue: 0.4)
            ]
        } else if score >= 60 {
            // Bon : Vert / Bleu-vert
            return [
                Color(red: 0.3, green: 0.8, blue: 0.6),
                Color(red: 0.2, green: 0.6, blue: 0.8)
            ]
        } else if score >= 40 {
            // Moyen : Orange / Jaune
            return [
                Color(red: 1.0, green: 0.7, blue: 0.3),
                Color(red: 1.0, green: 0.9, blue: 0.4)
            ]
        } else {
            // Faible : Rouge / Orange foncé
            return [
                Color(red: 1.0, green: 0.3, blue: 0.3),
                Color(red: 1.0, green: 0.5, blue: 0.2)
            ]
        }
    }
    
}

struct ViralMetricCard: View {
    let title: String
    let emoji: String
    let value: Int
    let description: String
    let gradientColors: [Color]
    
    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Text(emoji)
                    .font(.system(size: 32))
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(.white)
                    
                    Text(description)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.white.opacity(0.9))
                }
                
                Spacer()
                
                Text("\(value)%")
                    .font(.system(size: 32, weight: .bold))
                    .foregroundColor(.white)
            }
            
            // Barre de progression stylée
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color.white.opacity(0.3))
                        .frame(height: 12)
                    
                    RoundedRectangle(cornerRadius: 8)
                        .fill(
                            LinearGradient(
                                gradient: Gradient(colors: [Color.white, Color.white.opacity(0.8)]),
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: geometry.size.width * CGFloat(value) / 100, height: 12)
                        .shadow(color: .white.opacity(0.5), radius: 4, x: 0, y: 0)
                }
            }
            .frame(height: 12)
        }
        .padding(20)
        .background(
            LinearGradient(
                gradient: Gradient(colors: gradientColors),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .cornerRadius(20)
        .shadow(color: gradientColors.first?.opacity(0.4) ?? Color.black.opacity(0.2), radius: 12, x: 0, y: 6)
    }
}

struct ViralRecommendationsCard: View {
    let recommendations: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("💡")
                    .font(.system(size: 32))
                
                Text("diagnostic.phase.preventive".localized)
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.primary)
            }
            
            if !recommendations.isEmpty {
                Text(recommendations)
                    .font(.system(size: 15))
                    .foregroundColor(.primary)
                    .padding(.top, 4)
            } else {
                Text("diagnostic.phase.empty".localized)
                    .font(.system(size: 15))
                    .padding(.top, 4)
            }
        }
        .padding(20)
        .background(
            LinearGradient(
                gradient: Gradient(colors: [
                    Color.orange.opacity(0.9),
                    Color.yellow.opacity(0.7)
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .cornerRadius(20)
        .shadow(color: Color.orange.opacity(0.4), radius: 12, x: 0, y: 6)
    }
}

extension AnalysisResult: Identifiable {
    var id: UUID {
        diagnostic.id
    }
}

#Preview {
    DiagnosticView(analysisResult: AnalysisResult(
        diagnostic: Diagnostic(
            stage: "2-3",
            frontalRecession: 28,
            vertexDensity: 72,
            globalDensity: 45,
            phase: "preventive",
            frontalRecessionDescription: "Recul frontal modéré",
            vertexDensityDescription: "Densité au vertex normale",
            globalDensityDescription: "Densité globale modérée"
        ),
        products: [],
        routine: Routine(steps: [], resultsTimeline: ""),
        scientificNotes: ScientificNotes(
            biotin: "La biotine est essentielle pour la santé des cheveux",
            zinc: "Le zinc contribue à la croissance capillaire",
            caffeine: "La caféine stimule les follicules pileux"
        ),
        warningMessage: "Consultez un dermatologue si nécessaire"
    ))
}
