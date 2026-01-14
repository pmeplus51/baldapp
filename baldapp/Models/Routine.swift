//
//  Routine.swift
//  baldapp
//
//  Created by Théophile toulemonde on 27/12/2025.
//

import Foundation

struct Routine: Codable {
    let steps: [RoutineStep]
    let resultsTimeline: String // Description de la timeline de résultats
}

struct RoutineStep: Codable, Identifiable {
    let id: UUID
    let number: Int
    let title: String
    let description: String
    let color: StepColor
    let icon: String
    
    init(id: UUID = UUID(), number: Int, title: String, description: String, color: StepColor, icon: String) {
        self.id = id
        self.number = number
        self.title = title
        self.description = description
        self.color = color
        self.icon = icon
    }
    
    enum CodingKeys: String, CodingKey {
        case id, number, title, description, color, icon
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decodeIfPresent(UUID.self, forKey: .id) ?? UUID()
        number = try container.decode(Int.self, forKey: .number)
        title = try container.decode(String.self, forKey: .title)
        description = try container.decode(String.self, forKey: .description)
        color = try container.decode(StepColor.self, forKey: .color)
        icon = try container.decode(String.self, forKey: .icon)
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(number, forKey: .number)
        try container.encode(title, forKey: .title)
        try container.encode(description, forKey: .description)
        try container.encode(color, forKey: .color)
        try container.encode(icon, forKey: .icon)
    }
}

enum StepColor: String, Codable {
    case blue = "blue"
    case green = "green"
    case orange = "orange"
    case purple = "purple"
}

