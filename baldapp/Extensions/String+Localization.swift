//
//  String+Localization.swift
//  baldapp
//
//  Created by Théophile toulemonde on 27/12/2025.
//

import Foundation

extension String {
    /// Localize a string using NSLocalizedString
    /// iOS gère automatiquement la sélection du bon fichier .lproj selon la langue de l'appareil
    var localized: String {
        return NSLocalizedString(self, comment: "")
    }
    
    /// Localize a string with arguments
    func localized(_ arguments: CVarArg...) -> String {
        return String(format: NSLocalizedString(self, comment: ""), arguments: arguments)
    }
}

// Helper optionnel pour détecter si on doit utiliser le français (pour usage futur si nécessaire)
extension Locale {
    /// Détermine si on doit utiliser le français (basé sur la région ou la langue)
    static var shouldUseFrench: Bool {
        // D'abord vérifier la région
        if let regionCode = Locale.current.region?.identifier {
            return regionCode == "FR"
        }
        // Sinon vérifier la langue préférée
        return Locale.preferredLanguages.first?.hasPrefix("fr") ?? false
    }
}

