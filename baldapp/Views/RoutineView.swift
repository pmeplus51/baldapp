//
//  RoutineView.swift
//  baldapp
//
//  Created by Théophile toulemonde on 27/12/2025.
//

import SwiftUI

struct RoutineView: View {
    @StateObject private var scheduleService = CareScheduleService.shared
    @StateObject private var notificationService = NotificationService.shared
    @State private var selectedDate = Date()
    @State private var showAddItem = false
    @State private var showNotificationSettings = false
    @State private var notificationAuthorized = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // En-tête avec calendrier - style viral
                    VStack(spacing: 16) {
                        HStack(spacing: 8) {
                            Text("📅")
                                .font(.system(size: 28))
                            Text("routine.planning.title".localized)
                                .font(.system(size: 30, weight: .bold))
                            Text("✨")
                                .font(.system(size: 28))
                        }
                        .padding(.top)
                        
                        // Mini calendrier
                        CalendarView(selectedDate: $selectedDate)
                            .padding(.horizontal)
                        
                        // Statistiques rapides - style viral
                        HStack(spacing: 16) {
                            ViralRoutineStatCard(
                                emoji: "✅",
                                icon: "checkmark.circle.fill",
                                title: "routine.care.active".localized,
                                value: "\(scheduleService.scheduleItems.count)",
                                color: .green
                            )
                            
                            ViralRoutineStatCard(
                                emoji: notificationAuthorized ? "🔔" : "🔕",
                                icon: "bell.fill",
                                title: "routine.notifications.title".localized,
                                value: notificationAuthorized ? "routine.notifications.enabled".localized : "routine.notifications.disabled".localized,
                                color: notificationAuthorized ? .blue : .gray
                            )
                        }
                        .padding(.horizontal)
                    }
                    
                    // Liste des soins du jour sélectionné - style viral
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            HStack(spacing: 6) {
                                Text("💊")
                                    .font(.system(size: 20))
                                Text(String(format: "routine.care.day".localized, formattedDate(selectedDate)))
                                    .font(.system(size: 20, weight: .bold))
                            }
                            
                            Spacer()
                            
                            Button(action: {
                                showAddItem = true
                            }) {
                                HStack(spacing: 6) {
                                    Image(systemName: "plus.circle.fill")
                                        .font(.system(size: 16, weight: .bold))
                                    Text("routine.add.button".localized)
                                        .font(.system(size: 16, weight: .bold))
                                }
                                .foregroundColor(.white)
                                .padding(.horizontal, 18)
                                .padding(.vertical, 10)
                                .background(
                                    LinearGradient(
                                        colors: [
                                            Color(red: 0.6, green: 0.3, blue: 0.9),
                                            Color(red: 0.9, green: 0.4, blue: 0.6)
                                        ],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .cornerRadius(14)
                                .shadow(color: Color(red: 0.6, green: 0.3, blue: 0.9).opacity(0.4), radius: 8, x: 0, y: 4)
                            }
                        }
                        .padding(.horizontal)
                        
                        let itemsForDate = scheduleService.getItemsForDate(selectedDate)
                        
                        if itemsForDate.isEmpty {
                            EmptyScheduleView()
                                .padding(.horizontal)
                        } else {
                            // Grouper par moment de la journée
                            ForEach(TimeOfDay.allCases, id: \.self) { timeOfDay in
                                let itemsForTime = itemsForDate.filter { $0.times.contains(timeOfDay) }
                                
                                if !itemsForTime.isEmpty {
                                    VStack(alignment: .leading, spacing: 8) {
                                        HStack(spacing: 8) {
                                            Text(emojiForTime(timeOfDay))
                                                .font(.system(size: 22))
                                            Image(systemName: timeOfDay.icon)
                                                .foregroundColor(colorForTime(timeOfDay))
                                            Text(timeOfDay.localizedName)
                                                .font(.system(size: 18, weight: .bold))
                                        }
                                        .padding(.horizontal)
                                        .padding(.vertical, 6)
                                        .background(
                                            LinearGradient(
                                                gradient: Gradient(colors: [
                                                    colorForTime(timeOfDay).opacity(0.1),
                                                    colorForTime(timeOfDay).opacity(0.05)
                                                ]),
                                                startPoint: .leading,
                                                endPoint: .trailing
                                            )
                                        )
                                        .cornerRadius(12)
                                        
                                        ForEach(itemsForTime) { item in
                                            CareItemCard(item: item, onToggleNotification: {
                                                Task {
                                                    var updatedItem = item
                                                    updatedItem.notificationEnabled.toggle()
                                                    await scheduleService.updateScheduleItem(updatedItem)
                                                }
                                            }, onDelete: {
                                                Task {
                                                    await scheduleService.removeScheduleItem(item)
                                                }
                                            })
                                            .padding(.horizontal)
                                        }
                                    }
                                }
                            }
                        }
                    }
                    .padding(.top, 8)
                }
                .padding(.vertical)
            }
            .navigationTitle("routine.title".localized)
            .sheet(isPresented: $showAddItem) {
                AddCareItemView(product: nil)
            }
            .onAppear {
                checkNotificationStatus()
            }
        }
    }
    
    private func formattedDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale.current
        formatter.dateFormat = "EEEE d MMMM"
        return formatter.string(from: date).capitalized
    }
    
    private func checkNotificationStatus() {
        Task {
            let status = await notificationService.checkAuthorizationStatus()
            await MainActor.run {
                notificationAuthorized = status == .authorized
            }
        }
    }
    
    // Helper pour obtenir l'emoji selon TimeOfDay
    private func emojiForTime(_ timeOfDay: TimeOfDay) -> String {
        switch timeOfDay {
        case .morning: return "🌅"
        case .noon: return "☀️"
        case .afternoon: return "🌤️"
        case .evening: return "🌆"
        case .night: return "🌙"
        }
    }
    
    // Helper pour obtenir la couleur selon TimeOfDay
    private func colorForTime(_ timeOfDay: TimeOfDay) -> Color {
        switch timeOfDay {
        case .morning: return .orange
        case .noon: return .yellow
        case .afternoon: return .blue
        case .evening: return .purple
        case .night: return Color(red: 0.2, green: 0.2, blue: 0.4)
        }
    }
}

