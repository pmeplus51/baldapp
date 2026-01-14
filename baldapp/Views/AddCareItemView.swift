//
//  AddCareItemView.swift
//  baldapp
//
//  Created by Théophile toulemonde on 27/12/2025.
//

import SwiftUI

struct AddCareItemView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var scheduleService = CareScheduleService.shared
    @StateObject private var notificationService = NotificationService.shared
    
    let product: Product?
    
    @State private var productName = ""
    @State private var selectedCareType: CareType = .shampoo
    @State private var selectedTimes: Set<TimeOfDay> = [.morning]
    @State private var selectedFrequency: Frequency = .daily
    @State private var selectedDays: Set<Int> = Set(1...7)
    @State private var notificationEnabled = true
    @State private var customTime: Date = Date()
    @State private var notes = ""
    @State private var showCustomTimePicker = false
    @State private var isSaving = false
    @State private var showNotificationAlert = false
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("addcare.section.info".localized)) {
                    TextField("addcare.product.name".localized, text: $productName)
                        .autocapitalization(.words)
                    
                    if productName.isEmpty {
                        Text("addcare.product.name.error".localized)
                            .font(.caption)
                            .foregroundColor(.red)
                    }
                    
                    Picker("addcare.type".localized, selection: $selectedCareType) {
                        ForEach(CareType.allCases, id: \.self) { type in
                            HStack {
                                Image(systemName: type.icon)
                                Text(type.localizedName)
                            }
                            .tag(type)
                        }
                    }
                }
                
                Section(header: Text("addcare.schedule.title".localized)) {
                    if selectedTimes.isEmpty {
                        Text("addcare.schedule.error".localized)
                            .font(.caption)
                            .foregroundColor(.red)
                    }
                    
                    ForEach(TimeOfDay.allCases, id: \.self) { time in
                        Toggle(isOn: Binding(
                            get: { selectedTimes.contains(time) },
                            set: { isOn in
                                if isOn {
                                    selectedTimes.insert(time)
                                } else {
                                    selectedTimes.remove(time)
                                }
                            }
                        )) {
                            HStack {
                                Image(systemName: time.icon)
                                Text(time.localizedName)
                                if selectedTimes.contains(time) {
                                    Text(String(format: "(%dh)", time.defaultHour))
                                        .foregroundColor(.secondary)
                                        .font(.caption)
                                }
                            }
                        }
                    }
                    
                    if !selectedTimes.isEmpty {
                        Toggle("addcare.custom.time".localized, isOn: $showCustomTimePicker)
                        
                        if showCustomTimePicker {
                            DatePicker("addcare.custom.time.picker".localized, selection: $customTime, displayedComponents: .hourAndMinute)
                        }
                    }
                }
                
                Section(header: Text("addcare.recurrence.title".localized)) {
                    Text("addcare.recurrence.description".localized)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .padding(.bottom, 8)
                    
                    // Options rapides de récurrence
                    VStack(spacing: 12) {
                        HStack(spacing: 12) {
                            RecurrenceQuickButton(
                                title: "addcare.recurrence.daily".localized,
                                icon: "repeat.circle.fill",
                                isSelected: selectedDays == Set(1...7),
                                action: {
                                    selectedFrequency = .daily
                                    selectedDays = Set(1...7)
                                }
                            )
                            
                            RecurrenceQuickButton(
                                title: "addcare.recurrence.weekdays".localized,
                                icon: "briefcase.fill",
                                isSelected: selectedDays == Set(2...6),
                                action: {
                                    selectedFrequency = .weekly
                                    selectedDays = Set(2...6)
                                }
                            )
                        }
                        
                        HStack(spacing: 12) {
                            RecurrenceQuickButton(
                                title: "addcare.recurrence.weekend".localized,
                                icon: "sun.max.fill",
                                isSelected: selectedDays == Set([1, 7]),
                                action: {
                                    selectedFrequency = .weekly
                                    selectedDays = Set([1, 7])
                                }
                            )
                            
                            RecurrenceQuickButton(
                                title: "addcare.recurrence.custom".localized,
                                icon: "calendar",
                                isSelected: selectedDays != Set(1...7) && selectedDays != Set(2...6) && selectedDays != Set([1, 7]),
                                action: {
                                    selectedFrequency = .custom
                                    // Ne pas modifier selectedDays, laisser l'utilisateur choisir manuellement
                                }
                            )
                        }
                    }
                    
                    // Afficher la sélection détaillée pour personnalisé
                    // Toujours afficher la sélection détaillée pour permettre la sélection libre
                    Divider()
                        .padding(.vertical, 8)
                    
                    Text("addcare.recurrence.select.days".localized)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .padding(.bottom, 4)
                    
                    // Sélection individuelle des jours
                    HStack(spacing: 8) {
                        ForEach([
                            (1, "day.sunday"),
                            (2, "day.monday"),
                            (3, "day.tuesday"),
                            (4, "day.wednesday"),
                            (5, "day.thursday"),
                            (6, "day.friday"),
                            (7, "day.saturday")
                        ], id: \.0) { dayIndex, localizationKey in
                            Button(action: {
                                // Quand on clique sur un jour, on passe en mode personnalisé
                                selectedFrequency = .custom
                                if selectedDays.contains(dayIndex) {
                                    selectedDays.remove(dayIndex)
                                } else {
                                    selectedDays.insert(dayIndex)
                                }
                            }) {
                                VStack(spacing: 2) {
                                    Text(localizationKey.localized)
                                        .font(.system(size: 13, weight: .semibold))
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 10)
                                .background(
                                    selectedDays.contains(dayIndex) ?
                                        LinearGradient(
                                            colors: [Color(red: 0.6, green: 0.3, blue: 0.9), Color(red: 0.9, green: 0.3, blue: 0.6)],
                                            startPoint: .leading,
                                            endPoint: .trailing
                                        ) :
                                        LinearGradient(colors: [Color.gray.opacity(0.1)], startPoint: .leading, endPoint: .trailing)
                                )
                                .foregroundColor(selectedDays.contains(dayIndex) ? .white : .primary)
                                .cornerRadius(8)
                            }
                        }
                    }
                    
                    if selectedDays.isEmpty {
                        Text("addcare.recurrence.select.error".localized)
                            .font(.caption)
                            .foregroundColor(.red)
                            .padding(.top, 4)
                    }
                }
                
                Section(header: Text("addcare.notifications.title".localized)) {
                    Toggle("addcare.notifications.enable".localized, isOn: $notificationEnabled)
                    
                    if notificationEnabled {
                        Button("addcare.notifications.request".localized) {
                            Task {
                                let authorized = await notificationService.requestAuthorization()
                                if authorized {
                                    // Planifier les notifications quotidiennes de rappel
                                    await notificationService.scheduleDailyReminderNotifications()
                                } else {
                                    showNotificationAlert = true
                                }
                            }
                        }
                    }
                }
                
                Section(header: Text("addcare.notes.title".localized)) {
                    TextField("addcare.notes.placeholder".localized, text: $notes, axis: .vertical)
                        .lineLimit(3...6)
                }
            }
            .navigationTitle("addcare.title".localized)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("addcare.button.add".localized) {
                        saveItem()
                    }
                    .disabled(productName.isEmpty || selectedTimes.isEmpty || selectedDays.isEmpty || isSaving)
                }
            }
            .alert("addcare.notifications.alert.title".localized, isPresented: $showNotificationAlert) {
                Button("OK", role: .cancel) { }
            } message: {
                Text("addcare.notifications.alert.message".localized)
            }
            .onAppear {
                if let product = product {
                    productName = product.name
                    // Mapper la catégorie du produit au type de soin
                    switch product.category {
                    case .soins:
                        selectedCareType = .shampoo
                    case .repousse:
                        selectedCareType = .serum
                    case .complements:
                        selectedCareType = .supplement
                    case .camouflage:
                        selectedCareType = .other
                    }
                }
            }
        }
    }
    
    
    private func saveItem() {
        guard !productName.isEmpty, !selectedTimes.isEmpty else {
            print("⚠️ Impossible d'ajouter: nom=\(productName.isEmpty ? "vide" : productName), horaires=\(selectedTimes.isEmpty ? "aucun" : "\(selectedTimes.count)")")
            return
        }
        
        print("💾 Sauvegarde du soin: \(productName)")
        isSaving = true
        
        let item = CareScheduleItem(
            productId: product?.id,
            productName: productName,
            careType: selectedCareType,
            times: Array(selectedTimes),
            frequency: selectedFrequency,
            daysOfWeek: selectedDays.isEmpty ? Set(1...7) : selectedDays,
            notificationEnabled: notificationEnabled,
            customTime: showCustomTimePicker ? customTime : nil,
            notes: notes.isEmpty ? nil : notes
        )
        
        Task {
            // Vérifier l'autorisation des notifications si activées
            if notificationEnabled {
                let status = await notificationService.checkAuthorizationStatus()
                if status != .authorized {
                    let authorized = await notificationService.requestAuthorization()
                    if !authorized {
                        await MainActor.run {
                            showNotificationAlert = true
                            isSaving = false
                        }
                        return
                    }
                }
                // Planifier les notifications quotidiennes de rappel après autorisation
                await notificationService.scheduleDailyReminderNotifications()
            }
            
            await scheduleService.addScheduleItem(item)
            
            await MainActor.run {
                isSaving = false
                print("✅ Soin ajouté avec succès, fermeture de la vue")
                dismiss()
            }
        }
    }
}

struct RecurrenceQuickButton: View {
    let title: String
    let icon: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 20))
                Text(title)
                    .font(.system(size: 13, weight: .medium))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(
                isSelected ?
                    LinearGradient(
                        colors: [Color(red: 0.6, green: 0.3, blue: 0.9), Color(red: 0.9, green: 0.3, blue: 0.6)],
                        startPoint: .leading,
                        endPoint: .trailing
                    ) :
                    LinearGradient(colors: [Color.gray.opacity(0.1)], startPoint: .leading, endPoint: .trailing)
            )
            .foregroundColor(isSelected ? .white : .primary)
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isSelected ? Color.clear : Color.gray.opacity(0.3), lineWidth: 1)
            )
        }
    }
}

#Preview {
    AddCareItemView(product: nil)
}

