//
//  ProfileView.swift
//  baldapp
//
//  Created by Théophile toulemonde on 27/12/2025.
//

import SwiftUI
import PhotosUI
import AuthenticationServices
import UserNotifications

struct ProfileView: View {
    @StateObject private var authService = AuthService.shared
    @State private var photoPickerItem: PhotosPickerItem?
    
    var body: some View {
        NavigationView {
            Group {
                if authService.isSignedIn, let user = authService.currentUser {
                    ProfileContentView(user: user, authService: authService, photoPickerItem: $photoPickerItem)
                } else {
                    SignInView(authService: authService)
                }
            }
            .navigationTitle("👤 Profil")
        }
    }
}

struct SignInView: View {
    @ObservedObject var authService: AuthService
    
    var body: some View {
        ScrollView {
            VStack(spacing: 32) {
                Spacer()
                    .frame(height: 80)
                
                // Logo ou icône
                Circle()
                    .fill(
                        LinearGradient(
                            gradient: Gradient(colors: [Color(red: 0.6, green: 0.3, blue: 0.9), Color(red: 0.9, green: 0.4, blue: 0.6)]),
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 100, height: 100)
                    .overlay(
                        Image(systemName: "person.fill")
                            .font(.system(size: 50))
                            .foregroundColor(.white)
                    )
                
                Text("Connectez-vous")
                    .font(.system(size: 28, weight: .bold))
                
                Text("Connectez-vous avec votre compte Apple pour accéder à votre profil et suivre vos analyses")
                    .font(.system(size: 16))
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
                
                VStack(spacing: 16) {
                    SignInWithAppleButton { authorization in
                        authService.signInWithApple(authorization: authorization)
                    }
                    .padding(.horizontal, 32)
                    
                    // Mode développement - bouton pour tester sans Sign in with Apple
                    #if DEBUG
                    Button(action: {
                        // Créer un utilisateur de test
                        let testUser = User(
                            id: "test-user-\(UUID().uuidString)",
                            email: "test@example.com",
                            fullName: "Utilisateur Test",
                            firstName: "Test",
                            lastName: "User"
                        )
                        authService.currentUser = testUser
                        authService.isSignedIn = true
                        authService.saveUser(testUser)
                    }) {
                    Text("Mode Test (Développement)")
                        .font(.system(size: 14))
                        .foregroundColor(.blue)
                        .padding(.vertical, 8)
                    }
                    #endif
                }
                
                Spacer()
            }
            .padding(.vertical, 40)
        }
    }
}

struct ProfileContentView: View {
    let user: User
    @ObservedObject var authService: AuthService
    @Binding var photoPickerItem: PhotosPickerItem?
    @State private var profileImage: UIImage?
    @StateObject private var notificationService = NotificationService.shared
    @StateObject private var historyService = AnalysisHistoryService.shared
    @State private var dailyRemindersEnabled = true
    @State private var notificationStatus: UNAuthorizationStatus = .notDetermined
    