// Vue calendrier simplifiée
struct CalendarView: View {
    @Binding var selectedDate: Date
    @State private var currentMonth = Date()
    
    private let calendar = Calendar.current
    private let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "fr_FR")
        formatter.dateFormat = "MMMM yyyy"
        return formatter
    }()
    
    var body: some View {
        VStack(spacing: 12) {
            // En-tête avec mois et navigation
            HStack {
                Button(action: previousMonth) {
                    Image(systemName: "chevron.left")
                        .foregroundColor(.primary)
                }
                
                Spacer()
                
                Text(dateFormatter.string(from: currentMonth).capitalized)
                    .font(.system(size: 18, weight: .semibold))
                
                Spacer()
                
                Button(action: nextMonth) {
                    Image(systemName: "chevron.right")
                        .foregroundColor(.primary)
                }
            }
            .padding(.horizontal)
            
            // Jours de la semaine
            HStack(spacing: 0) {
                ForEach(["D", "L", "M", "M", "J", "V", "S"], id: \.self) { day in
                    Text(day)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.secondary)
                        .frame(maxWidth: .infinity)
                }
            }
            .padding(.horizontal)
            
            // Grille de dates
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7), spacing: 8) {
                ForEach(daysInMonth, id: \.self) { date in
                    if let date = date {
                        DayButton(
                            date: date,
                            isSelected: calendar.isDate(date, inSameDayAs: selectedDate),
                            isToday: calendar.isDateInToday(date)
                        ) {
                            selectedDate = date
                        }
                    } else {
                        Color.clear
                            .frame(height: 40)
                    }
                }
            }
            .padding(.horizontal)
        }
            .padding(18)
            .background(
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color(.systemGray6),
                        Color(.systemGray6).opacity(0.7)
                    ]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .cornerRadius(18)
            .overlay(
                RoundedRectangle(cornerRadius: 18)
                    .stroke(
                        LinearGradient(
                            gradient: Gradient(colors: [
                                Color(red: 0.6, green: 0.3, blue: 0.9).opacity(0.2),
                                Color(red: 0.9, green: 0.4, blue: 0.6).opacity(0.1)
                            ]),
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1.5
                    )
            )
            .shadow(color: Color(red: 0.6, green: 0.3, blue: 0.9).opacity(0.1), radius: 8, x: 0, y: 4)
    }
    
    private var daysInMonth: [Date?] {
        guard let firstDay = calendar.dateInterval(of: .month, for: currentMonth)?.start else {
            return []
        }
        
        let firstDayWeekday = calendar.component(.weekday, from: firstDay)
        let daysToSubtract = firstDayWeekday - 1
        
        var days: [Date?] = []
        
        // Jours vides avant le premier jour du mois
        for _ in 0..<daysToSubtract {
            days.append(nil)
        }
        
        // Jours du mois
        var currentDate = firstDay
        while calendar.isDate(currentDate, equalTo: firstDay, toGranularity: .month) {
            days.append(currentDate)
            currentDate = calendar.date(byAdding: .day, value: 1, to: currentDate) ?? currentDate
        }
        
        return days
    }
    
    private func previousMonth() {
        if let newMonth = calendar.date(byAdding: .month, value: -1, to: currentMonth) {
            currentMonth = newMonth
        }
    }
    
    private func nextMonth() {
        if let newMonth = calendar.date(byAdding: .month, value: 1, to: currentMonth) {
            currentMonth = newMonth
        }
    }
}

