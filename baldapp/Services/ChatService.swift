//
//  ChatService.swift
//  baldapp
//
//  Created by Théophile toulemonde on 27/12/2025.
//

import Foundation

class ChatService: ObservableObject {
    static let shared = ChatService()
    
    private let chatURL = "https://pmeplus.app.n8n.cloud/webhook/34a16e21-636c-4ada-b206-7c6b8ff77706"
    
    private init() {}
    
    // Envoyer un message et recevoir la réponse de l'IA
    func sendMessage(_ message: String) async throws -> String {
        // Format de requête selon le webhook n8n (accepte message directement)
        let requestBody: [String: Any] = [
            "message": message
        ]
        
        guard let url = URL(string: chatURL) else {
            throw ChatError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.timeoutInterval = 15.0 // Timeout de 15 secondes
        
        guard let jsonData = try? JSONSerialization.data(withJSONObject: requestBody) else {
            throw ChatError.encodingError
        }
        
        request.httpBody = jsonData
        
        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse,
                  httpResponse.statusCode == 200 else {
                throw ChatError.serverError
            }
            
            // Le webhook retourne un objet avec le champ "output"
            guard let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
                throw ChatError.decodingError
            }
            
            // Essayer de récupérer "output" d'abord, sinon "message" en fallback
            if let responseOutput = json["output"] as? String {
                return responseOutput
            } else if let responseMessage = json["message"] as? String {
                return responseMessage
            } else {
                throw ChatError.decodingError
            }
        } catch let error as URLError {
            // Gérer le timeout spécifiquement
            if error.code == .timedOut {
                throw ChatError.timeout
            } else {
                throw ChatError.serverError
            }
        } catch {
            // Si c'est déjà une ChatError, la relancer
            if error is ChatError {
                throw error
            }
            // Sinon, erreur serveur générique
            throw ChatError.serverError
        }
    }
}

enum ChatError: LocalizedError {
    case invalidURL
    case encodingError
    case serverError
    case decodingError
    case timeout
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "URL invalide"
        case .encodingError:
            return "Erreur d'encodage"
        case .serverError:
            return "Erreur serveur"
        case .decodingError:
            return "Erreur de décodage de la réponse"
        case .timeout:
            return "Le docteur Bald est en congé. Veuillez réessayer plus tard."
        }
    }
}



