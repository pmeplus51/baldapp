//
//  TimelineStepView.swift
//  baldapp
//
//  Created by Théophile toulemonde on 27/12/2025.
//

import SwiftUI

struct TimelineStepView: View {
    let step: RoutineStep
    let isLast: Bool
    
    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            // Timeline connector
            VStack(spacing: 0) {
                Circle()
                    .fill(stepColor)
                    .frame(width: 40, height: 40)
                    .overlay(
                        Text("\(step.number)")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(.white)
                    )
                
                if !isLast {
                    Rectangle()
                        .fill(Color.gray.opacity(0.3))
                        .frame(width: 2, height: 80)
                }
            }
            .frame(width: 40)
            
            // Step content
            VStack(alignment: .leading, spacing: 8) {
                Text(step.title)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.primary)
                
                Text(step.description)
                    .font(.system(size: 14))
                    .foregroundColor(.secondary)
            }
            
            Spacer()
        }
        .padding(.vertical, 8)
    }
    
    private var stepColor: Color {
        switch step.color {
        case .blue:
            return .blue
        case .green:
            return .green
        case .orange:
            return .orange
        case .purple:
            return Color(red: 0.6, green: 0.3, blue: 0.9)
        }
    }
}

#Preview {
    VStack {
        TimelineStepView(
            step: RoutineStep(
                number: 1,
                title: "Commander les produits recommandés",
                description: "Commence ta routine avec les bons produits",
                color: .blue,
                icon: "bag.fill"
            ),
            isLast: false
        )
        
        TimelineStepView(
            step: RoutineStep(
                number: 2,
                title: "Commencer la routine quotidienne",
                description: "Applique tes produits matin et soir",
                color: .green,
                icon: "checkmark.circle.fill"
            ),
            isLast: true
        )
    }
    .padding()
}






