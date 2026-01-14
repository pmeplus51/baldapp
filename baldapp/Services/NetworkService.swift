//
//  NetworkService.swift
//  baldapp
//
//  Created by Théophile toulemonde on 27/12/2025.
//

import Foundation
import UIKit

class NetworkService: ObservableObject {
    static let shared = NetworkService()
    
    // URL du webhook n8n pour l'analyse
    private let webhookURL = "https://pmeplus.app.n8n.cloud/webhook/a7d3cc21-b850-41ad-a46b-2fa22e1db2b7"
    
    private init() {}
    
    // Analyse d'une ou plusieurs images via API n8n (format binaire)
    func analyzeImages(_ images: [UIImage]) async throws -> AnalysisResult {
        guard !images.isEmpty && images.count <= 2 else {
            throw NetworkError.invalidImage
        }
        
        guard let url = URL(string: webhookURL) else {
            throw NetworkError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        
        // Créer le body multipart/form-data pour envoyer les images en binaire
        let boundary = UUID().uuidString
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
        
        var body = Data()
        
        // Ajouter chaque image au body avec le nom "data"
        for image in images {
            guard let imageData = image.jpegData(compressionQuality: 0.8) else {
                continue
            }
            
            // Boundary de début
            body.append("--\(boundary)\r\n".data(using: .utf8)!)
            
            // En-têtes pour chaque image - nom du fichier binaire = "data"
            body.append("Content-Disposition: form-data; name=\"data\"; filename=\"data.jpg\"\r\n".data(using: .utf8)!)
            body.append("Content-Type: image/jpeg\r\n\r\n".data(using: .utf8)!)
            
            // Données binaires de l'image
            body.append(imageData)
            
            body.append("\r\n".data(using: .utf8)!)
        }
        
        // Boundary de fin
        body.append("--\(boundary)--\r\n".data(using: .utf8)!)
        
        request.httpBody = body
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw NetworkError.serverError
        }
        
        guard httpResponse.statusCode == 200 else {
            print("Erreur serveur: Status code \(httpResponse.statusCode)")
            if let errorString = String(data: data, encoding: .utf8) {
                print("Réponse erreur: \(errorString)")
            }
            throw NetworkError.serverError
        }
        
        // Debug: Afficher la réponse brute
        if let jsonString = String(data: data, encoding: .utf8) {
            print("📥 Réponse brute reçue: \(jsonString.prefix(500))...")
        }
        
        // Parser la réponse JSON - peut être un tableau de tableaux [[{...}]] ou tableau [{...}] ou objet {...}
        guard let jsonObject = try? JSONSerialization.jsonObject(with: data) else {
            print("❌ Erreur: Impossible de parser la réponse JSON")
            if let jsonString = String(data: data, encoding: .utf8) {
                print("Réponse reçue: \(jsonString)")
            }
            throw NetworkError.decodingError
        }
        
        // Gérer le cas où la réponse est un tableau de tableaux [[{...}]]
        var json: [String: Any]?
        
        // Cas 1: Tableau de tableaux [[{...}]]
        if let doubleArray = jsonObject as? [[Any]] {
            // doubleArray.first est [{...}] (un tableau d'objets)
            if let firstArray = doubleArray.first,
               let firstItem = firstArray.first as? [String: Any] {
                json = firstItem
                print("✅ Réponse est un tableau de tableaux [[{...}]], extraction du premier objet")
            }
        }
        // Cas 2: Tableau simple [{...}]
        if json == nil, let jsonArray = jsonObject as? [[String: Any]], let firstItem = jsonArray.first {
            json = firstItem
            print("✅ Réponse est un tableau [{...}], utilisation du premier élément")
        }
        // Cas 3: Objet direct {...}
        if json == nil, let jsonDict = jsonObject as? [String: Any] {
            json = jsonDict
            print("✅ Réponse est un objet {...}")
        }
        
        guard let json = json else {
            print("❌ Erreur: Impossible d'extraire l'objet JSON")
            print("Type de jsonObject: \(type(of: jsonObject))")
            if let jsonString = String(data: data, encoding: .utf8) {
                print("Réponse complète: \(jsonString.prefix(500))...")
            }
            throw NetworkError.decodingError
        }
        
        // Debug: Afficher les clés disponibles
        print("🔑 Clés disponibles dans JSON: \(Array(json.keys))")
        
        // Extraire le texte depuis content[0].text
        var analysisText: String?
        
        // Chercher dans content[0].text (structure du node Analyze image)
        if let content = json["content"] as? [[String: Any]] {
            print("✅ Champ 'content' trouvé, type: array avec \(content.count) éléments")
            if let firstContent = content.first {
                print("✅ Premier élément de content: \(firstContent.keys)")
                if let text = firstContent["text"] as? String {
                    analysisText = text
                    print("✅ Texte extrait depuis content[0].text (\(text.count) caractères)")
                } else {
                    print("❌ 'text' non trouvé dans content[0], clés disponibles: \(firstContent.keys)")
                }
            }
        } else {
            print("❌ 'content' non trouvé ou n'est pas un array")
        }
        
        // Fallbacks
        if analysisText == nil {
            if let analysis = json["analysis"] as? [String: Any],
               let summary = analysis["summary"] as? String {
                analysisText = summary
                print("✅ Texte extrait depuis analysis.summary")
            } else if let text = json["text"] as? String {
                analysisText = text
                print("✅ Texte extrait depuis text")
            } else if let output = json["output"] as? String {
                analysisText = output
                print("✅ Texte extrait depuis output")
            }
        }
        
        guard let text = analysisText else {
            print("❌ Erreur: Texte d'analyse non trouvé dans la réponse")
            print("Structure JSON complète: \(json)")
            throw NetworkError.decodingError
        }
        
        print("✅ Texte d'analyse extrait avec succès (\(text.count) caractères): \(text.prefix(200))...")
        
        // Parser le texte pour extraire les informations structurées
        let parsedData = parseAnalysisText(text)
        
        return parsedData
    }
    