    var body: some View {
        ScrollView {
            VStack(spacing: 32) {
                // Profil utilisateur - style viral
                VStack(spacing: 16) {
                    ZStack {
                        if let profileImage = profileImage {
                            Image(uiImage: profileImage)
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                                .frame(width: 110, height: 110)
                                .clipShape(Circle())
                                .overlay(
                                    Circle()
                                        .stroke(
                                            LinearGradient(
                                                gradient: Gradient(colors: [
                                                    Color(red: 0.6, green: 0.3, blue: 0.9),
                                                    Color(red: 0.9, green: 0.4, blue: 0.6)
                                                ]),
                                                startPoint: .topLeading,
                                                endPoint: .bottomTrailing
                                            ),
                                            lineWidth: 3
                                        )
                                )
                        } else if let imageData = user.profileImageData, let image = UIImage(data: imageData) {
                            Image(uiImage: image)
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                                .frame(width: 110, height: 110)
                                .clipShape(Circle())
                                .overlay(
                                    Circle()
                                        .stroke(
                                            LinearGradient(
                                                gradient: Gradient(colors: [
                                                    Color(red: 0.6, green: 0.3, blue: 0.9),
                                                    Color(red: 0.9, green: 0.4, blue: 0.6)
                                                ]),
                                                startPoint: .topLeading,
                                                endPoint: .bottomTrailing
                                            ),
                                            lineWidth: 3
                                        )
                                )
                        } else {
                            Circle()
                                .fill(
                                    LinearGradient(
                                        gradient: Gradient(colors: [
                                            Color(red: 0.6, green: 0.3, blue: 0.9),
                                            Color(red: 0.9, green: 0.4, blue: 0.6)
                                        ]),
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .frame(width: 110, height: 110)
                                .overlay(
                                    Circle()
                                        .stroke(Color.white.opacity(0.3), lineWidth: 2)
                                )
                            
                            Image(systemName: "person.fill")
                                .font(.system(size: 50))
                                .foregroundColor(.white)
                        }
                        
                        // Bouton pour ajouter/modifier la photo
                        PhotosPicker(selection: $photoPickerItem, matching: .images) {
                            ZStack {
                                Circle()
                                    .fill(
                                        LinearGradient(
                                            gradient: Gradient(colors: [Color.green, Color.green.opacity(0.8)]),
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                                    .frame(width: 32, height: 32)
                                    .shadow(color: Color.green.opacity(0.4), radius: 6, x: 0, y: 3)
                                
                                Text("➕")
                                    .font(.system(size: 16))
                                    .foregroundColor(.white)
                            }
                            .offset(x: 38, y: 38)
                        }
                    }
                    .shadow(color: Color(red: 0.6, green: 0.3, blue: 0.9).opacity(0.3), radius: 12, x: 0, y: 6)
                    
                    Text("👋 \(user.displayName)")
                        .font(.system(size: 26, weight: .bold))
                        .foregroundStyle(
                            LinearGradient(
                                gradient: Gradient(colors: [
                                    Color(red: 0.6, green: 0.3, blue: 0.9),
                                    Color(red: 0.9, green: 0.4, blue: 0.6)
                                ]),
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                    
                    Text(String(format: "profile.member.since".localized, user.memberSinceFormatted))
                        .font(.system(size: 15, weight: .medium))
                        .foregroundColor(.secondary)
                }
                .padding(.top)
                
                // Statistiques - style viral
                HStack(spacing: 14) {
                    NavigationLink(destination: AnalysisHistoryView()) {
                    ViralStatCard(
                        emoji: "📸",
                        icon: "camera.fill",
                        iconColor: .blue,
                        value: "\(historyService.historyItems.count)",
                        label: "Analyses"
                    )
                    }
                    .buttonStyle(PlainButtonStyle())
                    
                    NavigationLink(destination: ActivityCalendarView()) {
                        ViralStatCard(
                            emoji: "📅",
                            icon: "calendar",
                            iconColor: Color(red: 0.6, green: 0.3, blue: 0.9),
                            value: "\(user.activeDays)",
                            label: "profile.active.days".localized
                        )
                    }
                    .buttonStyle(PlainButtonStyle())
                    
                    NavigationLink(destination: HairProgressView()) {
                        ViralStatCard(
                            emoji: user.progress > 0 ? "📈" : "📊",
                            icon: "chart.line.uptrend.xyaxis",
                            iconColor: .green,
                            value: user.progress > 0 ? "+\(Int(user.progress))%" : "0%",
                            label: "profile.progress.label".localized
                        )
                    }
                    .buttonStyle(PlainButtonStyle())
                }
                .padding(.horizontal)
                
                // Menu options
                VStack(spacing: 0) {
                    // Notifications quotidiennes - style viral
                    HStack(spacing: 16) {
                        ZStack {
                            Circle()
                                .fill(
                                    LinearGradient(
                                        gradient: Gradient(colors: [
                                            Color.blue.opacity(0.3),
                                            Color.blue.opacity(0.15)
                                        ]),
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .frame(width: 56, height: 56)
                            
                            Text("🔔")
                                .font(.system(size: 26))
                        }
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text("profile.dailyReminders".localized)
                                .font(.system(size: 17, weight: .bold))
                                .foregroundColor(.primary)
                            
                            Text(notificationStatus == .authorized ? "profile.dailyReminders.description".localized : "profile.dailyReminders.activate".localized)
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.secondary)
                        }
                        
                        Spacer()
                        
                        Toggle("", isOn: Binding(
                            get: { dailyRemindersEnabled && notificationStatus == .authorized },
                            set: { enabled in
                                dailyRemindersEnabled = enabled
                                Task {
                                    if enabled && notificationStatus != .authorized {
                                        // Demander l'autorisation
                                        let authorized = await notificationService.requestAuthorization()
                                        if authorized {
                                            notificationStatus = .authorized
                                            await notificationService.scheduleDailyReminderNotifications()
                                        }
                                    } else if enabled {
                                        await notificationService.scheduleDailyReminderNotifications()
                                    } else {
                                        await notificationService.removeDailyReminderNotifications()
                                    }
                                }
                            }
                        ))
                        .disabled(notificationStatus != .authorized && !dailyRemindersEnabled)
                    }
                    .padding()
                    
                    Divider()
                        .padding(.leading, 80)
                    
                    NavigationLink(destination: FAQView()) {
                        ViralMenuRow(
                            emoji: "❓",
                            icon: "questionmark.circle.fill",
                            iconColor: Color(red: 0.6, green: 0.3, blue: 0.9),
                            title: "profile.help".localized,
                            subtitle: "profile.help.subtitle".localized
                        )
                    }
                    
                    Divider()
                        .padding(.leading, 80)
                    
                    NavigationLink(destination: PrivacyPolicyView()) {
                        ViralMenuRow(
                            emoji: "🔒",
                            icon: "shield.fill",
                            iconColor: .green,
                            title: "profile.privacy".localized,
                            subtitle: "profile.privacy.subtitle".localized
                        )
                    }
                    
                    Divider()
                        .padding(.leading, 80)
                    
                    Button(action: {
                        authService.signOut()
                    }) {
                        HStack(spacing: 16) {
                            ZStack {
                                Circle()
                                    .fill(
                                        LinearGradient(
                                            gradient: Gradient(colors: [
                                                Color.red.opacity(0.3),
                                                Color.red.opacity(0.15)
                                            ]),
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                                    .frame(width: 56, height: 56)
                                
                                Text("🚪")
                                    .font(.system(size: 26))
                            }
                            
                            Text("profile.signOut".localized)
                                .font(.system(size: 17, weight: .bold))
                                .foregroundColor(.red)
                            
                            Spacer()
                        }
                        .padding()
                    }
                }
                .padding(.horizontal)
                .background(Color(.systemBackground))
                .cornerRadius(16)
                .padding(.horizontal)
            }
            .padding(.vertical)
        }
        .onChange(of: photoPickerItem) {
            Task {
                if let photoPickerItem = photoPickerItem,
                   let data = try? await photoPickerItem.loadTransferable(type: Data.self),
                   let image = UIImage(data: data) {
                    profileImage = image
                    // Sauvegarder l'image
                    if let imageData = image.jpegData(compressionQuality: 0.8) {
                        authService.updateProfileImage(imageData)
                    }
                }
            }
        }
        .onAppear {
            // Charger l'image de profil de l'utilisateur
            if let imageData = user.profileImageData, let image = UIImage(data: imageData) {
                profileImage = image
            }
            
            // Vérifier le statut des notifications
            Task {
                notificationStatus = await notificationService.checkAuthorizationStatus()
                
                // Vérifier si les notifications quotidiennes sont déjà planifiées
                let pendingNotifications = await notificationService.getPendingNotifications()
                dailyRemindersEnabled = pendingNotifications.contains { $0.identifier == "daily-reminder-baldapp" }
            }
        }
    }
}

struct StatCard: View {
    let icon: String
    let iconColor: Color
    let value: String
    let label: String
    
    var body: some View {
        VStack(spacing: 12) {
            Circle()
                .fill(iconColor.opacity(0.2))
                .frame(width: 50, height: 50)
                .overlay(
                    Image(systemName: icon)
                        .foregroundColor(iconColor)
                        .font(.system(size: 24))
                )
            
            Text(value)
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.primary)
            
            Text(label)
                .font(.system(size: 12))
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.05), radius: 4, x: 0, y: 2)
    }
}

struct ViralStatCard: View {
    let emoji: String
    let icon: String
    let iconColor: Color
    let value: String
    let label: String
    
    var body: some View {
        VStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            gradient: Gradient(colors: [
                                iconColor.opacity(0.3),
                                iconColor.opacity(0.15)
                            ]),
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 60, height: 60)
                
                Text(emoji)
                    .font(.system(size: 32))
                
                Image(systemName: icon)
                    .foregroundColor(iconColor.opacity(0.4))
                    .font(.system(size: 20, weight: .semibold))
                    .offset(x: 20, y: 20)
            }
            
            Text(value)
                .font(.system(size: 24, weight: .bold))
                .foregroundColor(.primary)
            
            Text(label)
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(16)
        .background(
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(.systemBackground),
                    iconColor.opacity(0.03)
                ]),
                startPoint: .top,
                endPoint: .bottom
            )
        )
        .cornerRadius(18)
        .overlay(
            RoundedRectangle(cornerRadius: 18)
                .stroke(
                    LinearGradient(
                        gradient: Gradient(colors: [
                            iconColor.opacity(0.2),
                            iconColor.opacity(0.05)
                        ]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1.5
                )
        )
        .shadow(color: iconColor.opacity(0.15), radius: 8, x: 0, y: 4)
    }
}

struct MenuRow: View {
    let icon: String
    let iconColor: Color
    let title: String
    let subtitle: String
    
    var body: some View {
        HStack(spacing: 16) {
            Circle()
                .fill(iconColor.opacity(0.2))
                .frame(width: 50, height: 50)
                .overlay(
                    Image(systemName: icon)
                        .foregroundColor(iconColor)
                        .font(.system(size: 20))
                )
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.primary)
                
                Text(subtitle)
                    .font(.system(size: 14))
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .foregroundColor(.secondary)
                .font(.system(size: 14))
        }
        .padding()
    }
}

struct ViralMenuRow: View {
    let emoji: String
    let icon: String
    let iconColor: Color
    let title: String
    let subtitle: String
    
    var body: some View {
        HStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            gradient: Gradient(colors: [
                                iconColor.opacity(0.3),
                                iconColor.opacity(0.15)
                            ]),
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 56, height: 56)
                
                Text(emoji)
                    .font(.system(size: 26))
                
                Image(systemName: icon)
                    .foregroundColor(iconColor.opacity(0.4))
                    .font(.system(size: 18, weight: .semibold))
                    .offset(x: 18, y: 18)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 17, weight: .bold))
                    .foregroundColor(.primary)
                
                Text(subtitle)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .foregroundColor(.secondary)
                .font(.system(size: 14, weight: .semibold))
        }
        .padding(16)
    }
}

#Preview {
    ProfileView()
}
