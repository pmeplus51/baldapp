//
//  ProgressView.swift
//  baldapp
//
//  Created by Théophile toulemonde on 27/12/2025.
//

import SwiftUI

struct HairProgressView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var globalProgress: Double = 23.0 // Exemple : +23%
    @State private var journeyDays: Int = 45 // Exemple : 45 jours
    @State private var selectedTab: ProgressTab = .overview
    
    var body: some View {
        NavigationView {
            ZStack {
                // Fond blanc pour toute la vue (en arrière-plan)
                Color(.systemBackground)
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 0) {
                        // Zone colorée avec gradient (header + stats)
                        VStack(spacing: 24) {
                            // Spacer pour éviter le Dynamic Island
                            Spacer()
                                .frame(height: 80)
                            
                            // Header principal avec transformation
                            VStack(spacing: 16) {
                                // Grand emoji selon le progrès
                                Text(progressEmoji(globalProgress))
                                    .font(.system(size: 120))
                                    .scaleEffect(1.1)
                                    .shadow(color: .black.opacity(0.2), radius: 10, x: 0, y: 5)
                                
                                // Titre viral
                                Text(progressTitle(globalProgress))
                                    .font(.system(size: 32, weight: .bold))
                                    .foregroundColor(.white)
                                    .multilineTextAlignment(.center)
                                    .shadow(color: .black.opacity(0.2), radius: 4, x: 0, y: 2)
                                
                                // Sous-titre drôle
                                Text(progressSubtitle(globalProgress))
                                    .font(.system(size: 18, weight: .medium))
                                    .foregroundColor(.white.opacity(0.9))
                                    .multilineTextAlignment(.center)
                                
                                // Score de progression principal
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
                                        .frame(width: 160, height: 160)
                                        .overlay(
                                            Circle()
                                                .stroke(Color.white.opacity(0.5), lineWidth: 4)
                                        )
                                    
                                    VStack(spacing: 6) {
                                        Text("+\(Int(globalProgress))%")
                                            .font(.system(size: 52, weight: .bold))
                                            .foregroundColor(.white)
                                        
                                        Text("progress.improvement".localized)
                                            .font(.system(size: 16, weight: .medium))
                                            .foregroundColor(.white.opacity(0.9))
                                    }
                                }
                                
                                // Durée du journey
                                HStack(spacing: 8) {
                                    Text("🚀")
                                        .font(.system(size: 24))
                                    Text(String(format: "progress.journey.days".localized, journeyDays))
                                        .font(.system(size: 18, weight: .semibold))
                                        .foregroundColor(.white.opacity(0.9))
                                }
                                .padding(.horizontal, 20)
                                .padding(.vertical, 12)
                                .background(
                                    Capsule()
                                        .fill(Color.white.opacity(0.2))
                                        .overlay(
                                            Capsule()
                                                .stroke(Color.white.opacity(0.3), lineWidth: 1.5)
                                        )
                                )
                            }
                            .padding(.top, 20)
                            .padding(.bottom, 30)
                            
                            // Stats rapides en cartes
                            HStack(spacing: 16) {
                                StatQuickCard(emoji: "🔥", value: "12", label: "progress.stats.streaks".localized)
                                StatQuickCard(emoji: "📸", value: "7", label: "progress.stats.analyses".localized)
                                StatQuickCard(emoji: "📅", value: "\(journeyDays)", label: "progress.stats.days".localized)
                            }
                            .padding(.horizontal)
                            
                            // Onglets de navigation
                            HStack(spacing: 0) {
                                ProgressTabButton(
                                    title: "progress.overview".localized,
                                    isSelected: selectedTab == .overview
                                ) {
                                    selectedTab = .overview
                                }
                                
                                ProgressTabButton(
                                    title: "progress.weekly".localized,
                                    isSelected: selectedTab == .weekly
                                ) {
                                    selectedTab = .weekly
                                }
                            }
                            .padding(.horizontal)
                            .padding(.top, 20)
                            
                            // Contenu selon l'onglet sélectionné (dans la zone gradient)
                            if selectedTab == .overview {
                                OverviewTabContent(globalProgress: globalProgress)
                            } else {
                                WeeklyEvolutionTabContent(globalProgress: globalProgress)
                            }
                        }
                        .padding(.top, 20)
                        .padding(.bottom, 40)
                        .background(
                            // Background gradient pour toute la zone colorée
                            LinearGradient(
                                gradient: Gradient(colors: gradientColorsForProgress(globalProgress)),
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                            .ignoresSafeArea(edges: .top)
                        )
                        
                        // Transition vers le blanc (séparée pour être après le contenu)
                        whiteTransitionGradient
                        
                        // Zone blanche finale pour le footer
                        Color(.systemBackground)
                            .frame(height: 120)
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
                    Text("progress.title".localized)
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.white)
                }
            }
        }
    }
    
    // Couleurs du gradient selon le progrès
    private func gradientColorsForProgress(_ progress: Double) -> [Color] {
        if progress >= 20 {
            return [
                Color(red: 0.2, green: 0.9, blue: 0.5),
                Color(red: 0.1, green: 0.7, blue: 0.4)
            ]
        } else if progress >= 10 {
            return [
                Color(red: 0.3, green: 0.8, blue: 0.6),
                Color(red: 0.2, green: 0.6, blue: 0.8)
            ]
        } else if progress > 0 {
            return [
                Color(red: 1.0, green: 0.7, blue: 0.3),
                Color(red: 1.0, green: 0.9, blue: 0.4)
            ]
        } else {
            return [
                Color(red: 0.6, green: 0.3, blue: 0.9),
                Color(red: 0.9, green: 0.4, blue: 0.6)
            ]
        }
    }
    
    // Emoji selon le progrès
    private func progressEmoji(_ progress: Double) -> String {
        if progress >= 20 {
            return "🤩" // Star eyes - transformation insane
        } else if progress >= 10 {
            return "😎" // Cool - ça déchire
        } else if progress > 0 {
            return "😊" // Positif - on y croit
        } else {
            return "🚀" // Démarrage - c'est le début
        }
    }
    
    // Titre selon le progrès (viral Gen Z)
    private func progressTitle(_ progress: Double) -> String {
        if progress >= 20 {
            return "progress.title.20plus".localized
        } else if progress >= 10 {
            return "progress.title.10to19".localized
        } else if progress > 0 {
            return "progress.title.1to9".localized
        } else {
            return "progress.title.0".localized
        }
    }
    
    // Sous-titre drôle et motivant
    private func progressSubtitle(_ progress: Double) -> String {
        if progress >= 20 {
            return "progress.subtitle.20plus".localized
        } else if progress >= 10 {
            return "progress.subtitle.10to19".localized
        } else if progress > 0 {
            return "progress.subtitle.1to9".localized
        } else {
            return "progress.subtitle.0".localized
        }
    }
    
    // Gradient de transition vers le blanc (computed property)
    private var whiteTransitionGradient: some View {
        let gradientColors = gradientColorsForProgress(globalProgress)
        let bottomColor = gradientColors.last ?? gradientColors.first ?? Color.gray
        
        return LinearGradient(
            gradient: Gradient(stops: [
                .init(color: bottomColor.opacity(0.8), location: 0.0),
                .init(color: bottomColor.opacity(0.6), location: 0.3),
                .init(color: bottomColor.opacity(0.3), location: 0.6),
                .init(color: Color(.systemBackground).opacity(0.7), location: 0.85),
                .init(color: Color(.systemBackground), location: 1.0)
            ]),
            startPoint: .top,
            endPoint: .bottom
        )
        .frame(height: 100)
    }
}

