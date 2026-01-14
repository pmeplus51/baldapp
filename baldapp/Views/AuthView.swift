//
//  AuthView.swift
//  baldapp
//
//  Created by Théophile toulemonde on 27/12/2025.
//

import SwiftUI
import AuthenticationServices

struct AuthView: View {
    @StateObject private var authService = AuthService.shared
    @State private var authorizationController: ASAuthorizationController?
    
    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(red: 0.6, green: 0.3, blue: 0.9),
                    Color(red: 0.9, green: 0.4, blue: 0.6)
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 40) {
                    Spacer()
                        .frame(height: 100)
                    
                    // Logo avec emoji viral
                    VStack(spacing: 20) {
                        Text("👑")
                            .font(.system(size: 120))
                            .scaleEffect(1.1)
                            .shadow(color: .black.opacity(0.2), radius: 10, x: 0, y: 5)
                        
                        Text("BaldApp")
                            .font(.system(size: 42, weight: .bold))
                            .foregroundColor(.white)
                            .shadow(color: .black.opacity(0.2), radius: 4, x: 0, y: 2)
                        
                        Text("auth.tagline".localized)
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundColor(.white.opacity(0.95))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 32)
                    }
                    
                    // Features principales
                    VStack(spacing: 20) {
                        FeatureRow(emoji: "🤖", text: "auth.feature.analysis".localized)
                        FeatureRow(emoji: "📊", text: "auth.feature.progress".localized)
                        FeatureRow(emoji: "💬", text: "auth.feature.expert".localized)
                        FeatureRow(emoji: "🛍️", text: "auth.feature.products".localized)
                    }
                    .padding(.vertical, 30)
                    .padding(.horizontal, 32)
                    .background(
                        RoundedRectangle(cornerRadius: 25)
                            .fill(Color.white.opacity(0.2))
                            .overlay(
                                RoundedRectangle(cornerRadius: 25)
                                    .stroke(Color.white.opacity(0.3), lineWidth: 2)
                            )
                    )
                    .padding(.horizontal, 24)
                    .shadow(color: .black.opacity(0.1), radius: 15, x: 0, y: 8)
                    
                    // Bouton Sign in with Apple
                    VStack(spacing: 16) {
                        SignInWithAppleButton { authorization in
                            authService.signInWithApple(authorization: authorization)
                        }
                        .frame(height: 56)
                        .shadow(color: .black.opacity(0.2), radius: 8, x: 0, y: 4)
                        .padding(.horizontal, 32)
                        
                        Text("auth.signin.text".localized)
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.white.opacity(0.9))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 32)
                    }
                    .padding(.top, 20)
                    
                    // Texte de confidentialité
                    Text("auth.privacy.text".localized)
                        .font(.system(size: 12))
                        .foregroundColor(.white.opacity(0.7))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 40)
                        .padding(.top, 10)
                    
                    Spacer()
                        .frame(height: 60)
                }
            }
        }
    }
}

struct FeatureRow: View {
    let emoji: String
    let text: String
    
    var body: some View {
        HStack(spacing: 16) {
            Text(emoji)
                .font(.system(size: 32))
            
            Text(text)
                .font(.system(size: 17, weight: .semibold))
                .foregroundColor(.white)
            
            Spacer()
        }
    }
}


#Preview {
    AuthView()
}

