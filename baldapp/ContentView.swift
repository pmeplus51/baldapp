//
//  ContentView.swift
//  baldapp
//
//  Created by Théophile toulemonde on 27/12/2025.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var authService = AuthService.shared
    @AppStorage("hasSeenHomeScreen") private var hasSeenHomeScreen = false
    @State private var showMainApp = false
    @State private var selectedTab = 0
    
    var body: some View {
        Group {
            // Si l'utilisateur n'est pas connecté, afficher la vue d'authentification
            if !authService.isSignedIn {
                AuthView()
            }
            // Si l'utilisateur est connecté mais n'a pas vu l'écran d'accueil
            else if !hasSeenHomeScreen {
                HomeView(onContinue: {
                    hasSeenHomeScreen = true
                    showMainApp = true
                })
            }
            // Sinon, afficher l'app principale
            else {
                TabView(selection: $selectedTab) {
                    DiagnosticTabView()
                        .tabItem {
                            Label("footer.diagnostic".localized, systemImage: "bolt.fill")
                        }
                        .tag(0)
                    
                    ChatView()
                        .tabItem {
                            Label("footer.ai".localized, systemImage: "message.fill")
                        }
                        .tag(1)
                    
                    ProductsView()
                        .tabItem {
                            Label("footer.products".localized, systemImage: "cube.box.fill")
                        }
                        .tag(2)
                    
                    AddCareItemView(product: nil)
                        .tabItem {
                            Label("footer.routine".localized, systemImage: "calendar")
                        }
                        .tag(3)
                    
                    ProfileView()
                        .tabItem {
                            Label("footer.profile".localized, systemImage: "person.fill")
                        }
                        .tag(4)
                }
                .accentColor(Color(red: 0.6, green: 0.3, blue: 0.9))
            }
        }
        .onAppear {
            // Charger l'utilisateur au démarrage (si déjà connecté)
            authService.loadUser()
        }
    }
}

#Preview {
    ContentView()
}