enum ProgressTab {
    case overview, weekly
}

// Vue d'ensemble avec métriques détaillées
struct OverviewTabContent: View {
    let globalProgress: Double
    
    var body: some View {
        VStack(spacing: 20) {
            // Carte Densité Globale
            ProgressDetailCard(
                title: "diagnostic.metric.global".localized,
                emoji: "✨",
                beforeValue: 52,
                afterValue: 64,
                change: "+12%",
                changeColor: .green,
                changeEmoji: "💪",
                gradientColors: [Color.green.opacity(0.8), Color.cyan.opacity(0.6)]
            )
            
            // Carte Densité Vertex
            ProgressDetailCard(
                title: "diagnostic.metric.vertex".localized,
                emoji: "💜",
                beforeValue: 58,
                afterValue: 68,
                change: "+10%",
                changeColor: .green,
                changeEmoji: "🔥",
                gradientColors: [Color.purple.opacity(0.8), Color.blue.opacity(0.6)]
            )
            
            // Carte Recul Frontal (drôle car négatif mais positif en réalité)
            ProgressDetailCard(
                title: "diagnostic.metric.frontal".localized,
                emoji: "🎯",
                beforeValue: 42,
                afterValue: 35,
                change: "-7%",
                changeColor: .orange,
                changeEmoji: "🏎️",
                gradientColors: [Color.orange.opacity(0.8), Color.pink.opacity(0.6)],
                isReversed: true // Pour le recul, moins c'est mieux
            )
        }
        .padding(.horizontal)
        .padding(.top, 20)
    }
}