    // Parser le texte d'analyse pour extraire les informations structurées
    private func parseAnalysisText(_ text: String) -> AnalysisResult {
        // Remplacer les \n littéraux par de vrais retours à la ligne
        let normalizedText = text.replacingOccurrences(of: "\\n", with: "\n")
        
        // Extraire l'analyse visuelle AVANT de parser ligne par ligne
        var analysisText = ""
        if let analysisStartRange = normalizedText.range(of: "### Analyse visuelle") {
            // Trouver où commence le texte (après "### Analyse visuelle" et éventuellement ":")
            var textStart = analysisStartRange.upperBound
            let afterTitle = String(normalizedText[textStart...])
            
            // Chercher ":" dans les premières lignes (peut être sur la même ligne ou après un saut de ligne)
            if let colonRange = afterTitle.range(of: ":") {
                // Avancer après le ":"
                let colonOffset = afterTitle.distance(from: afterTitle.startIndex, to: colonRange.upperBound)
                textStart = normalizedText.index(textStart, offsetBy: colonOffset)
            }
            
            // Trouver où se termine l'analyse visuelle (au prochain "**")
            let remainingText = String(normalizedText[textStart...])
            if let metricsStartRange = remainingText.range(of: "**") {
                let metricsOffset = remainingText.distance(from: remainingText.startIndex, to: metricsStartRange.lowerBound)
                let analysisEnd = normalizedText.index(textStart, offsetBy: metricsOffset)
                analysisText = String(normalizedText[textStart..<analysisEnd])
                    .trimmingCharacters(in: .whitespacesAndNewlines)
                    .replacingOccurrences(of: "\n\n+", with: " ", options: .regularExpression)
                    .replacingOccurrences(of: "\n", with: " ")
                    .replacingOccurrences(of: "  +", with: " ", options: .regularExpression)
            } else if let recStartRange = remainingText.range(of: "### Recommandations") {
                // Si pas de "**", prendre jusqu'à "### Recommandations"
                let recOffset = remainingText.distance(from: remainingText.startIndex, to: recStartRange.lowerBound)
                let analysisEnd = normalizedText.index(textStart, offsetBy: recOffset)
                analysisText = String(normalizedText[textStart..<analysisEnd])
                    .trimmingCharacters(in: .whitespacesAndNewlines)
                    .replacingOccurrences(of: "\n\n+", with: " ", options: .regularExpression)
                    .replacingOccurrences(of: "\n", with: " ")
                    .replacingOccurrences(of: "  +", with: " ", options: .regularExpression)
            }
        }
        
        let lines = normalizedText.components(separatedBy: .newlines)
        var stage = "Non spécifié"
        var frontalRecession = "Non spécifié"
        var vertexDensity = "Non spécifié"
        var globalDensity = "Non spécifié"
        var recommendations = ""
        
        var currentSection = ""
        
        for line in lines {
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            
            // Identifier la section - détecter aussi les lignes avec **Label :**
            if trimmed.hasPrefix("### Analyse visuelle") || (trimmed.lowercased().contains("analyse visuelle") && trimmed.hasPrefix("###")) {
                // Déjà traité au-dessus, on ignore
                continue
            } else if trimmed.contains("**Stade") && trimmed.lowercased().contains("calvitie") && trimmed.contains(":**") {
                // Arrêter la section analysis si on rencontre les métriques
                if currentSection == "analysis" {
                    currentSection = ""
                }
                // Format: **Stade de la calvitie :** valeur
                if let value = extractValueAfterColon(trimmed) {
                    stage = value
                }
                continue
            } else if trimmed.contains("**Recul frontal") && trimmed.contains(":**") {
                // Arrêter la section analysis si on rencontre les métriques
                if currentSection == "analysis" {
                    currentSection = ""
                }
                // Format: **Recul frontal :** valeur
                if let value = extractValueAfterColon(trimmed) {
                    frontalRecession = value
                }
                continue
            } else if trimmed.contains("**Densité au vertex") && trimmed.contains(":**") {
                // Arrêter la section analysis si on rencontre les métriques
                if currentSection == "analysis" {
                    currentSection = ""
                }
                // Format: **Densité au vertex :** valeur
                if let value = extractValueAfterColon(trimmed) {
                    vertexDensity = value
                }
                continue
            } else if trimmed.contains("**Densité globale") && trimmed.contains(":**") {
                // Arrêter la section analysis si on rencontre les métriques
                if currentSection == "analysis" {
                    currentSection = ""
                }
                // Format: **Densité globale :** valeur
                if let value = extractValueAfterColon(trimmed) {
                    globalDensity = value
                }
                continue
            } else if trimmed.lowercased().contains("stade de la calvitie") || (trimmed.lowercased().contains("stade") && trimmed.lowercased().contains("calvitie")) {
                currentSection = "stage"
                continue
            } else if trimmed.lowercased().contains("recul frontal") {
                currentSection = "frontal"
                continue
            } else if trimmed.lowercased().contains("densité au vertex") {
                currentSection = "vertex"
                continue
            } else if trimmed.lowercased().contains("densité globale") {
                currentSection = "global"
                continue
            } else if trimmed.lowercased().contains("recommandation") {
                currentSection = "recommendations"
                continue
            }
            
            // Extraire les données selon la section
            switch currentSection {
            case "analysis":
                // Déjà traité au-dessus, on ne fait rien ici
                break
                
            case "stage":
                if !trimmed.isEmpty && !trimmed.hasPrefix("-") {
                    // Format: **Stade la calvitie :** valeur
                    if let value = extractValueAfterColon(trimmed) {
                        stage = value
                    } else {
                        let extracted = extractStageMetric(trimmed)
                        if extracted != "Non spécifié" {
                            stage = extracted
                        }
                    }
                }
                
            case "frontal":
                if !trimmed.isEmpty && !trimmed.hasPrefix("-") {
                    // Format: **Recul frontal :** valeur
                    if let value = extractValueAfterColon(trimmed) {
                        frontalRecession = value
                    } else {
                        let extracted = extractFrontalRecessionMetric(trimmed)
                        if extracted != "Non spécifié" {
                            frontalRecession = extracted
                        }
                    }
                }
                
            case "vertex":
                if !trimmed.isEmpty && !trimmed.hasPrefix("-") {
                    // Format: **Densité au vertex :** valeur
                    if let value = extractValueAfterColon(trimmed) {
                        vertexDensity = value
                    } else {
                        let extracted = extractVertexDensityMetric(trimmed)
                        if extracted != "Non spécifié" {
                            vertexDensity = extracted
                        }
                    }
                }
                
            case "global":
                if !trimmed.isEmpty && !trimmed.hasPrefix("-") {
                    // Format: **Densité globale :** valeur
                    if let value = extractValueAfterColon(trimmed) {
                        globalDensity = value
                    } else {
                        let extracted = extractGlobalDensityMetric(trimmed)
                        if extracted != "Non spécifié" {
                            globalDensity = extracted
                        }
                    }
                }
                
            case "recommendations":
                if !trimmed.isEmpty && !trimmed.hasPrefix("-") && !trimmed.hasPrefix("#") {
                    recommendations += trimmed + " "
                }
                
            default:
                break
            }
        }
        
        // Déterminer la phase selon le stade (toujours preventive pour l'instant)
        let phase = "preventive"
        
        // Créer le diagnostic avec les textes descriptifs dans les champs de pourcentage
        // On utilise les champs numériques pour stocker 0, et les descriptions pour les textes
        let diagnostic = Diagnostic(
            stage: stage,
            frontalRecession: 0, // Le pourcentage n'est plus utilisé, on affiche le texte
            vertexDensity: 0,
            globalDensity: 0,
            phase: phase,
            frontalRecessionDescription: frontalRecession,
            vertexDensityDescription: vertexDensity,
            globalDensityDescription: globalDensity
        )
        
        // Créer les étapes de routine avec les recommandations dans Phase Préventive
        var routineSteps: [RoutineStep] = []
        if !recommendations.isEmpty {
            routineSteps.append(RoutineStep(
                number: 1,
                title: "Phase Préventive",
                description: recommendations.trimmingCharacters(in: .whitespaces),
                color: .blue,
                icon: "heart.text.square"
            ))
        }
        
        let routine = Routine(
            steps: routineSteps,
            resultsTimeline: "Les premiers résultats sont généralement visibles après 3-6 mois de traitement régulier."
        )
        
        return AnalysisResult(
            diagnostic: diagnostic,
            products: [],
            routine: routine,
            scientificNotes: nil,
            warningMessage: analysisText.trimmingCharacters(in: .whitespaces)
        )
    }
    
