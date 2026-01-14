//
//  DiagnosticCard.swift
//  baldapp
//
//  Created by Théophile toulemonde on 27/12/2025.
//

import SwiftUI

struct DiagnosticCard: View {
    let title: String
    let description: String
    let value: String
    let valueColor: Color
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.primary)
                
                Text(description)
                    .font(.system(size: 12))
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            Text(value)
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(valueColor)
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.05), radius: 4, x: 0, y: 2)
    }
}

#Preview {
    DiagnosticCard(
        title: "Stade de calvitie",
        description: "Recul léger à modéré",
        value: "Stade 2-3",
        valueColor: .blue
    )
    .padding()
}






