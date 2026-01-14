//
//  ActivityCalendarView.swift
//  baldapp
//
//  Created on 12/01/2026.
//

import SwiftUI

struct ActivityCalendarView: View {
    @StateObject private var scheduleService = CareScheduleService.shared
    @StateObject private var historyService = AnalysisHistoryService.shared
    @State private var selectedDate = Date()
    @State private var currentMonth = Date()
    
    // Calculer les jours actifs (jours avec des soins planifiés ou analyses)
    private func getActiveDates() -> Set<DateComponents> {
        var activeDates = Set<DateComponents>()
        let calendar = Calendar.current
        
        // Ajouter les dates des analyses
        for analysis in historyService.historyItems {
            let components = calendar.dateComponents([.year, .month, .day], from: analysis.date)
            activeDates.insert(components)
        }
        
        // Ajouter les dates des soins planifiés (simplifié - on marque juste les jours de la semaine configurés)
        // Pour un mois donné, on calcule toutes les dates correspondant aux jours de la semaine
        let monthComponents = calendar.dateComponents([.year, .month], from: currentMonth)
        guard let firstDayOfMonth = calendar.date(from: monthComponents),
              let lastDayOfMonth = calendar.date(byAdding: DateComponents(month: 1, day: -1), to: firstDayOfMonth) else {
            return activeDates
        }
        
        var currentDate = firstDayOfMonth
        while currentDate <= lastDayOfMonth {
            let weekday = calendar.component(.weekday, from: currentDate)
            // Vérifier si un soin est prévu ce jour de la semaine
            if scheduleService.scheduleItems.contains(where: { $0.daysOfWeek.contains(weekday) }) {
                let components = calendar.dateComponents([.year, .month, .day], from: currentDate)
                activeDates.insert(components)
            }
            guard let nextDate = calendar.date(byAdding: .day, value: 1, to: currentDate) else { break }
            currentDate = nextDate
        }
        
        return activeDates
    }
    
    private func getItemsForDate(_ date: Date) -> [CareScheduleItem] {
        return scheduleService.getItemsForDate(date)
    }
    
    private func getAnalysisForDate(_ date: Date) -> AnalysisHistoryItem? {
        let calendar = Calendar.current
        return historyService.historyItems.first { analysis in
            calendar.isDate(analysis.date, inSameDayAs: date)
        }
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // En-tête avec mois
                    HStack {
                        Button(action: {
                            currentMonth = Calendar.current.date(byAdding: .month, value: -1, to: currentMonth) ?? currentMonth
                        }) {
                            Image(systemName: "chevron.left")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(.primary)
                        }
                        
                        Spacer()
                        
                        Text(monthYearFormatter.string(from: currentMonth))
                            .font(.system(size: 22, weight: .bold))
                            .foregroundColor(.primary)
                        
                        Spacer()
                        
                        Button(action: {
                            currentMonth = Calendar.current.date(byAdding: .month, value: 1, to: currentMonth) ?? currentMonth
                        }) {
                            Image(systemName: "chevron.right")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(.primary)
                        }
                    }
                    .padding(.horizontal)
                    
                    // Calendrier
                    ActivityCalendarGrid(
                        selectedDate: $selectedDate,
                        currentMonth: currentMonth,
                        activeDates: getActiveDates()
                    )
                    .padding(.horizontal)
                    
                    // Statistiques du mois
                    HStack(spacing: 16) {
                        StatBox(
                            emoji: "✅",
                            title: "activity.stats.completed".localized,
                            value: "\(getCompletedTreatmentsCount())"
                        )
                        StatBox(
                            emoji: "📅",
                            title: "activity.stats.activeDays".localized,
                            value: "\(getActiveDaysInMonth())"
                        )
                        StatBox(
                            emoji: "📸",
                            title: "activity.stats.analyses".localized,
                            value: "\(getAnalysesInMonth())"
                        )
                    }
                    .padding(.horizontal)
                    
                    // Détails du jour sélectionné
                    VStack(alignment: .leading, spacing: 16) {
                        Text(dateFormatter.string(from: selectedDate))
                            .font(.system(size: 20, weight: .bold))
                            .padding(.horizontal)
                        
                        // Analyses du jour
                        if let analysis = getAnalysisForDate(selectedDate) {
                            AnalysisDayCard(analysis: analysis)
                                .padding(.horizontal)
                        }
                        
                        // Soins du jour
                        let itemsForDate = getItemsForDate(selectedDate)
                        if !itemsForDate.isEmpty {
                            VStack(alignment: .leading, spacing: 12) {
                                Text("activity.treatments.title".localized)
                                    .font(.system(size: 18, weight: .semibold))
                                    .padding(.horizontal)
                                
                                ForEach(itemsForDate) { item in
                                    TreatmentDayCard(item: item)
                                        .padding(.horizontal)
                                }
                            }
                        } else {
                            EmptyDayView()
                                .padding(.horizontal)
                        }
                    }
                    .padding(.vertical)
                }
                .padding(.vertical)
            }
            .navigationTitle("activity.title".localized)
            .navigationBarTitleDisplayMode(.inline)
        }
    }
    
    private var monthYearFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.locale = Locale.current
        formatter.dateFormat = "MMMM yyyy"
        return formatter
    }
    
    private var dateFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.locale = Locale.current
        formatter.dateFormat = "EEEE d MMMM"
        return formatter
    }
    
    private func getCompletedTreatmentsCount() -> Int {
        let calendar = Calendar.current
        return scheduleService.scheduleItems.filter { item in
            calendar.isDate(selectedDate, equalTo: Date(), toGranularity: .month)
        }.count
    }
    
    private func getActiveDaysInMonth() -> Int {
        let calendar = Calendar.current
        let activeDates = getActiveDates()
        return activeDates.filter { components in
            components.year == calendar.component(.year, from: currentMonth) &&
            components.month == calendar.component(.month, from: currentMonth)
        }.count
    }
    
    private func getAnalysesInMonth() -> Int {
        let calendar = Calendar.current
        return historyService.historyItems.filter { analysis in
            calendar.isDate(analysis.date, equalTo: currentMonth, toGranularity: .month)
        }.count
    }
}

