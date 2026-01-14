//
//  NotificationService.swift
//  baldapp
//
//  Created by Théophile toulemonde on 27/12/2025.
//

import Foundation
import UserNotifications

class NotificationService: ObservableObject {
    static let shared = NotificationService()
    
    private init() {}
    
    // Demander l'autorisation pour les notifications
    func requestAuthorization() async -> Bool {
        do {
            let granted = try await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge])
            return granted
        } catch {
            print("Erreur lors de la demande d'autorisation: \(error)")
            return false
        }
    }
    
    // Vérifier l'autorisation
    func checkAuthorizationStatus() async -> UNAuthorizationStatus {
        let settings = await UNUserNotificationCenter.current().notificationSettings()
        return settings.authorizationStatus
    }
    
    // Planifier une notification pour un soin
    func scheduleNotification(for item: CareScheduleItem) async {
        // Vérifier l'autorisation d'abord
        let status = await checkAuthorizationStatus()
        guard status == .authorized else {
            print("⚠️ Notifications non autorisées, impossible de planifier")
            return
        }
        
        // Supprimer les anciennes notifications pour cet item
        await removeNotifications(for: item.id)
        
        guard item.notificationEnabled else {
            print("ℹ️ Notifications désactivées pour \(item.productName)")
            return
        }
        
        let center = UNUserNotificationCenter.current()
        var scheduledCount = 0
        var errorCount = 0
        
        // Pour chaque moment de la journée
        for timeOfDay in item.times {
            // Pour chaque jour de la semaine configuré
            for dayOfWeek in item.daysOfWeek {
                let hour = item.customTime?.hour ?? timeOfDay.defaultHour
                let minute = item.customTime?.minute ?? timeOfDay.defaultMinute
                
                // Vérifier que les valeurs sont valides
                guard hour >= 0 && hour < 24 && minute >= 0 && minute < 60 else {
                    print("⚠️ Heure invalide: \(hour):\(minute) pour \(item.productName)")
                    errorCount += 1
                    continue
                }
                
                // Créer le contenu de la notification personnalisée selon le produit
                let content = UNMutableNotificationContent()
                content.title = getNotificationTitle(for: item)
                content.body = getNotificationBody(for: item, timeOfDay: timeOfDay)
                content.sound = .default
                content.badge = 1
                content.userInfo = [
                    "careItemId": item.id.uuidString,
                    "productName": item.productName,
                    "careType": item.careType.rawValue,
                    "timeOfDay": timeOfDay.rawValue
                ]
                
                // Créer le déclencheur (répétition hebdomadaire)
                var dateComponents = DateComponents()
                dateComponents.weekday = dayOfWeek
                dateComponents.hour = hour
                dateComponents.minute = minute
                
                let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
                
                // Créer la requête avec un identifiant unique
                let identifier = "\(item.id.uuidString)-\(timeOfDay.rawValue)-\(dayOfWeek)"
                let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)
                
                // Ajouter la notification
                do {
                    try await center.add(request)
                    scheduledCount += 1
                    print("✅ Notification planifiée: \(item.productName) - \(timeOfDay.rawValue) - Jour \(dayOfWeek) à \(hour):\(String(format: "%02d", minute))")
                } catch {
                    errorCount += 1
                    print("❌ Erreur lors de la planification pour \(item.productName) - \(timeOfDay.rawValue) - Jour \(dayOfWeek): \(error.localizedDescription)")
                }
            }
        }
        
        print("📊 Résumé: \(scheduledCount) notification(s) planifiée(s), \(errorCount) erreur(s)")
    }
    
    // Générer un titre de notification personnalisé selon le produit
    private func getNotificationTitle(for item: CareScheduleItem) -> String {
        let productName = item.productName.lowercased()
        
        // Messages personnalisés selon le type de soin ou le nom du produit
        if productName.contains("shampooing") || productName.contains("shampoo") || item.careType == .shampoo {
            return "🧴 Temps de shampooing"
        } else if productName.contains("sérum") || productName.contains("serum") || item.careType == .serum {
            return "💧 Application du sérum"
        } else if productName.contains("complément") || productName.contains("vitamine") || item.careType == .supplement {
            return "💊 Rappel de complément"
        } else if productName.contains("traitement") || item.careType == .treatment {
            return "🔬 Application du traitement"
        } else if productName.contains("masque") || item.careType == .mask {
            return "✨ Temps du masque"
        } else {
            return "⏰ Rappel de soin"
        }
    }
    
    // Générer un corps de notification personnalisé selon le produit et le moment
    private func getNotificationBody(for item: CareScheduleItem, timeOfDay: TimeOfDay) -> String {
        let productName = item.productName
        
        // Messages selon le moment de la journée
        var timeGreeting = ""
        switch timeOfDay {
        case .morning:
            timeGreeting = "Bonjour ! "
        case .noon:
            timeGreeting = "C'est l'heure ! "
        case .afternoon:
            timeGreeting = "Rappel : "
        case .evening:
            timeGreeting = "Soirée : "
        case .night:
            timeGreeting = "Avant de dormir : "
        }
        
        // Messages personnalisés selon le type de soin
        let productNameLower = productName.lowercased()
        
        if productNameLower.contains("shampooing") || productNameLower.contains("shampoo") || item.careType == .shampoo {
            return "\(timeGreeting)Il est temps d'utiliser votre \(productName). Prenez soin de vos cheveux !"
        } else if productNameLower.contains("sérum") || productNameLower.contains("serum") || item.careType == .serum {
            return "\(timeGreeting)Appliquez votre sérum \(productName) pour stimuler la croissance capillaire."
        } else if productNameLower.contains("complément") || productNameLower.contains("vitamine") || item.careType == .supplement {
            return "\(timeGreeting)N'oubliez pas votre \(productName) pour maintenir vos cheveux en bonne santé."
        } else if productNameLower.contains("traitement") || item.careType == .treatment {
            return "\(timeGreeting)Appliquez votre traitement \(productName) comme prévu dans votre routine."
        } else if productNameLower.contains("masque") || item.careType == .mask {
            return "\(timeGreeting)Appliquez votre masque \(productName) pour nourrir vos cheveux en profondeur."
        } else {
            return "\(timeGreeting)Il est temps d'utiliser \(productName)."
        }
    }
    
    // Supprimer les notifications pour un item
    func removeNotifications(for itemId: UUID) async {
        let center = UNUserNotificationCenter.current()
        let pendingRequests = await center.pendingNotificationRequests()
        
        let identifiersToRemove = pendingRequests
            .filter { $0.identifier.contains(itemId.uuidString) }
            .map { $0.identifier }
        
        center.removePendingNotificationRequests(withIdentifiers: identifiersToRemove)
        print("🗑️ Notifications supprimées pour l'item \(itemId.uuidString)")
    }
    
    // Supprimer toutes les notifications
    func removeAllNotifications() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
        print("🗑️ Toutes les notifications ont été supprimées")
    }
    
    // Obtenir toutes les notifications en attente
    func getPendingNotifications() async -> [UNNotificationRequest] {
        return await UNUserNotificationCenter.current().pendingNotificationRequests()
    }
    
    // MARK: - Notifications quotidiennes de rappel
    
    // Planifier les notifications quotidiennes de rappel pour encourager l'engagement
    func scheduleDailyReminderNotifications() async {
        // Vérifier l'autorisation
        let status = await checkAuthorizationStatus()
        guard status == .authorized else {
            print("⚠️ Notifications non autorisées, impossible de planifier les rappels quotidiens")
            return
        }
        
        // Supprimer les anciennes notifications de rappel
        await removeDailyReminderNotifications()
        
        let center = UNUserNotificationCenter.current()
        let identifier = "daily-reminder-baldapp"
        
        // Déterminer le meilleur moment pour la notification (17h par défaut, mais peut être personnalisé)
        let hour = 17 // 17h - moment où les gens ont fini leur journée
        let minute = 0
        
        // Créer le contenu de la notification
        let content = UNMutableNotificationContent()
        content.sound = .default
        content.badge = 1
        content.userInfo = [
            "type": "daily_reminder",
            "action": "open_app"
        ]
        
        // Générer un message personnalisé basé sur l'état de l'utilisateur
        let message = await generateDailyReminderMessage()
        content.title = message.title
        content.body = message.body
        
        // Créer le déclencheur (répétition quotidienne)
        var dateComponents = DateComponents()
        dateComponents.hour = hour
        dateComponents.minute = minute
        
        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
        
        // Créer la requête
        let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)
        
        // Ajouter la notification
        do {
            try await center.add(request)
            print("✅ Notification quotidienne de rappel planifiée à \(hour)h\(String(format: "%02d", minute))")
        } catch {
            print("❌ Erreur lors de la planification de la notification quotidienne: \(error.localizedDescription)")
        }
    }
    
    // Générer un message de rappel personnalisé
    private func generateDailyReminderMessage() async -> (title: String, body: String) {
        let authService = AuthService.shared
        let scheduleService = CareScheduleService.shared
        
        // Vérifier si l'utilisateur est connecté
        guard let user = authService.currentUser else {
            return (
                title: "👋 Bienvenue sur BaldApp",
                body: "Commencez votre parcours capillaire dès aujourd'hui ! Analysez votre cuir chevelu pour un diagnostic personnalisé."
            )
        }
        
        // Vérifier la dernière analyse
        let daysSinceLastAnalysis = calculateDaysSinceLastAnalysis(user: user)
        
        // Vérifier le nombre de soins planifiés
        let scheduleCount = scheduleService.scheduleItems.count
        
        // Générer le message en fonction de l'état de l'utilisateur
        if daysSinceLastAnalysis == nil || daysSinceLastAnalysis! > 30 {
            // Utilisateur inactif depuis longtemps
            return (
                title: "🔍 Il est temps de réévaluer",
                body: "Vous n'avez pas fait d'analyse depuis un moment. Suivez votre progression avec une nouvelle analyse de votre cuir chevelu !"
            )
        } else if daysSinceLastAnalysis! > 14 {
            // Utilisateur modérément actif
            return (
                title: "📊 Suivez vos progrès",
                body: "Venez vérifier l'évolution de votre routine capillaire. Une nouvelle analyse peut vous montrer vos améliorations !"
            )
        } else if scheduleCount == 0 {
            // Pas de soins planifiés
            return (
                title: "💆 Créez votre routine",
                body: "Planifiez vos soins capillaires pour des résultats optimaux. Ajoutez des produits à votre calendrier dès maintenant !"
            )
        } else if user.analysisCount == 0 {
            // Nouvel utilisateur sans analyse
            return (
                title: "🚀 Commencez votre parcours",
                body: "Analysez votre cuir chevelu avec notre IA pour obtenir un diagnostic personnalisé et des recommandations adaptées."
            )
        } else {
            // Utilisateur actif - messages de motivation variés
            let messages = [
                (
                    title: "🌟 Votre routine vous attend",
                    body: "Venez consulter vos soins planifiés et suivez votre progression capillaire. Chaque jour compte !"
                ),
                (
                    title: "💪 Restez constant",
                    body: "La régularité est la clé du succès. Vérifiez votre planning de soins et continuez sur cette lancée !"
                ),
                (
                    title: "✨ Suivez votre évolution",
                    body: "Découvrez où en est votre parcours capillaire. Consultez vos statistiques et produits recommandés."
                ),
                (
                    title: "🎯 Objectifs capillaire",
                    body: "Vous avez \(scheduleCount) soin(s) dans votre routine. Consultez votre planning pour ne rien manquer !"
                )
            ]
            
            // Sélectionner un message aléatoire
            let randomIndex = Int.random(in: 0..<messages.count)
            return messages[randomIndex]
        }
    }
    
    // Calculer le nombre de jours depuis la dernière analyse
    private func calculateDaysSinceLastAnalysis(user: User) -> Int? {
        guard let lastAnalysisDate = user.lastAnalysisDate else {
            return nil
        }
        
        let calendar = Calendar.current
        let components = calendar.dateComponents([.day], from: lastAnalysisDate, to: Date())
        return components.day
    }
    
    // Supprimer les notifications quotidiennes de rappel
    func removeDailyReminderNotifications() async {
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: ["daily-reminder-baldapp"])
        print("🗑️ Notifications quotidiennes de rappel supprimées")
    }
    
    // Activer/désactiver les notifications quotidiennes (pour les préférences utilisateur)
    func setDailyRemindersEnabled(_ enabled: Bool) async {
        if enabled {
            await scheduleDailyReminderNotifications()
        } else {
            await removeDailyReminderNotifications()
        }
    }
}

// Extension pour Date
extension Date {
    var hour: Int {
        Calendar.current.component(.hour, from: self)
    }
    
    var minute: Int {
        Calendar.current.component(.minute, from: self)
    }
}


