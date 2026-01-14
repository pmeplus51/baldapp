//
//  AuthService.swift
//  baldapp
//
//  Created by Théophile toulemonde on 27/12/2025.
//

import Foundation
import AuthenticationServices
import SwiftUI

class AuthService: NSObject, ObservableObject {
    static let shared = AuthService()
    
    @Published var currentUser: User?
    @Published var isSignedIn: Bool = false
    
    private let userDefaultsKey = "currentUser"
    
    override init() {
        super.init()
        loadUser()
    }
    
    // Sign in with Apple
    func signInWithApple(authorization: ASAuthorization) {
        if let appleIDCredential = authorization.credential as? ASAuthorizationAppleIDCredential {
            let userIdentifier = appleIDCredential.user
            let email = appleIDCredential.email
            let fullName = appleIDCredential.fullName
            
            var firstName: String?
            var lastName: String?
            var displayName: String?
            
            if let givenName = fullName?.givenName, let familyName = fullName?.familyName {
                firstName = givenName
                lastName = familyName
                displayName = "\(givenName) \(familyName)"
            } else if let givenName = fullName?.givenName {
                firstName = givenName
                displayName = givenName
            }
            
            // Créer ou mettre à jour l'utilisateur
            var user = User(
                id: userIdentifier,
                email: email,
                fullName: displayName,
                firstName: firstName,
                lastName: lastName
            )
            
            // Sauvegarder l'ID utilisateur Apple
            UserDefaults.standard.set(userIdentifier, forKey: "appleUserId")
            
            // Si l'utilisateur existe déjà, charger ses données existantes
            if let existingUser = loadUserFromStorage(userId: userIdentifier) {
                user.analysisCount = existingUser.analysisCount
                user.activeDays = existingUser.activeDays
                user.progress = existingUser.progress
                user.profileImageData = existingUser.profileImageData
                user.memberSince = existingUser.memberSince
                user.lastAnalysisDate = existingUser.lastAnalysisDate
            }
            
            currentUser = user
            isSignedIn = true
            saveUser(user)
        }
    }
    
    // Sign out
    func signOut() {
        currentUser = nil
        isSignedIn = false
        UserDefaults.standard.removeObject(forKey: userDefaultsKey)
        UserDefaults.standard.removeObject(forKey: "appleUserId")
    }
    
    // Sauvegarder l'utilisateur
    func saveUser(_ user: User) {
        if let encoded = try? JSONEncoder().encode(user) {
            UserDefaults.standard.set(encoded, forKey: userDefaultsKey)
        }
    }
    
    // Charger l'utilisateur au démarrage (méthode publique)
    func loadUser() {
        if let data = UserDefaults.standard.data(forKey: userDefaultsKey),
           let user = try? JSONDecoder().decode(User.self, from: data) {
            currentUser = user
            isSignedIn = true
        } else {
            // Si aucun utilisateur trouvé, vérifier le statut Apple Sign In
            checkAppleSignInStatus()
        }
    }
    
    // Vérifier le statut Apple Sign In
    private func checkAppleSignInStatus() {
        let provider = ASAuthorizationAppleIDProvider()
        if let userId = UserDefaults.standard.string(forKey: "appleUserId") {
            provider.getCredentialState(forUserID: userId) { [weak self] credentialState, error in
                DispatchQueue.main.async {
                    switch credentialState {
                    case .authorized:
                        // L'utilisateur est toujours autorisé, charger ses données
                        self?.loadUser()
                    case .revoked, .notFound:
                        // L'utilisateur a révoqué ou supprimé son compte
                        self?.signOut()
                    default:
                        break
                    }
                }
            }
        }
    }
    
    // Charger un utilisateur spécifique
    private func loadUserFromStorage(userId: String) -> User? {
        if let data = UserDefaults.standard.data(forKey: userDefaultsKey),
           let user = try? JSONDecoder().decode(User.self, from: data),
           user.id == userId {
            return user
        }
        return nil
    }
    
    // Mettre à jour les statistiques de l'utilisateur
    func updateUserStatistics(analysisCount: Int? = nil, progress: Double? = nil, updateLastAnalysisDate: Bool = false) {
        guard var user = currentUser else { return }
        
        if let analysisCount = analysisCount {
            user.analysisCount = analysisCount
        }
        if let progress = progress {
            user.progress = progress
        }
        if updateLastAnalysisDate {
            user.lastAnalysisDate = Date()
        }
        
        // Calculer les jours actifs (jours depuis memberSince)
        let calendar = Calendar.current
        let daysSince = calendar.dateComponents([.day], from: user.memberSince, to: Date()).day ?? 1
        user.activeDays = max(1, daysSince)
        
        currentUser = user
        saveUser(user)
    }
    
    // Mettre à jour la photo de profil
    func updateProfileImage(_ imageData: Data?) {
        guard var user = currentUser else { return }
        user.profileImageData = imageData
        currentUser = user
        saveUser(user)
    }
}

// Extension pour ASAuthorizationControllerDelegate
extension AuthService: ASAuthorizationControllerDelegate {
    func authorizationController(controller: ASAuthorizationController, didCompleteWithAuthorization authorization: ASAuthorization) {
        signInWithApple(authorization: authorization)
    }
    
    func authorizationController(controller: ASAuthorizationController, didCompleteWithError error: Error) {
        print("Authorization error: \(error.localizedDescription)")
    }
}



