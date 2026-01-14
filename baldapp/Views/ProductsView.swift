//
//  ProductsView.swift
//  baldapp
//
//  Created by Théophile toulemonde on 27/12/2025.
//

import SwiftUI

struct ProductsView: View {
    @StateObject private var networkService = NetworkService.shared
    @State private var allProducts: [Product] = []
    @State private var isLoading = false
    @State private var searchText = ""
    @State private var selectedCategory: ProductCategory? = nil
    @State private var selectedProductForSchedule: Product? = nil
    @State private var showAddToSchedule = false
    
    var filteredProducts: [Product] {
        var products = allProducts
        
        // Filtre par recherche
        if !searchText.isEmpty {
            products = products.filter { product in
                product.name.localizedCaseInsensitiveContains(searchText) ||
                product.description.localizedCaseInsensitiveContains(searchText) ||
                product.category.rawValue.localizedCaseInsensitiveContains(searchText)
            }
        }
        
        // Filtre par catégorie
        if let category = selectedCategory {
            products = products.filter { $0.category == category }
        }
        
        return products
    }
    
    var productsByCategory: [ProductCategory: [Product]] {
        Dictionary(grouping: filteredProducts) { $0.category }
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Barre de recherche
                    HStack {
                        HStack {
                            Image(systemName: "magnifyingglass")
                                .foregroundColor(.gray)
                            TextField("products.search.placeholder".localized, text: $searchText)
                        }
                        .padding()
                        .background(Color(.systemGray6))
                        .cornerRadius(12)
                        
                        Button(action: {}) {
                            Image(systemName: "slider.horizontal.3")
                                .foregroundColor(.blue)
                                .padding()
                                .background(Color(.systemGray6))
                                .cornerRadius(12)
                        }
                    }
                    .padding(.horizontal)
                    
                    // Catégories (filtres horizontaux)
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            // Tous
                            CategoryChip(
                                title: "products.categories.all".localized,
                                icon: "square.grid.2x2",
                                isSelected: selectedCategory == nil,
                                color: .gray
                            ) {
                                selectedCategory = nil
                            }
                            
                            ForEach(ProductCategory.allCases, id: \.self) { category in
                                CategoryChip(
                                    title: category.localizedName,
                                    icon: category.icon,
                                    isSelected: selectedCategory == category,
                                    color: category.color
                                ) {
                                    selectedCategory = selectedCategory == category ? nil : category
                                }
                            }
                        }
                        .padding(.horizontal)
                    }
                    .padding(.vertical, 8)
                    
                    // Section Camouflage en avant (affichée une seule fois)
                    if selectedCategory == nil || selectedCategory == .camouflage {
                        if let camouflageProducts = productsByCategory[.camouflage], !camouflageProducts.isEmpty {
                            // Supprimer les doublons basés sur le nom du produit
                            var seenNames = Set<String>()
                            let uniqueCamouflageProducts = camouflageProducts.filter { product in
                                if seenNames.contains(product.name) {
                                    return false
                                } else {
                                    seenNames.insert(product.name)
                                    return true
                                }
                            }
                            ProductSectionView(
                                title: "products.camouflage.title".localized,
                                subtitle: "products.camouflage.subtitle".localized,
                                products: uniqueCamouflageProducts,
                                isHighlighted: true,
                                onProductSelected: { product in
                                    selectedProductForSchedule = product
                                    showAddToSchedule = true
                                }
                            )
                        }
                    }
                    
                    // Section Repousse
                    if selectedCategory == nil || selectedCategory == .repousse {
                        if let repousseProducts = productsByCategory[.repousse], !repousseProducts.isEmpty {
                            ProductSectionView(
                                title: "products.repousse.title".localized,
                                subtitle: "products.repousse.subtitle".localized,
                                products: repousseProducts,
                                isHighlighted: false,
                                onProductSelected: { product in
                                    selectedProductForSchedule = product
                                    showAddToSchedule = true
                                }
                            )
                        }
                    }
                    
                    // Section Sélection personnalisée (si pas de filtre) - exclure les produits de camouflage
                    if selectedCategory == nil && !allProducts.isEmpty {
                        let recommendedProducts = allProducts.filter { $0.badge == .recommended && $0.category != .camouflage }
                        if !recommendedProducts.isEmpty {
                            VStack(alignment: .leading, spacing: 12) {
                                HStack {
                                    Circle()
                                        .fill(Color.blue.opacity(0.2))
                                        .frame(width: 40, height: 40)
                                        .overlay(
                                            Image(systemName: "star.fill")
                                                .foregroundColor(.blue)
                                        )
                                    
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text("products.personalized.title".localized)
                                            .font(.system(size: 18, weight: .bold))
                                        
                                        Text("products.personalized.desc".localized)
                                            .font(.system(size: 14))
                                            .foregroundColor(.secondary)
                                    }
                                }
                                .padding(.horizontal)
                                
                                // Grille de produits recommandés (sans camouflage)
                                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
                                    ForEach(recommendedProducts.prefix(4)) { product in
                                        ProductCard(product: product) {
                                            selectedProductForSchedule = product
                                            showAddToSchedule = true
                                        }
                                    }
                                }
                                .padding(.horizontal)
                            }
                            .padding(.vertical)
                        }
                    }
                    
                    // Autres catégories
                    if selectedCategory == nil {
                        // Soins
                        if let soinsProducts = productsByCategory[.soins], !soinsProducts.isEmpty {
                            ProductSectionView(
                                title: "products.section.soins".localized,
                                subtitle: "products.soins.subtitle".localized,
                                products: soinsProducts,
                                isHighlighted: false,
                                onProductSelected: { product in
                                    selectedProductForSchedule = product
                                    showAddToSchedule = true
                                }
                            )
                        }
                        
                        // Compléments
                        if let complementsProducts = productsByCategory[.complements], !complementsProducts.isEmpty {
                            ProductSectionView(
                                title: "products.section.complements".localized,
                                subtitle: "products.complements.subtitle".localized,
                                products: complementsProducts,
                                isHighlighted: false,
                                onProductSelected: { product in
                                    selectedProductForSchedule = product
                                    showAddToSchedule = true
                                }
                            )
                        }
                    } else {
                        // Affichage par catégorie sélectionnée (uniquement pour Soins et Compléments)
                        // Camouflage et Repousse sont déjà gérés dans leurs sections respectives ci-dessus
                        if let category = selectedCategory, (category == .soins || category == .complements) {
                            if !filteredProducts.isEmpty {
                                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
                                    ForEach(filteredProducts) { product in
                                        ProductCard(product: product) {
                                            selectedProductForSchedule = product
                                            showAddToSchedule = true
                                        }
                                    }
                                }
                                .padding(.horizontal)
                            }
                        }
                    }
                    
                    if isLoading {
                        ProgressView()
                            .padding()
                    }
                }
                .padding(.bottom)
            }
            .navigationTitle("products.title".localized)
            .sheet(isPresented: $showAddToSchedule) {
                if let product = selectedProductForSchedule {
                    AddCareItemView(product: product)
                }
            }
            .onAppear {
                loadProducts()
            }
        }
    }
    
    private func loadProducts() {
        isLoading = true
        Task {
            do {
                let fetchedProducts = try await networkService.getRecommendedProducts()
                await MainActor.run {
                    allProducts = fetchedProducts
                    isLoading = false
                }
            } catch {
                // En cas d'erreur, utiliser des produits de démo
                await MainActor.run {
                    allProducts = demoProducts
                    isLoading = false
                }
            }
        }
    }
    
    private var demoProducts: [Product] {
        [
            // PRODUITS DE CAMOUFLAGE
            Product(
                name: "product.fibres.name".localized,
                description: "product.fibres.desc".localized,
                rating: 4.8,
                reviewCount: 3891,
                estimatedGain: nil,
                price: 29.99,
                badge: .popular,
                category: .camouflage
            ),
            Product(
                name: "product.poudre.name".localized,
                description: "product.poudre.desc".localized,
                rating: 4.9,
                reviewCount: 5234,
                estimatedGain: nil,
                price: 24.99,
                badge: .bestseller,
                category: .camouflage
            ),
            
            // PRODUITS REPOUSSE
            Product(
                name: "product.spray.name".localized,
                description: "product.spray.desc".localized,
                rating: 4.6,
                reviewCount: 3421,
                estimatedGain: 15,
                price: 29.99,
                badge: .bestseller,
                category: .repousse
            ),
            Product(
                name: "product.batana.name".localized,
                description: "product.batana.desc".localized,
                rating: 4.8,
                reviewCount: 2847,
                estimatedGain: 18,
                price: 34.99,
                badge: .recommended,
                category: .repousse
            ),
            
            // SOINS & SHAMPOINGS
            Product(
                name: "product.shampooing.name".localized,
                description: "product.shampooing.desc".localized,
                rating: 4.7,
                reviewCount: 1923,
                estimatedGain: 12,
                price: 22.99,
                badge: .popular,
                category: .soins
            ),
            Product(
                name: "product.serum.name".localized,
                description: "product.serum.desc".localized,
                rating: 4.9,
                reviewCount: 987,
                estimatedGain: 10,
                price: 39.99,
                badge: .premium,
                category: .soins
            ),
            Product(
                name: "product.huile.name".localized,
                description: "product.huile.desc".localized,
                rating: 4.6,
                reviewCount: 2156,
                estimatedGain: 14,
                price: 27.99,
                badge: .bestseller,
                category: .soins
            ),
            Product(
                name: "product.dermaroller.name".localized,
                description: "product.dermaroller.desc".localized,
                rating: 4.5,
                reviewCount: 1564,
                estimatedGain: 8,
                price: 24.99,
                badge: .nouveau,
                category: .soins
            ),
            
            // COMPLÉMENTS ALIMENTAIRES
            Product(
                name: "product.complexe.name".localized,
                description: "product.complexe.desc".localized,
                rating: 4.7,
                reviewCount: 1876,
                estimatedGain: 16,
                price: 32.99,
                badge: .recommended,
                category: .complements
            )
        ]
    }
}

struct CategoryChip: View {
    let title: String
    let icon: String
    let isSelected: Bool
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 12))
                Text(title)
                    .font(.system(size: 14, weight: .semibold))
            }
            .foregroundColor(isSelected ? .white : .primary)
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(
                isSelected
                ? AnyView(
                    LinearGradient(
                        gradient: Gradient(colors: [color, color.opacity(0.8)]),
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                : AnyView(Color(.systemGray6))
            )
            .cornerRadius(20)
        }
    }
}

struct ProductSectionView: View {
    let title: String
    let subtitle: String
    let products: [Product]
    let isHighlighted: Bool
    let onProductSelected: (Product) -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 22, weight: .bold))
                
                Text(subtitle)
                    .font(.system(size: 14))
                    .foregroundColor(.secondary)
            }
            .padding(.horizontal)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 16) {
                    ForEach(products) { product in
                        ProductCard(product: product) {
                            onProductSelected(product)
                        }
                        .frame(width: 180)
                    }
                }
                .padding(.horizontal)
            }
        }
        .padding(.vertical, isHighlighted ? 8 : 0)
        .background(isHighlighted ? Color.orange.opacity(0.05) : Color.clear)
    }
}

#Preview {
    ProductsView()
}
