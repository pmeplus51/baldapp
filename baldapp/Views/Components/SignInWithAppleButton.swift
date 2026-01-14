//
//  SignInWithAppleButton.swift
//  baldapp
//
//  Created by Théophile toulemonde on 27/12/2025.
//

import SwiftUI
import AuthenticationServices

struct SignInWithAppleButton: View {
    let onCompletion: (ASAuthorization) -> Void
    
    var body: some View {
        SignInWithAppleButtonView(onCompletion: onCompletion)
            .frame(height: 50)
            .cornerRadius(12)
    }
}

struct SignInWithAppleButtonView: UIViewRepresentable {
    let onCompletion: (ASAuthorization) -> Void
    
    func makeUIView(context: Context) -> ASAuthorizationAppleIDButton {
        let button = ASAuthorizationAppleIDButton(type: .signIn, style: .white)
        button.cornerRadius = 12
        button.addTarget(context.coordinator, action: #selector(Coordinator.handleAuthorizationButtonPress), for: .touchUpInside)
        return button
    }
    
    func updateUIView(_ uiView: ASAuthorizationAppleIDButton, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, ASAuthorizationControllerDelegate, ASAuthorizationControllerPresentationContextProviding {
        let parent: SignInWithAppleButtonView
        var authorizationController: ASAuthorizationController?
        
        init(_ parent: SignInWithAppleButtonView) {
            self.parent = parent
        }
        
        @objc func handleAuthorizationButtonPress() {
            // Vérifier si Sign in with Apple est disponible
            let provider = ASAuthorizationAppleIDProvider()
            
            provider.getCredentialState(forUserID: "") { (credentialState, error) in
                if let error = error {
                    print("Credential state check error: \(error.localizedDescription)")
                }
            }
            
            let request = provider.createRequest()
            request.requestedScopes = [.fullName, .email]
            
            let controller = ASAuthorizationController(authorizationRequests: [request])
            controller.delegate = self
            controller.presentationContextProvider = self
            
            DispatchQueue.main.async {
                controller.performRequests()
            }
            
            self.authorizationController = controller
        }
        
        func presentationAnchor(for controller: ASAuthorizationController) -> ASPresentationAnchor {
            guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
                  let window = windowScene.windows.first else {
                // Fallback si pas de window disponible
                if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
                   let window = windowScene.windows.first {
                    return window
                }
                // Créer une nouvelle window si nécessaire
                return UIWindow(frame: UIScreen.main.bounds)
            }
            return window
        }
        
        func authorizationController(controller: ASAuthorizationController, didCompleteWithAuthorization authorization: ASAuthorization) {
            DispatchQueue.main.async {
                self.parent.onCompletion(authorization)
            }
        }
        
        func authorizationController(controller: ASAuthorizationController, didCompleteWithError error: Error) {
            let nsError = error as NSError
            print("Authorization error: \(error.localizedDescription)")
            print("Error domain: \(nsError.domain), code: \(nsError.code)")
            
            // Afficher un message plus détaillé pour le débogage
            if nsError.code == 1000 {
                print("⚠️ Erreur 1000: Vérifiez que Sign in with Apple est activé dans les Capabilities du projet Xcode")
            } else if nsError.code == 1001 {
                print("⚠️ Erreur 1001: L'utilisateur a annulé ou le bundle ID n'est pas configuré dans le Developer Portal")
            } else if nsError.code == -7003 {
                print("⚠️ Erreur -7003: Problème avec la configuration du compte Apple ou le simulateur")
            }
        }
    }
}