// Évolution semaine par semaine
struct WeeklyEvolutionTabContent: View {
    let globalProgress: Double
    
    var weeklyData: [(week: String, progress: Int, label: String)] {
        [
            ("S1", 3, "+3%"),
            ("S2", 3, "+3%"),
            ("S3", 3, "+3%"),
            ("S4", 7, "+7%"),
            ("S5", 12, "+12%"),
            ("S6", 15, "+15%")
        ]
    }
    
    var body: some View {
        VStack(spacing: 20) {
            // Titre de section
            HStack {
                Text("📈")
                    .font(.system(size: 28))
                Text("progress.weekly.title".localized)
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.white)
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text("progress.weekly.last6".localized)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.white.opacity(0.8))
                    Text("+\(Int(globalProgress))%")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.white)
                }
            }
            .padding(.horizontal)
            
            // Graphique de progression
            VStack(spacing: 12) {
                ForEach(Array(weeklyData.enumerated()), id: \.offset) { index, data in
                    WeeklyProgressRow(
                        week: data.week,
                        progress: data.progress,
                        label: data.label,
                        isLatest: index == weeklyData.count - 1
                    )
                }
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color.white.opacity(0.15))
                    .overlay(
                        RoundedRectangle(cornerRadius: 20)
                            .stroke(Color.white.opacity(0.3), lineWidth: 1.5)
                    )
            )
            .padding(.horizontal)
            
            // Tendance
            HStack {
                Text("progress.trend".localized)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.white.opacity(0.9))
                
                Text("✅")
                    .font(.system(size: 20))
                
                Text("progress.trend.rising".localized)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.white)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
            .background(
                Capsule()
                    .fill(
                        LinearGradient(
                            gradient: Gradient(colors: [
                                Color.pink.opacity(0.3),
                                Color.purple.opacity(0.3)
                            ]),
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .overlay(
                        Capsule()
                            .stroke(Color.white.opacity(0.3), lineWidth: 1.5)
                    )
            )
            .padding(.horizontal)
        }
        .padding(.top, 20)
    }
}

// Carte de stat rapide
struct StatQuickCard: View {
    let emoji: String
    let value: String
    let label: String
    
    var body: some View {
        VStack(spacing: 10) {
            Text(emoji)
                .font(.system(size: 40))
            
            Text(value)
                .font(.system(size: 28, weight: .bold))
                .foregroundColor(.white)
            
            Text(label)
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(.white.opacity(0.9))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(Color.white.opacity(0.15))
                .overlay(
                    RoundedRectangle(cornerRadius: 18)
                        .stroke(Color.white.opacity(0.3), lineWidth: 1.5)
                )
        )
        .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 4)
    }
}

// Bouton d'onglet
struct ProgressTabButton: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 16, weight: isSelected ? .bold : .semibold))
                .foregroundColor(isSelected ? .white : .white.opacity(0.7))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(isSelected ? Color.white.opacity(0.2) : Color.clear)
                )
        }
    }
}

