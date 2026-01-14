//
//  PrivacyPolicyView.swift
//  baldapp
//
//  Created by Théophile toulemonde on 06/01/2026.
//

import SwiftUI

struct PrivacyPolicyView: View {
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    // En-tête
                    VStack(alignment: .leading, spacing: 8) {
                        Image(systemName: "shield.fill")
                            .font(.system(size: 50))
                            .foregroundColor(.green)
                            .padding(.top, 20)
                        
                        Text("privacy.title".localized)
                            .font(.system(size: 28, weight: .bold))
                        
                        Text("privacy.lastUpdate".localized)
                            .font(.system(size: 14))
                            .foregroundColor(.secondary)
                    }
                    .padding(.bottom, 10)
                    
                    // Contenu
                    VStack(alignment: .leading, spacing: 20) {
                        SectionView(
                            number: "1",
                            title: "privacy.section1.title".localized,
                            content: "privacy.section1.content".localized
                        )
                        
                        SectionView(
                            number: "2",
                            title: "privacy.section2.title".localized,
                            content: "privacy.section2.content".localized
                        )
                        
                        SectionView(
                            number: "3",
                            title: "privacy.section3.title".localized,
                            content: "privacy.section3.content".localized
                        )
                        
                        SectionView(
                            number: "4",
                            title: "privacy.section4.title".localized,
                            content: "privacy.section4.content".localized
                        )
                        
                        SectionView(
                            number: "5",
                            title: "privacy.section5.title".localized,
                            content: "privacy.section5.content".localized
                        )
                        
                        SectionView(
                            number: "6",
                            title: "privacy.section6.title".localized,
                            content: "privacy.section6.content".localized
                        )
                        
                        SectionView(
                            number: "7",
                            title: "privacy.section7.title".localized,
                            content: "privacy.section7.content".localized
                        )
                        
                        SectionView(
                            number: "8",
                            title: "privacy.section8.title".localized,
                            content: "privacy.section8.content".localized
                        )
                        
                        SectionView(
                            number: "9",
                            title: "privacy.section9.title".localized,
                            content: "privacy.section9.content".localized
                        )
                        
                        SectionView(
                            number: "10",
                            title: "privacy.section10.title".localized,
                            content: "privacy.section10.content".localized
                        )
                        
                        SectionView(
                            number: "11",
                            title: "privacy.section11.title".localized,
                            content: "privacy.section11.content".localized
                        )
                        
                        SectionView(
                            number: "12",
                            title: "privacy.section12.title".localized,
                            content: "privacy.section12.content".localized
                        )
                        
                        // Contact
                        VStack(alignment: .leading, spacing: 12) {
                            Text("privacy.contact.title".localized)
                                .font(.system(size: 18, weight: .semibold))
                            
                            Text("privacy.contact.subtitle".localized)
                                .font(.system(size: 15))
                                .foregroundColor(.secondary)
                            
                            HStack {
                                Image(systemName: "envelope.fill")
                                    .foregroundColor(.blue)
                                Text("pmeplus51@gmail.com")
                                    .font(.system(size: 15, weight: .medium))
                                    .foregroundColor(.blue)
                            }
                            .padding(.top, 4)
                        }
                        .padding()
                        .background(Color(.systemGray6))
                        .cornerRadius(12)
                        .padding(.top, 10)
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 30)
                }
            }
            .navigationTitle("profile.privacy".localized)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("privacy.close".localized) {
                        dismiss()
                    }
                }
            }
        }
    }
}

struct SectionView: View {
    let number: String
    let title: String
    let content: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top, spacing: 12) {
                Text(number)
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.white)
                    .frame(width: 32, height: 32)
                    .background(
                        LinearGradient(
                            colors: [Color(red: 0.6, green: 0.3, blue: 0.9), Color(red: 0.9, green: 0.3, blue: 0.6)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .cornerRadius(8)
                
                Text(title)
                    .font(.system(size: 18, weight: .semibold))
            }
            
            Text(content)
                .font(.system(size: 15))
                .foregroundColor(.secondary)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.leading, 44)
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.05), radius: 4, x: 0, y: 2)
    }
}

#Preview {
    PrivacyPolicyView()
}



