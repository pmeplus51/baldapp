//
//  Product.swift
//  baldapp
//
//  Created by Théophile toulemonde on 27/12/2025.
//

import Foundation
import SwiftUI

struct Product: Codable, Identifiable {
    let id: UUID
    let name: String
    let description: String
    let imageUrl: String?
    let rating: Double
    let reviewCount: Int
    let estimatedGain: Double? // Pourcentage de densité (optionnel pour produits de camouflage)
    let price: Double
    let currency: String
    let badge: ProductBadge?
    let category: ProductCategory
    
    init(id: UUID = UUID(), name: String, description: String, imageUrl: String? = nil, rating: Double, reviewCount: Int, estimatedGain: Double? = nil, price: Double, currency: String = "€", badge: ProductBadge? = nil, category: ProductCategory) {
        self.id = id
        self.name = name
        self.description = description
        self.imageUrl = imageUrl
        self.rating = rating
        self.reviewCount = reviewCount
        self.estimatedGain = estimatedGain
        self.price = price
        self.currency = currency
        self.badge = badge
        self.category = category
    }
    
    enum CodingKeys: String, CodingKey {
        case id, name, description, imageUrl, rating, reviewCount, estimatedGain, price, currency, badge, category
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decodeIfPresent(UUID.self, forKey: .id) ?? UUID()
        name = try container.decode(String.self, forKey: .name)
        description = try container.decode(String.self, forKey: .description)
        imageUrl = try container.decodeIfPresent(String.self, forKey: .imageUrl)
        rating = try container.decode(Double.self, forKey: .rating)
        reviewCount = try container.decode(Int.self, forKey: .reviewCount)
        estimatedGain = try container.decodeIfPresent(Double.self, forKey: .estimatedGain)
        price = try container.decode(Double.self, forKey: .price)
        currency = try container.decodeIfPresent(String.self, forKey: .currency) ?? "€"
        badge = try container.decodeIfPresent(ProductBadge.self, forKey: .badge)
        category = try container.decode(ProductCategory.self, forKey: .category)
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(name, forKey: .name)
        try container.encode(description, forKey: .description)
        try container.encodeIfPresent(imageUrl, forKey: .imageUrl)
        try container.encode(rating, forKey: .rating)
        try container.encode(reviewCount, forKey: .reviewCount)
        try container.encodeIfPresent(estimatedGain, forKey: .estimatedGain)
        try container.encode(price, forKey: .price)
        try container.encode(currency, forKey: .currency)
        try container.encodeIfPresent(badge, forKey: .badge)
        try container.encode(category, forKey: .category)
    }
}

enum ProductCategory: String, Codable, CaseIterable {
    case repousse = "Repousse"
    case camouflage = "Camouflage"
    case soins = "Soins"
    case complements = "Compléments"
    
    var localizedName: String {
        switch self {
        case .repousse:
            return "products.categories.repousse".localized
        case .camouflage:
            return "products.categories.camouflage".localized
        case .soins:
            return "products.categories.soins".localized
        case .complements:
            return "products.categories.complements".localized
        }
    }
    
    var icon: String {
        switch self {
        case .repousse:
            return "arrow.up.circle.fill"
        case .camouflage:
            return "eye.fill"
        case .soins:
            return "drop.fill"
        case .complements:
            return "pills.fill"
        }
    }
    
    var color: Color {
        switch self {
        case .repousse:
            return .green
        case .camouflage:
            return .orange
        case .soins:
            return .blue
        case .complements:
            return .purple
        }
    }
}

enum ProductBadge: String, Codable {
    case recommended = "Recommandé"
    case popular = "Populaire"
    case premium = "Premium"
    case natural = "Naturel"
    case bestseller = "Best seller"
    case nouveau = "Nouveau"
    
    var localizedName: String {
        switch self {
        case .recommended:
            return "product.badge.recommended".localized
        case .popular:
            return "product.badge.popular".localized
        case .premium:
            return "product.badge.premium".localized
        case .natural:
            return "product.badge.natural".localized
        case .bestseller:
            return "product.badge.bestseller".localized
        case .nouveau:
            return "product.badge.nouveau".localized
        }
    }
}

