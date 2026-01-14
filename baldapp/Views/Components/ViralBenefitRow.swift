//
//  ViralBenefitRow.swift
//  baldapp
//
//  Created by AI Assistant
//

import SwiftUI

struct ViralBenefitRow: View {
    let emoji: String
    let title: String
    let description: String
    let gradientColors: [Color]
    
    var body: some View {
        HStack(spacing: 14) {
            // Emoji dans un cercle avec gradient
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            gradient: Gradient(colors: gradientColors.map { $0.opacity(0.2) }),
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 44, height: 44)
                
                Text(emoji)
                    .font(.system(size: 24))
            }
            
            // Texte
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.primary)
                
                Text(description)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            // Icône flèche
            Image(systemName: "arrow.right.circle.fill")
                .font(.system(size: 20))
                .foregroundStyle(
                    LinearGradient(
                        gradient: Gradient(colors: gradientColors),
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.systemBackground))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(
                            LinearGradient(
                                gradient: Gradient(colors: gradientColors.map { $0.opacity(0.3) }),
                                startPoint: .leading,
                                endPoint: .trailing
                            ),
                            lineWidth: 1.5
                        )
                )
                .shadow(color: gradientColors.first?.opacity(0.15) ?? Color.clear, radius: 8, x: 0, y: 4)
        )
    }
}

#Preview {
    VStack(spacing: 12) {
        ViralBenefitRow(
            emoji: "⚡",
            title: "Real & fast diagnostic",
            description: "Accurate analysis in 30 seconds",
            gradientColors: [Color.blue, Color.purple]
        )
        
        ViralBenefitRow(
            emoji: "🤖",
            title: "Specialized AI 24/7",
            description: "Expert always available",
            gradientColors: [Color.purple, Color.pink]
        )
    }
    .padding()
}