// Carte de progression détaillée (Avant/Après)
struct ProgressDetailCard: View {
    let title: String
    let emoji: String
    let beforeValue: Int
    let afterValue: Int
    let change: String
    let changeColor: Color
    let changeEmoji: String
    let gradientColors: [Color]
    var isReversed: Bool = false // Pour le recul frontal où moins = mieux
    
    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Text(emoji)
                    .font(.system(size: 32))
                
                Text(title)
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.white)
                
                Spacer()
                
                HStack(spacing: 4) {
                    Text(change)
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(changeColor)
                    Text(changeEmoji)
                        .font(.system(size: 20))
                }
            }
            
            // Barre de progression Avant/Après
            HStack(spacing: 12) {
                // Avant
                VStack(spacing: 6) {
                    Text("progress.detail.before".localized)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.white.opacity(0.8))
                    
                    GeometryReader { geometry in
                        ZStack(alignment: .leading) {
                            RoundedRectangle(cornerRadius: 8)
                                .fill(Color.white.opacity(0.3))
                                .frame(height: 20)
                            
                            RoundedRectangle(cornerRadius: 8)
                                .fill(Color.black.opacity(0.6))
                                .frame(width: geometry.size.width * CGFloat(beforeValue) / 100, height: 20)
                        }
                    }
                    .frame(height: 20)
                    
                    Text("\(beforeValue)%")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.white.opacity(0.9))
                    
                    Text("😥")
                        .font(.system(size: 20))
                }
                
                // Flèche
                Image(systemName: "arrow.right")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.white.opacity(0.8))
                
                // Après
                VStack(spacing: 6) {
                    Text("progress.detail.after".localized)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.white.opacity(0.8))
                    
                    GeometryReader { geometry in
                        ZStack(alignment: .leading) {
                            RoundedRectangle(cornerRadius: 8)
                                .fill(Color.white.opacity(0.3))
                                .frame(height: 20)
                            
                            RoundedRectangle(cornerRadius: 8)
                                .fill(
                                    LinearGradient(
                                        gradient: Gradient(colors: gradientColors),
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .frame(width: geometry.size.width * CGFloat(afterValue) / 100, height: 20)
                                .shadow(color: gradientColors.first?.opacity(0.5) ?? Color.clear, radius: 4, x: 0, y: 2)
                        }
                    }
                    .frame(height: 20)
                    
                    Text("\(afterValue)%")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.white)
                    
                    Text(isReversed ? "😊" : "😊")
                        .font(.system(size: 20))
                }
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(
                    LinearGradient(
                        gradient: Gradient(colors: gradientColors),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(Color.white.opacity(0.3), lineWidth: 1.5)
                )
        )
        .shadow(color: gradientColors.first?.opacity(0.4) ?? Color.black.opacity(0.2), radius: 12, x: 0, y: 6)
    }
}

// Ligne de progression hebdomadaire
struct WeeklyProgressRow: View {
    let week: String
    let progress: Int
    let label: String
    let isLatest: Bool
    
    var body: some View {
        HStack(spacing: 12) {
            Text(week)
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(.white)
                .frame(width: 40)
            
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 6)
                        .fill(Color.white.opacity(0.2))
                        .frame(height: 24)
                    
                    RoundedRectangle(cornerRadius: 6)
                        .fill(
                            LinearGradient(
                                gradient: Gradient(colors: [
                                    Color.white.opacity(0.6),
                                    Color.white.opacity(0.4)
                                ]),
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: geometry.size.width * CGFloat(progress) / 20, height: 24)
                        .shadow(color: .white.opacity(0.3), radius: 4, x: 0, y: 2)
                }
            }
            .frame(height: 24)
            
            Text(label)
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(.white)
                .frame(width: 50, alignment: .trailing)
            
            if isLatest {
                Text("🔥")
                    .font(.system(size: 18))
            }
        }
    }
}

#Preview {
    HairProgressView()
}

