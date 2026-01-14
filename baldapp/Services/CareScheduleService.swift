//
//  CareScheduleService.swift
//  baldapp
//
//  Created by Théophile toulemonde on 27/12/2025.
//

import Foundation

class CareScheduleService: ObservableObject {
    static let shared = CareScheduleService()
    
    @Published var scheduleItems: [CareScheduleItem] = []
    
    private let userDefaultsKey = "careScheduleItems"
    
    private init() {
        loadScheduleItems()
    }
    
    // Charger les items depuis UserDefaults
    private func loadScheduleItems() {
        if let data = UserDefaults.standard.data(forKey: userDefaultsKey),
           let items = try? JSONDecoder().decode([CareScheduleItem].self, from: data) {
            scheduleItems = items
        }
    }
    
    // Sauvegarder les items dans UserDefaults
    private func saveScheduleItems() {
        do {
            let encoded = try JSONEncoder().encode(scheduleItems)
            UserDefaults.standard.set(encoded, forKey: userDefaultsKey)
            print("✅ \(scheduleItems.count) item(s) sauvegardé(s) dans UserDefaults")
        } catch {
            print("❌ Erreur lors de la sauvegarde: \(error)")
        }
    }
    
    // Ajouter un item au planning
    func addScheduleItem(_ item: CareScheduleItem) async {
        print("📝 Ajout d'un item au planning: \(item.productName)")
        scheduleItems.append(item)
        saveScheduleItems()
        
        // Planifier les notifications
        await NotificationService.shared.scheduleNotification(for: item)
        print("✅ Item ajouté avec succès")
    }
    
    // Mettre à jour un item
    func updateScheduleItem(_ item: CareScheduleItem) async {
        if let index = scheduleItems.firstIndex(where: { $0.id == item.id }) {
            scheduleItems[index] = item
            saveScheduleItems()
            
            // Replanifier les notifications
            await NotificationService.shared.scheduleNotification(for: item)
        }
    }
    
    // Supprimer un item
    func removeScheduleItem(_ item: CareScheduleItem) async {
        scheduleItems.removeAll { $0.id == item.id }
        saveScheduleItems()
        
        // Supprimer les notifications
        await NotificationService.shared.removeNotifications(for: item.id)
    }
    
    // Obtenir les items pour un jour spécifique
    func getItemsForDate(_ date: Date) -> [CareScheduleItem] {
        let calendar = Calendar.current
        let weekday = calendar.component(.weekday, from: date)
        
        return scheduleItems.filter { item in
            item.daysOfWeek.contains(weekday)
        }
    }
    
    // Obtenir les items pour un moment de la journée
    func getItemsForTime(_ timeOfDay: TimeOfDay, on date: Date) -> [CareScheduleItem] {
        return getItemsForDate(date).filter { item in
            item.times.contains(timeOfDay)
        }
    }
}

