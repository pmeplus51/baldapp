//
//  Diagnostic.swift
//  baldapp
//
//  Created by Théophile toulemonde on 27/12/2025.
//

import Foundation

struct Diagnostic: Codable, Identifiable {
    let id = UUID()
    let stage: String // Ex: "2-3"
    let frontalRecession: Double // Pourcentage
    let vertexDensity: Double // Pourcentage
    let globalDensity: Double // Pourcentage
    let phase: String // "preventive", "moderate", "advanced"
    let frontalRecessionDescription: String
    let vertexDensityDescription: String
    let globalDensityDescription: String
    
    enum CodingKeys: String, CodingKey {
        case stage
        case frontalRecession
        case vertexDensity
        case globalDensity
        case phase
        case frontalRecessionDescription
        case vertexDensityDescription
        case globalDensityDescription
    }
}