    // Extraire la valeur après les deux points (format: **Label :** valeur)
    private func extractValueAfterColon(_ line: String) -> String? {
        // Chercher le pattern :** valeur (peut contenir \n)
        if let colonRange = line.range(of: ":**") {
            var afterColon = String(line[colonRange.upperBound...])
            
            // Supprimer les \n et espaces en fin
            afterColon = afterColon.replacingOccurrences(of: "\\n", with: " ")
            afterColon = afterColon.replacingOccurrences(of: "\n", with: " ")
            
            // Nettoyer les espaces en début et fin
            let trimmed = afterColon.trimmingCharacters(in: .whitespaces)
            
            if !trimmed.isEmpty {
                return trimmed
            }
        } else if let colonRange = line.range(of: ":") {
            // Fallback pour le format sans **
            var afterColon = String(line[colonRange.upperBound...])
            afterColon = afterColon.replacingOccurrences(of: "\\n", with: " ")
            afterColon = afterColon.replacingOccurrences(of: "\n", with: " ")
            let trimmed = afterColon.trimmingCharacters(in: .whitespaces)
            if !trimmed.isEmpty {
                return trimmed
            }
        }
        return nil
    }
    
    // Extraire la métrique de stade de calvitie
    private func extractStageMetric(_ line: String) -> String {
        let lowercased = line.lowercased()
        if lowercased.contains("aucun signe visible") {
            return "Aucun signe visible"
        } else if lowercased.contains("signes très discrets") {
            return "Signes très discrets"
        } else if lowercased.contains("calvitie débutante") {
            return "Calvitie débutante"
        } else if lowercased.contains("calvitie intermédiaire") {
            return "Calvitie intermédiaire"
        } else if lowercased.contains("calvitie avancée") {
            return "Calvitie avancée"
        }
        return "Non spécifié"
    }
    
