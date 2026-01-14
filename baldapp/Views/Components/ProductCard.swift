//
//  ProductCard.swift
//  baldapp
//
//  Created by Théophile toulemonde on 27/12/2025.
//

import SwiftUI

struct ProductCard: View {
    let product: Product
    var onAddToSchedule: (() -> Void)? = nil
    
    private let shopURL = "https://www.baldappshop.com"
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Badge
            if let badge = product.badge {
                HStack {
                    Text(badge.localizedName)
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(badgeColor(badge))
                        .cornerRadius(8)
                    Spacer()
                }
            }
            
            // Image du produit
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.gray.opacity(0.2))
                .frame(height: 120)
                .overlay(
                    Group {
                        if let imageName = imageName(for: product.name), UIImage(named: imageName) != nil {
                            Image(imageName)
                                .resizable()
                                .scaledToFill()
                                .frame(height: 120)
                                .clipped()
                        } else {
                            Image(systemName: "photo")
                                .foregroundColor(.gray)
                                .font(.system(size: 40))
                        }
                    }
                )
                .cornerRadius(12)
            
            // Product info
            VStack(alignment: .leading, spacing: 8) {
                Text(product.name)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.primary)
                
                Text(product.description)
                    .font(.system(size: 12))
                    .foregroundColor(.secondary)
                
                // Rating
                HStack(spacing: 4) {
                    Image(systemName: "star.fill")
                        .foregroundColor(.yellow)
                        .font(.system(size: 12))
                    Text(String(format: "%.1f", product.rating))
                        .font(.system(size: 12, weight: .medium))
                    Text("(\(product.reviewCount))")
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                }
                
                // Info camouflage uniquement (pas de métriques de densité)
                if product.category == .camouflage {
                    HStack(spacing: 4) {
                        Image(systemName: "eye.fill")
                            .foregroundColor(.orange)
                            .font(.system(size: 14))
                        Text("products.camouflage.instant".localized)
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(.orange)
                    }
                }
                
                // Bouton Acheter maintenant
                Button(action: {
                    if let url = URL(string: shopURL) {
                        UIApplication.shared.open(url)
                    }
                }) {
                    HStack(spacing: 8) {
                        Image(systemName: "cart.fill")
                            .font(.system(size: 16, weight: .semibold))
                        Text("products.buy.now".localized)
                            .font(.system(size: 16, weight: .semibold))
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(
                        LinearGradient(
                            gradient: Gradient(colors: [Color(red: 0.6, green: 0.3, blue: 0.9), Color(red: 0.9, green: 0.4, blue: 0.6)]),
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .cornerRadius(14)
                    .shadow(color: Color(red: 0.6, green: 0.3, blue: 0.9).opacity(0.3), radius: 8, x: 0, y: 4)
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.1), radius: 8, x: 0, y: 2)
    }
    
    private func badgeColor(_ badge: ProductBadge) -> Color {
        switch badge {
        case .recommended:
            return .blue
        case .popular:
            return Color(red: 0.6, green: 0.3, blue: 0.9)
        case .premium:
            return .orange
        case .natural:
            return .green
        case .bestseller:
            return .pink
        case .nouveau:
            return .green
        }
    }
    
    // Fonction helper pour mapper le nom du produit (localisé) au nom de l'image dans Assets.xcassets (français)
    private func imageName(for productName: String) -> String? {
        // Noms français originaux (ceux qui correspondent aux images dans Assets.xcassets)
        let frenchNames: [String] = [
            "Fibres Capillaires Densifiantes – Camouflage Instantané des Zones Clairsemées",
            "Poudre Capillaire Camouflage – Densité Instantanée & Effet Naturel",
            "Spray Croissance Capillaire – Stimulation & Réparation du Cuir Chevelu 1",
            "Huile de Batana – Croissance & Fortification des Cheveux (50ml)",
            "Shampooing Anti-Chute Caféine & Gingembre – Stimulation & Densité",
            "Sérum Cuir Chevelu Équilibrant – Soin Quotidien & Vitalité Capillaire",
            "Huile Capillaire Fortifiante – Croissance, Densité & Nutrition Profonde",
            "dermaroller",
            "Complexe Naturel Anti-DHT – Soutien Capillaire & Densité"
        ]
        
        // Noms anglais correspondants (dans le même ordre)
        let englishNames: [String] = [
            "Densifying Hair Fibers – Instant Camouflage for Thinning Areas",
            "Hair Powder Camouflage – Instant Density & Natural Effect",
            "Hair Growth Spray – Stimulation & Scalp Repair",
            "Batana Oil – Growth & Hair Strengthening (50ml)",
            "Anti-Hair Loss Shampoo Caffeine & Ginger – Stimulation & Density",
            "Balancing Scalp Serum – Daily Care & Hair Vitality",
            "Strengthening Hair Oil – Growth, Density & Deep Nutrition",
            "Dermaroller",
            "Natural Anti-DHT Complex – Hair Support & Density"
        ]
        
        // Créer un mapping combiné (français -> français, anglais -> français)
        var imageNameMap: [String: String] = [:]
        for (index, frenchName) in frenchNames.enumerated() {
            imageNameMap[frenchName] = frenchName
            if index < englishNames.count {
                imageNameMap[englishNames[index]] = frenchName
            }
        }
        
        // Si le nom correspond à une entrée du mapping, utiliser le nom français de l'image
        if let mappedName = imageNameMap[productName] {
            if UIImage(named: mappedName) != nil {
                return mappedName
            }
        }
        
        // Sinon, essayer directement avec le nom fourni (pour compatibilité)
        if UIImage(named: productName) != nil {
            return productName
        }
        
        return nil
    }
}

#Preview {
    ProductCard(product: Product(
        name: "Poudre Capillaire Camouflage – Densité Instantanée & Effet Naturel",
        description: "Masque instantané les zones clairsemées avec un effet naturel",
        rating: 4.9,
        reviewCount: 5234,
        estimatedGain: nil,
        price: 24.99,
        badge: .bestseller,
        category: .camouflage
    ))
    .padding()
}

