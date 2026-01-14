//
//  HomeView.swift
//  baldapp
//
//  Created by Théophile toulemonde on 27/12/2025.
//

import SwiftUI

struct HomeView: View {
    @State private var showAnalysis = false
    let onContinue: () -> Void
    
    var body: some View {
        ScrollView {
            VStack(spacing: 30) {
                // Logo
                VStack(spacing: 16) {
                    // Logo personnalisé avec fallback
                    Group {
                        if UIImage(named: "app-logo") != nil {
                            Image("app-logo")
                                .resizable()
                                .aspectRatio(contentMode: .fit)
                        } else {
                            // Fallback: Logo avec tête et symbole d'interdiction
                            ZStack {
                                // Cercle bleu avec gradient
                                Circle()
                                    .fill(
                                        RadialGradient(
                                            gradient: Gradient(colors: [
                                                Color.blue.opacity(0.8),
                                                Color.blue.opacity(1.0)
                                            ]),
                                            center: .center,
                                            startRadius: 20,
                                            endRadius: 60
                                        )
                                    )
                                    .frame(width: 120, height: 120)
                                
                                // Tête en silhouette
                                Circle()
                                    .fill(Color(white: 0.95))
                                    .frame(width: 55, height: 55)
                                    .offset(y: -8)
                                
                                // Contour de la tête
                                Path { path in
                                    path.addEllipse(in: CGRect(x: 32.5, y: 25, width: 55, height: 55))
                                    // Cou
                                    path.move(to: CGPoint(x: 55, y: 80))
                                    path.addLine(to: CGPoint(x: 50, y: 95))
                                    path.addLine(to: CGPoint(x: 70, y: 95))
                                    path.addLine(to: CGPoint(x: 65, y: 80))
                                    path.closeSubpath()
                                }
                                .fill(Color(white: 0.95))
                                
                                // Symbole d'interdiction rouge
                                ZStack {
                                    Circle()
                                        .stroke(Color.red, lineWidth: 8)
                                        .frame(width: 110, height: 110)
                                    
                                    // Barre diagonale
                                    Rectangle()
                                        .fill(Color.red)
                                        .frame(width: 8, height: 100)
                                        .rotationEffect(.degrees(-45))
                                }
                            }
                            .shadow(color: Color.black.opacity(0.2), radius: 8, x: 0, y: 4)
                        }
                    }
                    .frame(width: 120, height: 120)
                    .cornerRadius(24)
                    
                    Text("BaldApp")
                        .font(.system(size: 42, weight: .bold))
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
                        .shadow(color: Color(red: 0.6, green: 0.3, blue: 0.9).opacity(0.3), radius: 8, x: 0, y: 4)
                    
                    Text("home.tagline".localized)
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(.primary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                        .padding(.top, 4)
                    
                    Text("home.subtitle".localized)
                        .font(.system(size: 14))
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }
                .padding(.top, 40)
                
                // Bouton principal - style viral
                Button(action: {
                    onContinue()
                }) {
                    HStack(spacing: 12) {
                        ZStack {
                            Circle()
                                .fill(Color.white.opacity(0.25))
                                .frame(width: 44, height: 44)
                            
                            Image(systemName: "sparkles")
                                .font(.system(size: 20, weight: .bold))
                                .foregroundColor(.white)
                        }
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text("home.start.button.full".localized)
                                .font(.system(size: 19, weight: .bold))
                                .foregroundColor(.white)
                            
                            Text("home.start.subtitle".localized)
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
                .padding(.horizontal)
                
                // Bouton analyse - Version améliorée et plus attractive
                Button(action: {
                    showAnalysis = true
                }) {
                    HStack(spacing: 12) {
                        // Icône avec fond circulaire
                        ZStack {
                            Circle()
                                .fill(Color.white.opacity(0.25))
                                .frame(width: 44, height: 44)
                            
                            Image(systemName: "camera.fill")
                                .font(.system(size: 20, weight: .semibold))
                                .foregroundColor(.white)
                        }
                        
                        VStack(alignment: .leading, spacing: 4) {
                            HStack(spacing: 6) {
                                Text("home.diagnostic.button.full".localized)
                                    .font(.system(size: 18, weight: .bold))
                                    .foregroundColor(.white)
                            }
                            
                            HStack(spacing: 4) {
                                Text("⚡")
                                    .font(.system(size: 12))
                                Text("home.diagnostic.button.subtitle".localized)
                                    .font(.system(size: 14, weight: .medium))
                            }
                            .foregroundColor(.white.opacity(0.9))
                        }
                        
                        Spacer()
                        
                        Image(systemName: "arrow.right.circle.fill")
                            .font(.system(size: 24))
                            .foregroundColor(.white)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 18)
                    .background(
                        LinearGradient(
                            colors: [
                                Color(red: 0.2, green: 0.4, blue: 0.9),
                                Color(red: 0.5, green: 0.2, blue: 0.8)
                            ],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .cornerRadius(20)
                    .shadow(color: Color(red: 0.5, green: 0.2, blue: 0.8).opacity(0.4), radius: 12, x: 0, y: 6)
                }
                .buttonStyle(PlainButtonStyle())
                .padding(.horizontal)
                .scaleEffect(1.0)
                .animation(.easeInOut(duration: 0.2), value: showAnalysis)
                
                // Section fonctionnalités - style viral
                VStack(alignment: .leading, spacing: 16) {
                    HStack(spacing: 8) {
                        Text("💫")
                            .font(.system(size: 20))
                        Text("home.features.title".localized)
                            .font(.system(size: 15, weight: .bold))
                            .foregroundColor(.primary)
                        Text("✨")
                            .font(.system(size: 20))
                    }
                    .padding(.horizontal)
                    
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
                        ViralFeatureCard(
                            emoji: "🤖",
                            icon: "camera.fill",
                            iconColor: .blue,
                            title: "home.feature.analysis.title".localized,
                            description: "home.feature.analysis.desc".localized
                        )
                        
                        ViralFeatureCard(
                            emoji: "🎯",
                            icon: "checkmark.shield.fill",
                            iconColor: Color(red: 0.6, green: 0.3, blue: 0.9),
                            title: "home.feature.diagnostic.real.title".localized,
                            description: "home.feature.diagnostic.real.desc".localized
                        )
                        
                        ViralFeatureCard(
                            emoji: "💬",
                            icon: "message.fill",
                            iconColor: Color(red: 0.6, green: 0.3, blue: 0.9),
                            title: "home.feature.ia.full.title".localized,
                            description: "home.feature.ia.full.desc".localized
                        )
                        
                        ViralFeatureCard(
                            emoji: "🛍️",
                            icon: "cube.box.fill",
                            iconColor: .pink,
                            title: "home.feature.shop.title".localized,
                            description: "home.feature.shop.desc".localized
                        )
                        
                        ViralFeatureCard(
                            emoji: "📅",
                            icon: "square.and.arrow.up.fill",
                            iconColor: Color(red: 0.6, green: 0.3, blue: 0.9),
                            title: "home.feature.routine.title".localized,
                            description: "home.feature.routine.desc".localized
                        )
                        
                        ViralFeatureCard(
                            emoji: "🥗",
                            icon: "shield.fill",
                            iconColor: .green,
                            title: "home.feature.nutrition.title".localized,
                            description: "home.feature.nutrition.desc".localized
                        )
                    }
                    .padding(.horizontal)
                }
                .padding(.vertical)
            }
            .padding(.bottom, 40)
        }
        .sheet(isPresented: $showAnalysis) {
            AnalysisView()
        }
    }
}

struct FeatureCard: View {
    let icon: String
    let iconColor: Color
    let title: String
    let description: String
    
    var body: some View {
        VStack(spacing: 12) {
            Circle()
                .fill(iconColor.opacity(0.2))
                .frame(width: 50, height: 50)
                .overlay(
                    Image(systemName: icon)
                        .foregroundColor(iconColor)
                        .font(.system(size: 24))
                )
            
            VStack(spacing: 4) {
                Text(title)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.primary)
                    .multilineTextAlignment(.center)
                
                Text(description)
                    .font(.system(size: 12))
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.05), radius: 4, x: 0, y: 2)
    }
}

struct ViralFeatureCard: View {
    let emoji: String
    let icon: String
    let iconColor: Color
    let title: String
    let description: String
    
    var body: some View {
        VStack(spacing: 12) {
            ZStack {
                // Fond avec gradient
                Circle()
                    .fill(
                        LinearGradient(
                            gradient: Gradient(colors: [
                                iconColor.opacity(0.3),
                                iconColor.opacity(0.15)
                            ]),
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 60, height: 60)
                
                // Emoji
                Text(emoji)
                    .font(.system(size: 28))
                
                // Icône système en overlay subtil
                Image(systemName: icon)
                    .foregroundColor(iconColor.opacity(0.3))
                    .font(.system(size: 20, weight: .semibold))
                    .offset(x: 20, y: 20)
            }
            
            VStack(spacing: 6) {
                Text(title)
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(.primary)
                    .multilineTextAlignment(.center)
                
                Text(description)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity)
        .background(
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(.systemBackground),
                    iconColor.opacity(0.03)
                ]),
                startPoint: .top,
                endPoint: .bottom
            )
        )
        .cornerRadius(18)
        .overlay(
            RoundedRectangle(cornerRadius: 18)
                .stroke(
                    LinearGradient(
                        gradient: Gradient(colors: [
                            iconColor.opacity(0.2),
                            iconColor.opacity(0.05)
                        ]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1.5
                )
        )
        .shadow(color: iconColor.opacity(0.15), radius: 8, x: 0, y: 4)
    }
}

#Preview {
    HomeView(onContinue: {})
}

