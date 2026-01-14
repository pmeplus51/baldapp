//
//  baldappApp.swift
//  baldapp
//
//  Created by Théophile toulemonde on 27/12/2025.
//

import SwiftUI
import UserNotifications

@main
struct baldappApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    
    init() {
        // Configurer le delegate des notifications
        UNUserNotificationCenter.current().delegate = NotificationDelegate.shared
        
        // Planifier les notifications quotidiennes au démarrage
        Task {
            // Attendre un peu pour que l'app soit complètement initialisée
            try? await Task.sleep(nanoseconds: 1_000_000_000) // 1 seconde
            
            let notificationService = NotificationService.shared
            let status = await notificationService.checkAuthorizationStatus()
            
            // Si les notifications sont déjà autorisées, planifier les rappels quotidiens
            if status == .authorized {
                await notificationService.scheduleDailyReminderNotifications()
            }
        }
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .onAppear {
                    // Vérifier et planifier les notifications quotidiennes quand l'app apparaît
                    Task {
                        let notificationService = NotificationService.shared
                        let status = await notificationService.checkAuthorizationStatus()
                        if status == .authorized {
                            await notificationService.scheduleDailyReminderNotifications()
                        }
                    }
                }
        }
    }
}

// Delegate pour gérer les notifications
class NotificationDelegate: NSObject, UNUserNotificationCenterDelegate {
    static let shared = NotificationDelegate()
    
    // Quand l'app est en premier plan et qu'une notification arrive
    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification, withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        // Afficher la notification même si l'app est ouverte
        completionHandler([.banner, .sound, .badge])
    }
    
    // Quand l'utilisateur interagit avec une notification
    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse, withCompletionHandler completionHandler: @escaping () -> Void) {
        // Gérer l'interaction avec la notification ici si nécessaire
        completionHandler()
    }
}

// AppDelegate pour iOS
class AppDelegate: NSObject, UIApplicationDelegate {
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil) -> Bool {
        // Configuration initiale si nécessaire
        return true
    }
}
