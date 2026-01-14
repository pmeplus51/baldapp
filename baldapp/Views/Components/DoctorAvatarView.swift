//
//  DoctorAvatarView.swift
//  baldapp
//
//  Created by Théophile toulemonde on 27/12/2025.
//

import SwiftUI

struct DoctorAvatarView: View {
    var body: some View {
        ZStack {
            // Blouse de médecin
            RoundedRectangle(cornerRadius: 25)
                .fill(Color.white)
                .frame(width: 130, height: 170)
                .offset(y: 20)
            
            // Tête chauve (ovale)
            Ellipse()
                .fill(
                    LinearGradient(
                        gradient: Gradient(colors: [
                            Color(red: 0.92, green: 0.82, blue: 0.72),
                            Color(red: 0.88, green: 0.78, blue: 0.68)
                        ]),
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(width: 110, height: 95)
                .offset(y: -45)
            
            // Cou
            RoundedRectangle(cornerRadius: 5)
                .fill(
                    LinearGradient(
                        gradient: Gradient(colors: [
                            Color(red: 0.92, green: 0.82, blue: 0.72),
                            Color(red: 0.88, green: 0.78, blue: 0.68)
                        ]),
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(width: 40, height: 28)
                .offset(y: -2)
            
            // Col V de la blouse
            Path { path in
                path.move(to: CGPoint(x: 0, y: 0))
                path.addLine(to: CGPoint(x: 16, y: 10))
                path.addLine(to: CGPoint(x: 32, y: 0))
                path.addLine(to: CGPoint(x: 32, y: 10))
                path.addLine(to: CGPoint(x: 0, y: 10))
                path.closeSubpath()
            }
            .fill(Color.white)
            .frame(width: 32, height: 10)
            .offset(y: 8)
            
            // Yeux
            HStack(spacing: 24) {
                Circle()
                    .fill(Color.black)
                    .frame(width: 8, height: 8)
                Circle()
                    .fill(Color.black)
                    .frame(width: 8, height: 8)
            }
            .offset(y: -28)
            
            // Sourcils
            HStack(spacing: 24) {
                Capsule()
                    .fill(Color(red: 0.2, green: 0.15, blue: 0.1))
                    .frame(width: 18, height: 3)
                Capsule()
                    .fill(Color(red: 0.2, green: 0.15, blue: 0.1))
                    .frame(width: 18, height: 3)
            }
            .offset(y: -38)
            
            // Nez
            Ellipse()
                .fill(Color(red: 0.85, green: 0.75, blue: 0.65).opacity(0.2))
                .frame(width: 10, height: 6)
                .offset(y: -18)
            
            // Bouche (sourire)
            Path { path in
                path.move(to: CGPoint(x: -8, y: 0))
                path.addQuadCurve(
                    to: CGPoint(x: 8, y: 0),
                    control: CGPoint(x: 0, y: 4)
                )
            }
            .stroke(Color(red: 0.3, green: 0.25, blue: 0.2), lineWidth: 2)
            .frame(width: 16, height: 8)
            .offset(y: -6)
            
            // Badge médical
            ZStack {
                Circle()
                    .fill(Color(red: 0.2, green: 0.6, blue: 0.9))
                    .frame(width: 24, height: 24)
                Image(systemName: "cross.case.fill")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(.white)
            }
            .offset(x: -42, y: 42)
        }
        .frame(width: 160, height: 220)
    }
}

#Preview {
    ZStack {
        Color.gray.opacity(0.1)
        DoctorAvatarView()
    }
    .padding()
}