    // Extraire la métrique de recul frontal
    private func extractFrontalRecessionMetric(_ line: String) -> String {
        let lowercased = line.lowercased()
        if lowercased.contains("aucun recul visible") {
            return "Aucun recul visible"
        } else if lowercased.contains("ligne frontale intacte") {
            return "Ligne frontale intacte"
        } else if lowercased.contains("recul léger des tempes") {
            return "Recul léger des tempes"
        } else if lowercased.contains("recul frontal modéré") {
            return "Recul frontal modéré"
        } else if lowercased.contains("recul frontal marqué") {
            return "Recul frontal marqué"
        }
        return "Non spécifié"
    }
    
    // Extraire la métrique de densité au vertex
    private func extractVertexDensityMetric(_ line: String) -> String {
        let lowercased = line.lowercased()
        if lowercased.contains("densité préservée") {
            return "Densité préservée"
        } else if lowercased.contains("légèrement clairsemée") {
            return "Légèrement clairsemée"
        } else if lowercased.contains("modérément réduite") {
            return "Modérément réduite"
        } else if lowercased.contains("fortement réduite") {
            return "Fortement réduite"
        }
        return "Non spécifié"
    }
    
    // Extraire la métrique de densité globale
    private func extractGlobalDensityMetric(_ line: String) -> String {
        let lowercased = line.lowercased()
        if lowercased.contains("densité homogène") {
            return "Densité homogène"
        } else if lowercased.contains("globalement satisfaisante") {
            return "Globalement satisfaisante"
        } else if lowercased.contains("visiblement réduite") {
            return "Visiblement réduite"
        } else if lowercased.contains("très clairsemée") {
            return "Très clairsemée"
        }
        return "Non spécifié"
    }
    
