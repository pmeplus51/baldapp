//
//  User.swift
//  baldapp
//
//  Created by Théophile toulemonde on 27/12/2025.
//

import Foundation

struct User: Codable, Identifiable {
    let id: String // User ID from Apple Sign In
    var email: String?
    var fullName: String?
    var firstName: String?
    var lastName: String?
    var profileImageData: Data?
    var memberSince: Date
    var analysisCount: Int
    var activeDays: Int
    var progress: Double
    var lastAnalysisDate: Date?
    
    init(id: String, email: String? = nil, fullName: String? = nil, firstName: String? = nil, lastName: String? = nil) {
        self.id = id
        self.email = email
        self.fullName = fullName
        self.firstName = firstName
        self.lastName = lastName
        self.profileImageData = nil
        self.memberSince = Date()
        self.analysisCount = 0
        self.activeDays = 1
        self.progress = 0.0
        self.lastAnalysisDate = nil
    }
    
    var displayName: String {
        if let fullName = fullName, !fullName.isEmpty {
            return fullName
        } else if let firstName = firstName, !firstName.isEmpty {
            return firstName
        } else {
            return "Utilisateur"
        }
    }
    
    var memberSinceFormatted: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"
        formatter.locale = Locale(identifier: "fr_FR")
        return formatter.string(from: memberSince)
    }
}






