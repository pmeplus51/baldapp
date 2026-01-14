//
//  AnalysisHistoryService.swift
//  baldapp
//
//  Created by Théophile toulemonde on 27/12/2025.
//

import Foundation
import UIKit
import Combine

class AnalysisHistoryService: ObservableObject {
    static let shared = AnalysisHistoryService()
    
    @Published var historyItems: [AnalysisHistoryItem] = []
    
    private let historyKey = "analysisHistory"
    
    init() {
        loadHistory()
    }
    
    func addAnalysis(_ result: AnalysisResult, images: [UIImage]) {
        let newItem = AnalysisHistoryItem(result: result, images: images)
        historyItems.insert(newItem, at: 0) // Ajouter au début (plus récent en premier)
        saveHistory()
    }
    
    func deleteAnalysis(_ item: AnalysisHistoryItem) {
        historyItems.removeAll { $0.id == item.id }
        saveHistory()
    }
    
    func clearHistory() {
        historyItems.removeAll()
        saveHistory()
    }
    
    private func saveHistory() {
        if let encoded = try? JSONEncoder().encode(historyItems) {
            UserDefaults.standard.set(encoded, forKey: historyKey)
        }
    }
    
    private func loadHistory() {
        if let data = UserDefaults.standard.data(forKey: historyKey),
           let decoded = try? JSONDecoder().decode([AnalysisHistoryItem].self, from: data) {
            historyItems = decoded
        }
    }
}