struct DayButton: View {
    let date: Date
    let isSelected: Bool
    let isToday: Bool
    let action: () -> Void
    
    private let calendar = Calendar.current
    
    var body: some View {
        Button(action: action) {
            Text("\(calendar.component(.day, from: date))")
                .font(.system(size: 16, weight: isSelected ? .bold : .regular))
                .foregroundColor(isSelected ? .white : (isToday ? .blue : .primary))
                .frame(width: 40, height: 40)
                .background(
                    Group {
                        if isSelected {
                            LinearGradient(
                                colors: [Color(red: 0.6, green: 0.3, blue: 0.9), Color(red: 0.9, green: 0.3, blue: 0.6)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        } else if isToday {
                            Color.blue.opacity(0.2)
                        } else {
                            Color.clear
                        }
                    }
                )
                .cornerRadius(8)
        }
    }
}

struct RoutineStatCard: View {
    let icon: String
    let title: String
    let value: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 24))
                .foregroundColor(color)
            
            Text(value)
                .font(.system(size: 20, weight: .bold))
            
            Text(title)
                .font(.system(size: 12))
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

struct ViralRoutineStatCard: View {
    let emoji: String
    let icon: String
    let title: String
    let value: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 10) {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            gradient: Gradient(colors: [
                                color.opacity(0.3),
                                color.opacity(0.15)
                            ]),
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 60, height: 60)
                
                Text(emoji)
                    .font(.system(size: 28))
                
                Image(systemName: icon)
                    .foregroundColor(color.opacity(0.4))
                    .font(.system(size: 20, weight: .semibold))
                    .offset(x: 20, y: 20)
            }
            
            Text(value)
                .font(.system(size: 24, weight: .bold))
                .foregroundColor(.primary)
            
            Text(title)
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(16)
        .background(
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(.systemBackground),
                    color.opacity(0.03)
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
                            color.opacity(0.2),
                            color.opacity(0.05)
                        ]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1.5
                )
        )
        .shadow(color: color.opacity(0.15), radius: 8, x: 0, y: 4)
    }
}

struct CareItemCard: View {
    let item: CareScheduleItem
    let onToggleNotification: () -> Void
    let onDelete: () -> Void
    
    var body: some View {
        HStack(spacing: 14) {
            // Icône du type de soin avec emoji
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            gradient: Gradient(colors: [
                                colorForCareType(item.careType).opacity(0.3),
                                colorForCareType(item.careType).opacity(0.15)
                            ]),
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 56, height: 56)
                
                Text(emojiForCareType(item.careType))
                    .font(.system(size: 28))
                
                Image(systemName: item.careType.icon)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(colorForCareType(item.careType).opacity(0.5))
                    .offset(x: 18, y: 18)
            }
            
            // Informations
            VStack(alignment: .leading, spacing: 6) {
                Text(item.productName)
                    .font(.system(size: 17, weight: .bold))
                    .foregroundColor(.primary)
                
                HStack(spacing: 6) {
                    ForEach(item.times, id: \.self) { time in
                        HStack(spacing: 3) {
                            Text(emojiForTimeOfDay(time))
                                .font(.system(size: 11))
                            Text(time.rawValue)
                                .font(.system(size: 11, weight: .medium))
                        }
                        .foregroundColor(.secondary)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 3)
                        .background(colorForTimeOfDay(time).opacity(0.1))
                        .cornerRadius(6)
                    }
                }
                
                // Afficher la récurrence
                HStack(spacing: 4) {
                    Text("🔄")
                        .font(.system(size: 11))
                    Text(recurrenceText(for: item))
                        .font(.system(size: 12, weight: .medium))
                }
                .foregroundColor(.secondary)
                
