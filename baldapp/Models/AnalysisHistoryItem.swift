//
//  AnalysisHistoryItem.swift
//  baldapp
//
//  Created by Théophile toulemonde on 27/12/2025.
//

import Foundation
import UIKit

struct AnalysisHistoryItem: Codable, Identifiable {
    let id: UUID
    let date: Date
    let result: AnalysisResult
    let imageDataList: [Data] // Photos uploadées converties en Data
    
    init(id: UUID = UUID(), date: Date = Date(), result: AnalysisResult, images: [UIImage]) {
        self.id = id
        self.date = date
        self.result = result
        // Convertir les images en Data
        self.imageDataList = images.compactMap { image in
            image.jpegData(compressionQuality: 0.7)
        }
    }
    
    var images: [UIImage] {
        imageDataList.compactMap { UIImage(data: $0) }
    }
    
    var dateFormatted: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        formatter.locale = Locale.current
        return formatter.string(from: date)
    }
    
    var timeFormatted: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        return formatter.string(from: date)
    }
    
    var globalScore: Int {
        // Calculer le score global comme dans DiagnosticView
        let frontalValue = extractPercentage(from: result.diagnostic.frontalRecessionDescription) ?? 50
        let vertexValue = extractPercentage(from: result.diagnostic.vertexDensityDescription) ?? 50
        let globalValue = extractPercentage(from: result.diagnostic.globalDensityDescription) ?? 50
        
        let frontalScore = max(0, 100 - frontalValue)
        let vertexScore = vertexValue
        let globalScoreValue = globalValue
        
        return Int((frontalScore + vertexScore + globalScoreValue) / 3)
    }
    
    private func extractPercentage(from description: String) -> Int? {
        let patterns = [
            "([0-9]+)\\s*%",
            "([0-9]+)\\s*pourcent"
        ]
        
        for pattern in patterns {
            if let regex = try? NSRegularExpression(pattern: pattern, options: .caseInsensitive) {
                let range = NSRange(description.startIndex..., in: description)
                if let match = regex.firstMatch(in: description, options: [], range: range) {
                    if let percentRange = Range(match.range(at: 1), in: description) {
                        return Int(description[percentRange])
                    }
                }
            }
        }
        
        let lowerDescription = description.lowercased()
        if lowerDescription.contains("aucun") || lowerDescription.contains("excellent") {
            return 90
        } else if lowerDescription.contains("léger") || lowerDescription.contains("bon") {
            return 75
        } else if lowerDescription.contains("modéré") || lowerDescription.contains("moyen") {
            return 50
        } else if lowerDescription.contains("avancé") || lowerDescription.contains("faible") {
            return 30
        }
        
        return 50
    }
}

