//
//  FAQView.swift
//  baldapp
//
//  Created by Théophile toulemonde on 06/01/2026.
//

import SwiftUI
import UIKit

struct FAQView: View {
    @Environment(\.dismiss) var dismiss
    @State private var expandedQuestions: Set<Int> = []
    
    var faqItems: [FAQItem] {
        [
            FAQItem(
                question: "faq.q1.question".localized,
                answer: "faq.q1.answer".localized
            ),
            FAQItem(
                question: "faq.q2.question".localized,
                answer: "faq.q2.answer".localized
            ),
            FAQItem(
                question: "faq.q3.question".localized,
                answer: "faq.q3.answer".localized
            ),
            FAQItem(
                question: "faq.q4.question".localized,
                answer: "faq.q4.answer".localized
            ),
            FAQItem(
                question: "faq.q5.question".localized,
                answer: "faq.q5.answer".localized
            ),
            FAQItem(
                question: "faq.q6.question".localized,
                answer: "faq.q6.answer".localized
            ),
            FAQItem(
                question: "faq.q7.question".localized,
                answer: "faq.q7.answer".localized
            ),
            FAQItem(
                question: "faq.q8.question".localized,
                answer: "faq.q8.answer".localized
            ),
            FAQItem(
                question: "faq.q9.question".localized,
                answer: "faq.q9.answer".localized
            ),
            FAQItem(
                question: "faq.q10.question".localized,
                answer: "faq.q10.answer".localized
            )
        ]
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // En-tête
                    VStack(spacing: 8) {
                        Image(systemName: "questionmark.circle.fill")
                            .font(.system(size: 50))
                            .foregroundColor(.blue)
                            .padding(.top, 20)
                        
                        Text("faq.title".localized)
                            .font(.system(size: 28, weight: .bold))
                        
                        Text("faq.subtitle".localized)
                            .font(.system(size: 16))
                            .foregroundColor(.secondary)
                    }
                    .padding(.bottom, 10)
                    
                    // Liste des questions
                    VStack(spacing: 12) {
                        ForEach(Array(faqItems.enumerated()), id: \.offset) { index, item in
                            FAQCard(
                                item: item,
                                isExpanded: expandedQuestions.contains(index),
                                index: index,
                                onToggle: {
                                    if expandedQuestions.contains(index) {
                                        expandedQuestions.remove(index)
                                    } else {
                                        expandedQuestions.insert(index)
                                    }
                                }
                            )
                        }
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 20)
                    
                    // Contact
                    VStack(spacing: 12) {
                        Text("faq.contact.title".localized)
                            .font(.system(size: 16, weight: .semibold))
                        
                        Text("faq.contact.subtitle".localized)
                            .font(.system(size: 14))
                            .foregroundColor(.secondary)
                        
                        Button(action: {
                            let email = "pmepmus51@gmail.com"
                            let subject = "Question - BaldApp"
                            if let url = URL(string: "mailto:\(email)?subject=\(subject.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? subject)") {
                                UIApplication.shared.open(url)
                            }
                        }) {
                            HStack {
                                Image(systemName: "envelope.fill")
                                Text("faq.contact.button".localized)
                            }
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 24)
                            .padding(.vertical, 12)
                            .background(
                                LinearGradient(
                                    colors: [Color(red: 0.6, green: 0.3, blue: 0.9), Color(red: 0.9, green: 0.3, blue: 0.6)],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .cornerRadius(12)
                        }
                        .padding(.top, 8)
                    }
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(16)
                    .padding(.horizontal)
                    .padding(.bottom, 20)
                }
            }
            .navigationTitle("FAQ")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("faq.close".localized) {
                        dismiss()
                    }
                }
            }
        }
    }
}

struct FAQItem {
    let question: String
    let answer: String
}

struct FAQCard: View {
    let item: FAQItem
    let isExpanded: Bool
    let index: Int
    let onToggle: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Question
            Button(action: onToggle) {
                HStack {
                    Text(item.question)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.primary)
                        .multilineTextAlignment(.leading)
                    
                    Spacer()
                    
                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.blue)
                }
                .padding()
            }
            .buttonStyle(PlainButtonStyle())
            
            // Réponse (expandable)
            if isExpanded {
                Divider()
                
                Text(item.answer)
                    .font(.system(size: 15))
                    .foregroundColor(.secondary)
                    .padding()
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
        .animation(.easeInOut(duration: 0.2), value: isExpanded)
    }
}

#Preview {
    FAQView()
}

