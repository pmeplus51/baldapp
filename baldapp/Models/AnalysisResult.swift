//
//  AnalysisResult.swift
//  baldapp
//
//  Created by Théophile toulemonde on 27/12/2025.
//

import Foundation

struct AnalysisResult: Codable {
    let diagnostic: Diagnostic
    let products: [Product]
    let routine: Routine
    let scientificNotes: ScientificNotes?
    let warningMessage: String? // Message pour consulter un dermatologue
    
    init(diagnostic: Diagnostic, products: [Product], routine: Routine, scientificNotes: ScientificNotes? = nil, warningMessage: String? = nil) {
        self.diagnostic = diagnostic
        self.products = products
        self.routine = routine
        self.scientificNotes = scientificNotes
        self.warningMessage = warningMessage
    }
    
    enum CodingKeys: String, CodingKey {
        case diagnostic, products, routine, scientificNotes, warningMessage
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        diagnostic = try container.decode(Diagnostic.self, forKey: .diagnostic)
        products = try container.decode([Product].self, forKey: .products)
        routine = try container.decode(Routine.self, forKey: .routine)
        scientificNotes = try container.decodeIfPresent(ScientificNotes.self, forKey: .scientificNotes)
        warningMessage = try container.decodeIfPresent(String.self, forKey: .warningMessage)
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(diagnostic, forKey: .diagnostic)
        try container.encode(products, forKey: .products)
        try container.encode(routine, forKey: .routine)
        try container.encodeIfPresent(scientificNotes, forKey: .scientificNotes)
        try container.encodeIfPresent(warningMessage, forKey: .warningMessage)
    }
}