struct ActivityCalendarGrid: View {
    @Binding var selectedDate: Date
    let currentMonth: Date
    let activeDates: Set<DateComponents>
    
    private var calendar: Calendar {
        Calendar.current
    }
    
    private var monthDays: [Date] {
        guard let monthInterval = calendar.dateInterval(of: .month, for: currentMonth) else {
            return []
        }
        
        let firstDayOfMonth = monthInterval.start
        let firstWeekday = calendar.component(.weekday, from: firstDayOfMonth)
        let daysToSubtract = (firstWeekday - calendar.firstWeekday + 7) % 7
        
        guard let startDate = calendar.date(byAdding: .day, value: -daysToSubtract, to: firstDayOfMonth) else {
            return []
        }
        
        var days: [Date] = []
        var currentDate = startDate
        
        for _ in 0..<42 {
            days.append(currentDate)
            guard let nextDate = calendar.date(byAdding: .day, value: 1, to: currentDate) else {
                break
            }
            currentDate = nextDate
        }
        
        return days
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // En-têtes des jours de la semaine
            HStack(spacing: 0) {
                ForEach(["S", "M", "T", "W", "T", "F", "S"], id: \.self) { day in
                    Text(day)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.secondary)
                        .frame(maxWidth: .infinity)
                }
            }
            .padding(.bottom, 8)
            
            // Grille du calendrier
            let columns = Array(repeating: GridItem(.flexible(), spacing: 0), count: 7)
            LazyVGrid(columns: columns, spacing: 8) {
                ForEach(monthDays, id: \.self) { date in
                    ActivityDayView(
                        date: date,
                        isSelected: calendar.isDate(date, inSameDayAs: selectedDate),
                        isActive: isActive(date),
                        isCurrentMonth: calendar.isDate(date, equalTo: currentMonth, toGranularity: .month),
                        onTap: {
                            selectedDate = date
                        }
                    )
                }
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(16)
    }
    
    private func isActive(_ date: Date) -> Bool {
        let components = calendar.dateComponents([.year, .month, .day], from: date)
        return activeDates.contains(components)
    }
}

struct ActivityDayView: View {
    let date: Date
    let isSelected: Bool
    let isActive: Bool
    let isCurrentMonth: Bool
    let onTap: () -> Void
    
    private var calendar: Calendar {
        Calendar.current
    }
    
    private var dayNumber: Int {
        calendar.component(.day, from: date)
    }
    
    var body: some View {
        Button(action: onTap) {
            ZStack {
                Circle()
                    .fill(isSelected ? Color(red: 0.6, green: 0.3, blue: 0.9) : Color.clear)
                    .frame(width: 36, height: 36)
                
                Text("\(dayNumber)")
                    .font(.system(size: 16, weight: isSelected ? .bold : .regular))
                    .foregroundColor(
                        isSelected ? .white :
                        isCurrentMonth ? .primary : .secondary
                    )
            }
            .overlay(
                Circle()
                    .stroke(isActive && !isSelected ? Color(red: 0.6, green: 0.3, blue: 0.9) : Color.clear, lineWidth: 2)
                    .frame(width: 36, height: 36)
            )
        }
        .frame(height: 44)
    }
}

struct StatBox: View {
    let emoji: String
    let title: String
    let value: String
    
    var body: some View {
        VStack(spacing: 8) {
            Text(emoji)
                .font(.system(size: 32))
            Text(value)
                .font(.system(size: 24, weight: .bold))
            Text(title)
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

struct AnalysisDayCard: View {
    let analysis: AnalysisHistoryItem
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("📸")
                    .font(.system(size: 24))
                Text("activity.analysis.title".localized)
                    .font(.system(size: 18, weight: .semibold))
                Spacer()
                    Text("activity.globalScore".localized(analysis.globalScore))
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.blue)
            }
            
            Text("activity.analysis.date".localized(analysis.dateFormatted))
                .font(.system(size: 14))
                .foregroundColor(.secondary)
        }
        .padding()
        .background(Color.blue.opacity(0.1))
        .cornerRadius(12)
    }
}

struct TreatmentDayCard: View {
    let item: CareScheduleItem
    
    var body: some View {
        HStack(spacing: 12) {
            Circle()
                .fill(Color(red: 0.6, green: 0.3, blue: 0.9).opacity(0.2))
                .frame(width: 44, height: 44)
                .overlay(
                    Image(systemName: item.careType.icon)
                        .foregroundColor(Color(red: 0.6, green: 0.3, blue: 0.9))
                )
            
            VStack(alignment: .leading, spacing: 4) {
                Text(item.productName)
                    .font(.system(size: 16, weight: .semibold))
                
                HStack(spacing: 8) {
                    ForEach(item.times, id: \.self) { time in
                        Text(time.localizedName)
                            .font(.system(size: 12))
                            .foregroundColor(.secondary)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color(.systemGray6))
                            .cornerRadius(8)
                    }
                }
            }
            
            Spacer()
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.05), radius: 4, x: 0, y: 2)
    }
}

struct EmptyDayView: View {
    var body: some View {
        VStack(spacing: 12) {
            Text("📅")
                .font(.system(size: 48))
            Text("activity.empty.title".localized)
                .font(.system(size: 16, weight: .semibold))
            Text("activity.empty.desc".localized)
                .font(.system(size: 14))
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 40)
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

#Preview {
    ActivityCalendarView()
}

