//
//  ChatBubble.swift
//  baldapp
//
//  Created by Théophile toulemonde on 27/12/2025.
//

import SwiftUI

struct ChatBubble: View {
    let message: ChatMessage
    
    var body: some View {
        HStack(alignment: .bottom, spacing: 8) {
            if !message.isUser {
                // Avatar médecin (gauche)
                ZStack {
                    Circle()
                        .fill(Color.white)
                        .frame(width: 32, height: 32)
                    
                    // Tête chauve simplifiée
                    Circle()
                        .fill(
                            LinearGradient(
                                gradient: Gradient(colors: [
                                    Color(red: 0.85, green: 0.75, blue: 0.65),
                                    Color(red: 0.90, green: 0.80, blue: 0.70)
                                ]),
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 24, height: 24)
                    
                    // Icône stéthoscope
                    Image(systemName: "stethoscope")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(Color(red: 0.3, green: 0.7, blue: 0.9))
                        .offset(y: -2)
                }
            }
            
            VStack(alignment: message.isUser ? .trailing : .leading, spacing: 4) {
                Text(message.text)
                    .font(.system(size: 16))
                    .foregroundColor(message.isUser ? .white : .primary)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .background(
                        message.isUser
                        ? AnyView(
                            LinearGradient(
                                gradient: Gradient(colors: [Color(red: 0.6, green: 0.3, blue: 0.9), Color(red: 0.9, green: 0.4, blue: 0.6)]),
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        : AnyView(Color(.systemGray6))
                    )
                    .cornerRadius(20)
                
                Text(formatTime(message.timestamp))
                    .font(.system(size: 11))
                    .foregroundColor(.secondary)
                    .padding(.horizontal, 4)
            }
            
            if message.isUser {
                // Avatar utilisateur (droite)
                Circle()
                    .fill(Color(.systemGray4))
                    .frame(width: 32, height: 32)
                    .overlay(
                        Image(systemName: "person.fill")
                            .font(.system(size: 14))
                            .foregroundColor(.white)
                    )
            }
        }
        .frame(maxWidth: .infinity, alignment: message.isUser ? .trailing : .leading)
        .padding(.horizontal, 16)
        .padding(.vertical, 4)
    }
    
    private func formatTime(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
}

#Preview {
    VStack(spacing: 16) {
        ChatBubble(message: ChatMessage(text: "Bonjour ! Comment puis-je vous aider aujourd'hui ?", isUser: false))
        ChatBubble(message: ChatMessage(text: "J'aimerais en savoir plus sur les produits recommandés", isUser: true))
    }
    .padding()
}

