//
//  ChatView.swift
//  baldapp
//
//  Created by Théophile toulemonde on 27/12/2025.
//

import SwiftUI

struct ChatView: View {
    @StateObject private var chatService = ChatService.shared
    @State private var messages: [ChatMessage] = []
    @State private var inputText = ""
    @State private var isSending = false
    @FocusState private var isTextFieldFocused: Bool
    
    var body: some View {
        NavigationView {
            ZStack {
                // Avatar médecin en arrière-plan (flou et discret)
                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        DoctorAvatarView()
                            .opacity(0.12)
                            .blur(radius: 4)
                            .offset(x: 50, y: 80)
                    }
                }
                .ignoresSafeArea()
                
                // Contenu du chat par-dessus
                VStack(spacing: 0) {
                    // Liste des messages
                    ScrollViewReader { proxy in
                        ScrollView {
                            LazyVStack(spacing: 12) {
                                // Message de bienvenue
                                if messages.isEmpty {
                                    WelcomeMessageView()
                                        .padding(.top, 40)
                                }
                                
                                ForEach(messages) { message in
                                    ChatBubble(message: message)
                                        .id(message.id)
                                }
                                
                                // Indicateur de frappe
                                if isSending {
                                    HStack(alignment: .bottom, spacing: 8) {
                                        Circle()
                                            .fill(
                                                LinearGradient(
                                                    gradient: Gradient(colors: [Color(red: 0.6, green: 0.3, blue: 0.9), Color(red: 0.9, green: 0.4, blue: 0.6)]),
                                                    startPoint: .topLeading,
                                                    endPoint: .bottomTrailing
                                                )
                                            )
                                            .frame(width: 32, height: 32)
                                            .overlay(
                                                Image(systemName: "stethoscope")
                                                    .font(.system(size: 16, weight: .medium))
                                                    .foregroundColor(.white)
                                            )
                                        
                                        TypingIndicatorView()
                                    }
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding(.horizontal, 16)
                                    .id("typing")
                                }
                            }
                            .padding(.vertical, 16)
                        }
                    .onChange(of: messages.count) {
                        if let lastMessage = messages.last {
                            withAnimation {
                                proxy.scrollTo(lastMessage.id, anchor: .bottom)
                            }
                        }
                    }
                    .onChange(of: isSending) {
                        if isSending {
                            withAnimation {
                                proxy.scrollTo("typing", anchor: .bottom)
                            }
                        }
                    }
                }
                
                Divider()
                
                // Champ de saisie
                HStack(spacing: 12) {
                    TextField("chat.input.placeholder".localized, text: $inputText, axis: .vertical)
                        .textFieldStyle(.plain)
                        .padding(.horizontal, 18)
                        .padding(.vertical, 14)
                        .background(
                            LinearGradient(
                                gradient: Gradient(colors: [
                                    Color(.systemGray6),
                                    Color(.systemGray6).opacity(0.8)
                                ]),
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .cornerRadius(26)
                        .overlay(
                            RoundedRectangle(cornerRadius: 26)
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
                        .lineLimit(1...5)
                        .focused($isTextFieldFocused)
                        .disabled(isSending)
                    
                    Button(action: sendMessage) {
                        if isSending {
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                .frame(width: 44, height: 44)
                        } else {
                            ZStack {
                                Circle()
                                    .fill(
                                        LinearGradient(
                                            gradient: Gradient(colors: [
                                                Color(red: 0.6, green: 0.3, blue: 0.9),
                                                Color(red: 0.9, green: 0.4, blue: 0.6)
                                            ]),
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                                    .frame(width: 44, height: 44)
                                
                                Image(systemName: "arrow.up.circle.fill")
                                    .font(.system(size: 24, weight: .bold))
                                    .foregroundColor(.white)
                            }
                            .shadow(color: Color(red: 0.6, green: 0.3, blue: 0.9).opacity(0.5), radius: 6, x: 0, y: 3)
                        }
                    }
                    .disabled(inputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || isSending)
                    .opacity(inputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? 0.5 : 1.0)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(Color(.systemBackground).opacity(0.95))
                }
            }
            .navigationTitle("chat.title".localized)
            .navigationBarTitleDisplayMode(.inline)
        }
    }
    
    private func sendMessage() {
        let text = inputText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty && !isSending else { return }
        
        // Ajouter le message de l'utilisateur
        let userMessage = ChatMessage(text: text, isUser: true)
        messages.append(userMessage)
        inputText = ""
        isTextFieldFocused = false
        isSending = true
        
        // Envoyer au backend avec timeout de 15 secondes
        Task {
            do {
                let response = try await chatService.sendMessage(text)
                await MainActor.run {
                    let aiMessage = ChatMessage(text: response, isUser: false)
                    messages.append(aiMessage)
                    isSending = false
                }
            } catch let error as ChatError {
                await MainActor.run {
                    // Utiliser le message d'erreur spécifique (notamment pour le timeout)
                    let errorMessage = ChatMessage(text: error.errorDescription ?? "Désolé, une erreur est survenue. Veuillez réessayer.", isUser: false)
                    messages.append(errorMessage)
                    isSending = false
                }
            } catch {
                await MainActor.run {
                    let errorMessage = ChatMessage(text: "Désolé, une erreur est survenue. Veuillez réessayer.", isUser: false)
                    messages.append(errorMessage)
                    isSending = false
                }
            }
        }
    }
}

struct WelcomeMessageView: View {
    var body: some View {
        VStack(spacing: 20) {
            // Avatar médecin (plus grand pour le message de bienvenue)
            DoctorAvatarView()
                .frame(width: 150, height: 210)
                .scaleEffect(0.75)
                .shadow(color: Color(red: 0.6, green: 0.3, blue: 0.9).opacity(0.3), radius: 12, x: 0, y: 6)
            
            VStack(spacing: 12) {
                Text("chat.welcome.hello".localized)
                    .font(.system(size: 30, weight: .bold))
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
                
                Text("chat.welcome.doctor".localized)
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.primary)
                
                Text("chat.welcome.description".localized)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.primary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
                    .padding(.top, 4)
            }
            .padding()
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
            .cornerRadius(20)
            .shadow(color: Color(red: 0.6, green: 0.3, blue: 0.9).opacity(0.2), radius: 8, x: 0, y: 4)
        }
    }
}

struct TypingIndicatorView: View {
    @State private var animationPhase = 0
    @State private var timer: Timer?
    
    var body: some View {
        HStack(spacing: 4) {
            ForEach(0..<3, id: \.self) { index in
                Circle()
                    .fill(Color.gray)
                    .frame(width: 8, height: 8)
                    .scaleEffect(animationPhase == index ? 1.2 : 0.8)
                    .animation(
                        Animation.easeInOut(duration: 0.6)
                            .repeatForever()
                            .delay(Double(index) * 0.2),
                        value: animationPhase
                    )
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Color(.systemGray6))
        .cornerRadius(20)
        .onAppear {
            timer = Timer.scheduledTimer(withTimeInterval: 0.6, repeats: true) { _ in
                animationPhase = (animationPhase + 1) % 3
            }
        }
        .onDisappear {
            timer?.invalidate()
        }
    }
}

#Preview {
    ChatView()
}

