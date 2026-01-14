//
//  CareScheduleItem.swift
//  baldapp
//
//  Created by Théophile toulemonde on 27/12/2025.
//

import Foundation

struct CareScheduleItem: Codable, Identifiable {
    let id: UUID
    var productId: UUID?
    var productName: String
    var careType: CareType
    var times: [TimeOfDay] // Heures de prise (ex: [.morning, .evening])
    var frequency: Frequency
    var daysOfWeek: Set<Int> // 1 = Dimanche, 2 = Lundi, ..., 7 = Samedi
    var notificationEnabled: Bool
    var customTime: Date? // Heure personnalisée si nécessaire
    var notes: String?
    
    init(
        id: UUID = UUID(),
        productId: UUID? = nil,
        productName: String,
        careType: CareType,
        times: [TimeOfDay],
        frequency: Frequency,
        daysOfWeek: Set<Int> = Set(1...7), // Tous les jours par défaut
        notificationEnabled: Bool = true,
        customTime: Date? = nil,
        notes: String? = nil
    ) {
        self.id = id
        self.productId = productId
        self.productName = productName
        self.careType = careType
        self.times = times
        self.frequency = frequency
        self.daysOfWeek = daysOfWeek
        self.notificationEnabled = notificationEnabled
        self.customTime = customTime
        self.notes = notes
    }
}

enum CareType: String, Codable, CaseIterable {
    case shampoo = "Shampooing"
    case serum = "Sérum"
    case supplement = "Complément"
    case treatment = "Traitement"
    case mask = "Masque"
    case other = "Autre"
    
    var localizedName: String {
        switch self {
        case .shampoo:
            return "careType.shampoo".localized
        case .serum:
            return "careType.serum".localized
        case .supplement:
            return "careType.supplement".localized
        case .treatment:
            return "careType.treatment".localized
        case .mask:
            return "careType.mask".localized
        case .other:
            return "careType.other".localized
        }
    }
    
    var icon: String {
        switch self {
        case .shampoo:
            return "drop.fill"
        case .serum:
            return "eyedropper.fill"
        case .supplement:
            return "pills.fill"
        case .treatment:
            return "cross.case.fill"
        case .mask:
            return "face.smiling.fill"
        case .other:
            return "ellipsis.circle.fill"
        }
    }
    
    var color: String {
        switch self {
        case .shampoo:
            return "blue"
        case .serum:
            return "purple"
        case .supplement:
            return "green"
        case .treatment:
            return "red"
        case .mask:
            return "orange"
        case .other:
            return "gray"
        }
    }
}

enum TimeOfDay: String, Codable, CaseIterable {
    case morning = "Matin"
    case noon = "Midi"
    case afternoon = "Après-midi"
    case evening = "Soir"
    case night = "Nuit"
    
    var localizedName: String {
        switch self {
        case .morning:
            return "time.morning".localized
        case .noon:
            return "time.noon".localized
        case .afternoon:
            return "time.afternoon".localized
        case .evening:
            return "time.evening".localized
        case .night:
            return "time.night".localized
        }
    }
    
    var defaultHour: Int {
        switch self {
        case .morning:
            return 8
        case .noon:
            return 12
        case .afternoon:
            return 15
        case .evening:
            return 20
        case .night:
            return 22
        }
    }
    
    var defaultMinute: Int {
        return 0
    }
    
    var icon: String {
        switch self {
        case .morning:
            return "sunrise.fill"
        case .noon:
            return "sun.max.fill"
        case .afternoon:
            return "sun.horizon.fill"
        case .evening:
            return "sunset.fill"
        case .night:
            return "moon.fill"
        }
    }
}

enum Frequency: String, Codable, CaseIterable {
    case daily = "Quotidien"
    case weekly = "Hebdomadaire"
    case biweekly = "Bi-hebdomadaire"
    case monthly = "Mensuel"
    case custom = "Personnalisé"
}