                if let notes = item.notes, !notes.isEmpty {
                    Text("💬 \(notes)")
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                        .lineLimit(1)
                }
            }
            
            Spacer()
            
            // Toggle notification
            Button(action: onToggleNotification) {
                ZStack {
                    Circle()
                        .fill((item.notificationEnabled ? Color.blue : Color.gray).opacity(0.15))
                        .frame(width: 36, height: 36)
                    
                    Image(systemName: item.notificationEnabled ? "bell.fill" : "bell.slash.fill")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(item.notificationEnabled ? .blue : .gray)
                }
            }
            
            // Supprimer
            Button(action: onDelete) {
                ZStack {
                    Circle()
                        .fill(Color.red.opacity(0.15))
                        .frame(width: 36, height: 36)
                    
                    Image(systemName: "trash.fill")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.red)
                }
            }
        }
        .padding(16)
        .background(
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(.systemBackground),
                    colorForCareType(item.careType).opacity(0.03)
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .cornerRadius(16)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(
                    LinearGradient(
                        gradient: Gradient(colors: [
                            colorForCareType(item.careType).opacity(0.2),
                            colorForCareType(item.careType).opacity(0.05)
                        ]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1.5
                )
        )
        .shadow(color: colorForCareType(item.careType).opacity(0.15), radius: 8, x: 0, y: 4)
    }
    
    private func emojiForTimeOfDay(_ timeOfDay: TimeOfDay) -> String {
        switch timeOfDay {
        case .morning: return "🌅"
        case .noon: return "☀️"
        case .afternoon: return "🌤️"
        case .evening: return "🌆"
        case .night: return "🌙"
        }
    }
    
    private func colorForTimeOfDay(_ timeOfDay: TimeOfDay) -> Color {
        switch timeOfDay {
        case .morning: return .orange
        case .noon: return .yellow
        case .afternoon: return .blue
        case .evening: return .purple
        case .night: return Color(red: 0.2, green: 0.2, blue: 0.4)
        }
    }
    
    private func emojiForCareType(_ careType: CareType) -> String {
        switch careType {
        case .shampoo: return "🧴"
        case .serum: return "💧"
        case .supplement: return "💊"
        case .treatment: return "🔬"
        case .mask: return "✨"
        case .other: return "⚙️"
        }
    }
    
    private func colorForCareType(_ type: CareType) -> Color {
        switch type {
        case .shampoo:
            return .blue
        case .serum:
            return .purple
        case .supplement:
            return .green
        case .treatment:
            return .red
        case .mask:
            return .orange
        case .other:
            return .gray
        }
    }
    
    private func recurrenceText(for item: CareScheduleItem) -> String {
        let dayNames = ["Dim", "Lun", "Mar", "Mer", "Jeu", "Ven", "Sam"]
        
        let sortedDays = item.daysOfWeek.sorted()
        
        // Cas particuliers
        if sortedDays == Array(1...7) {
            return "Tous les jours"
        } else if sortedDays == Array(2...6) {
            return "Lun-Ven"
        } else if sortedDays == [1, 7] {
            return "Weekend"
        } else if sortedDays.count == 1 {
            let dayName = dayNames[sortedDays[0] - 1]
            return dayName
        } else if sortedDays.count <= 3 {
            return sortedDays.map { dayNames[$0 - 1] }.joined(separator: ", ")
        } else {
            return "\(sortedDays.count) jours/semaine"
        }
    }
}

struct EmptyScheduleView: View {
    var body: some View {
        VStack(spacing: 20) {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            gradient: Gradient(colors: [
                                Color(red: 0.6, green: 0.3, blue: 0.9).opacity(0.2),
                                Color(red: 0.9, green: 0.4, blue: 0.6).opacity(0.1)
                            ]),
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 100, height: 100)
                
                Text("📅")
                    .font(.system(size: 60))
            }
            
            Text("routine.empty.title".localized)
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.primary)
            
            Text("routine.empty.description".localized)
                .font(.system(size: 15, weight: .medium))
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 20)
        }
        .padding(.vertical, 50)
        .background(
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(red: 0.6, green: 0.3, blue: 0.9).opacity(0.05),
                    Color(red: 0.9, green: 0.4, blue: 0.6).opacity(0.02)
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .cornerRadius(20)
        .padding(.horizontal)
    }
}

#Preview {
    RoutineView()
}


