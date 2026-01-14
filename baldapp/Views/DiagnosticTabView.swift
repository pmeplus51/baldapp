//
//  DiagnosticTabView.swift
//  baldapp
//
//  Created by Théophile toulemonde on 27/12/2025.
//

import SwiftUI

struct DiagnosticTabView: View {
    @State private var analysisResult: AnalysisResult?
    
    var body: some View {
        Group {
            if let result = analysisResult {
                DiagnosticView(analysisResult: result, showCloseButton: false)
            } else {
                EmptyDiagnosticView()
            }
        }
        .onAppear {
            loadLastAnalysisResult()
        }
        .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("AnalysisResultUpdated"))) { _ in
            loadLastAnalysisResult()
        }
    }
    
    private func loadLastAnalysisResult() {
        if let data = UserDefaults.standard.data(forKey: "lastAnalysisResult"),
           let result = try? JSONDecoder().decode(AnalysisResult.self, from: data) {
            analysisResult = result
        }
    }
}

struct EmptyDiagnosticView: View {
    @State private var showAnalysisView = false
    
    var body: some View {
        NavigationView {
            ZStack {
                // Background gradient viral
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color(red: 0.2, green: 0.8, blue: 0.6).opacity(0.1),
                        Color(red: 0.3, green: 0.5, blue: 0.9).opacity(0.05)
                    ]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                VStack(spacing: 28) {
                    Spacer()
                    
                    ZStack {
                        Circle()
                            .fill(
                                LinearGradient(
                                    gradient: Gradient(colors: [
                                        Color(red: 0.6, green: 0.3, blue: 0.9).opacity(0.2),
                                        Color(red: 0.9, green: 0.4, blue: 0.6).opacity(0.1)
                                    ]),
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 120, height: 120)
                            .shadow(color: Color(red: 0.6, green: 0.3, blue: 0.9).opacity(0.3), radius: 16, x: 0, y: 8)
                        
                        Text("📸")
                            .font(.system(size: 70))
                    }
                    
                    VStack(spacing: 12) {
                        Text("diagnostic.empty.title".localized)
                            .font(.system(size: 26, weight: .bold))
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
                        
                        Text("diagnostic.empty.description".localized)
                            .font(.system(size: 17, weight: .medium))
                            .foregroundColor(.primary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 30)
                    }
                    
                    // Bouton pour lancer l'analyse
                    Button(action: {
                        showAnalysisView = true
                    }) {
                        HStack(spacing: 12) {
                            Text("🤖")
                                .font(.system(size: 24))
                            
                            Text("diagnostic.empty.button".localized)
                                .font(.system(size: 18, weight: .bold))
                                .foregroundColor(.white)
                            
                            Text("⚡")
                                .font(.system(size: 20))
                        }
                        .padding(.horizontal, 24)
                        .padding(.vertical, 16)
                        .background(
                            LinearGradient(
                                gradient: Gradient(colors: [
                                    Color.blue,
                                    Color(red: 0.6, green: 0.3, blue: 0.9)
                                ]),
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .cornerRadius(16)
                        .shadow(color: Color.blue.opacity(0.4), radius: 12, x: 0, y: 6)
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 20)
                    
                    Spacer()
                }
                .padding(.vertical, 40)
            }
            .navigationTitle("📊 Diagnostic")
            .sheet(isPresented: $showAnalysisView) {
                AnalysisView()
            }
        }
    }
}