    // Extraire le pourcentage depuis une ligne de texte
    private func extractPercentage(_ text: String) -> Double {
        // Chercher un pourcentage comme "25%", "25 %", "(25%)", "25% (explication)"
        let pattern = #"(\d+(?:\.\d+)?)\s*%"#
        if let regex = try? NSRegularExpression(pattern: pattern, options: []),
           let match = regex.firstMatch(in: text, options: [], range: NSRange(text.startIndex..., in: text)),
           let range = Range(match.range(at: 1), in: text) {
            return Double(text[range]) ?? 0
        }
        return 0
    }
    
    // Extraire la description entre parenthèses
    private func extractDescriptionInParentheses(_ text: String) -> String {
        let pattern = #"\(([^)]+)\)"#
        if let regex = try? NSRegularExpression(pattern: pattern, options: []),
           let match = regex.firstMatch(in: text, options: [], range: NSRange(text.startIndex..., in: text)),
           let range = Range(match.range(at: 1), in: text) {
            return String(text[range]).trimmingCharacters(in: .whitespaces)
        }
        return ""
    }
    
    // Extraire le stade depuis une ligne
    private func extractStageFromLine(_ line: String) -> String {
        let lowercased = line.lowercased()
        if lowercased.contains("aucun signe visible") {
            return "Aucun signe visible"
        } else if lowercased.contains("signes très discrets") {
            return "Signes très discrets"
        } else if lowercased.contains("calvitie débutante") {
            return "Calvitie débutante"
        } else if lowercased.contains("calvitie intermédiaire") {
            return "Calvitie intermédiaire"
        } else if lowercased.contains("calvitie avancée") {
            return "Calvitie avancée"
        } else if lowercased.contains("calvitie modérée") {
            return "Calvitie modérée"
        }
        return "Non spécifié"
    }
    
    // Déterminer la phase selon le stade et le pourcentage
    private func determinePhase(stage: String, percentage: Double) -> String {
        let lowercased = stage.lowercased()
        if lowercased.contains("aucun") || lowercased.contains("discrets") {
            return "preventive"
        } else if lowercased.contains("débutante") || percentage < 30 {
            return "preventive"
        } else if lowercased.contains("intermédiaire") || percentage < 60 {
            return "moderate"
        } else {
            return "advanced"
        }
    }
    
    // Méthode de compatibilité pour une seule image
    func analyzeImage(_ image: UIImage) async throws -> AnalysisResult {
        return try await analyzeImages([image])
    }
    
    // Récupérer les produits recommandés (optionnel - peut être intégré dans analyzeImage)
    func getRecommendedProducts() async throws -> [Product] {
        // Cette fonction peut être utilisée pour récupérer des produits séparément
        // si nécessaire. Pour l'instant, les produits sont retournés dans analyzeImage.
        throw NetworkError.invalidURL
    }
    
    // Récupérer la routine personnalisée (optionnel - peut être intégré dans analyzeImage)
    func getRoutine() async throws -> Routine {
        // Cette fonction peut être utilisée pour récupérer une routine séparément
        // si nécessaire. Pour l'instant, la routine est retournée dans analyzeImage.
        throw NetworkError.invalidURL
    }
}

enum NetworkError: LocalizedError {
    case invalidURL
    case invalidImage
    case serverError
    case decodingError
    case encodingError
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "URL invalide"
        case .invalidImage:
            return "Image invalide"
        case .serverError:
            return "Erreur serveur"
        case .decodingError:
            return "Erreur de décodage de la réponse"
        case .encodingError:
            return "Erreur d'encodage de la requête"
        }
    }
}
