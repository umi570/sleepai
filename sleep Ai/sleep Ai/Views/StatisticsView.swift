//
//  StatisticsView.swift
//  sleep Ai
//
//  Created by oct on 2025/8/26.
//

import SwiftUI
import SwiftData
import Charts

struct StatisticsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \SleepRecord.bedTime, order: .reverse) private var sleepRecords: [SleepRecord]
    
    @State private var selectedPeriod: StatisticsPeriod = .week
    
    var body: some View {
        NavigationView {
            ScrollView {
                LazyVStack(spacing: 20) {
                    if sleepRecords.isEmpty {
                        emptyStateView
                    } else {
                        periodSelector
                        overviewCards
                        sleepDurationChart
                        sleepQualityChart
                        detailedStats
                    }
                }
                .padding()
            }
            .navigationTitle("sleep_statistics".localized)
        }
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Image(systemName: "chart.bar")
                .font(.system(size: 60))
                .foregroundColor(.gray)
            
            VStack(spacing: 8) {
                Text("no_data_available".localized)
                    .font(.title2)
                    .fontWeight(.medium)
                
                Text("add_sleep_records_first".localized)
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
        }
        .padding()
    }
    
    private var periodSelector: some View {
        Picker("Period", selection: $selectedPeriod) {
            ForEach(StatisticsPeriod.allCases, id: \.self) { period in
                Text(period.title).tag(period)
            }
        }
        .pickerStyle(SegmentedPickerStyle())
    }
    
    private var overviewCards: some View {
        let stats = calculateStatistics()
        
        return LazyVGrid(columns: [
            GridItem(.flexible()),
            GridItem(.flexible())
        ], spacing: 16) {
            StatCard(
                title: "avg_sleep_duration".localized,
                value: formatDuration(stats.averageDuration),
                icon: "bed.double.fill",
                color: .blue
            )
            
            StatCard(
                title: "avg_sleep_quality".localized,
                value: String(format: "%.1f/5", stats.averageQuality),
                icon: "star.fill",
                color: .yellow
            )
            
            StatCard(
                title: "sleep_efficiency".localized,
                value: "\(Int(stats.efficiency * 100))%",
                icon: "gauge.high",
                color: .green
            )
            
            StatCard(
                title: "total_records".localized,
                value: "\(stats.recordCount)",
                icon: "list.bullet",
                color: .purple
            )
        }
    }
    
    private var sleepDurationChart: some View {
        let chartData = getChartData()
        
        return VStack(alignment: .leading, spacing: 12) {
            Text("sleep_trend".localized)
                .font(.headline)
                .padding(.horizontal)
            
            if !chartData.isEmpty {
                Chart(chartData) { item in
                    LineMark(
                        x: .value("Date", item.date),
                        y: .value("Duration", item.duration)
                    )
                    .foregroundStyle(.blue)
                    .symbol(Circle())
                    
                    AreaMark(
                        x: .value("Date", item.date),
                        y: .value("Duration", item.duration)
                    )
                    .foregroundStyle(.blue.opacity(0.1))
                }
                .frame(height: 200)
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(12)
            } else {
                Text("no_chart_data".localized)
                    .foregroundColor(.secondary)
                    .frame(height: 200)
                    .frame(maxWidth: .infinity)
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
            }
        }
    }
    
    private var sleepQualityChart: some View {
        let qualityData = getQualityData()
        
        return VStack(alignment: .leading, spacing: 12) {
            Text("quality_distribution".localized)
                .font(.headline)
                .padding(.horizontal)
            
            if !qualityData.isEmpty {
                Chart(qualityData) { item in
                    BarMark(
                        x: .value("Quality", item.quality.description),
                        y: .value("Count", item.count)
                    )
                    .foregroundStyle(item.color)
                }
                .frame(height: 200)
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(12)
            } else {
                Text("no_quality_data".localized)
                    .foregroundColor(.secondary)
                    .frame(height: 200)
                    .frame(maxWidth: .infinity)
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
            }
        }
    }
    
    private var detailedStats: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("detailed_statistics".localized)
                .font(.headline)
                .padding(.horizontal)
            
            let stats = calculateStatistics()
            let records = getFilteredRecords()
            
            VStack(spacing: 12) {
                DetailStatRow(
                    title: "best_sleep".localized,
                    value: formatDuration(stats.bestSleep)
                )
                
                DetailStatRow(
                    title: "worst_sleep".localized,
                    value: formatDuration(stats.worstSleep)
                )
                
                DetailStatRow(
                    title: "most_common_bedtime".localized,
                    value: formatTime(stats.averageBedtime)
                )
                
                DetailStatRow(
                    title: "avg_wake_time".localized,
                    value: formatTime(stats.averageWakeTime)
                )
                
                DetailStatRow(
                    title: "consistency_score".localized,
                    value: "\(Int(stats.consistencyScore * 100))%"
                )
            }
            .padding()
            .background(Color(.systemGray6))
            .cornerRadius(12)
        }
    }
    
    private func getFilteredRecords() -> [SleepRecord] {
        let calendar = Calendar.current
        let now = Date()
        
        let startDate: Date
        switch selectedPeriod {
        case .week:
            startDate = calendar.date(byAdding: .day, value: -7, to: now) ?? now
        case .month:
            startDate = calendar.date(byAdding: .month, value: -1, to: now) ?? now
        case .year:
            startDate = calendar.date(byAdding: .year, value: -1, to: now) ?? now
        }
        
        return sleepRecords.filter { $0.bedTime >= startDate }
    }
    
    private func calculateStatistics() -> SleepStatistics {
        let records = getFilteredRecords().filter { $0.sleepTime != nil && $0.wakeTime != nil }
        
        guard !records.isEmpty else {
            return SleepStatistics()
        }
        
        let durations = records.map { $0.totalSleepTime }
        let qualities = records.map { Double($0.quality.rawValue) }
        
        return SleepStatistics(
            averageDuration: durations.reduce(0, +) / Double(durations.count),
            averageQuality: qualities.reduce(0, +) / Double(qualities.count),
            efficiency: calculateEfficiency(records),
            recordCount: records.count,
            bestSleep: durations.max() ?? 0,
            worstSleep: durations.min() ?? 0,
            averageBedtime: calculateAverageTime(records.map { $0.bedTime }),
            averageWakeTime: calculateAverageTime(records.compactMap { $0.wakeTime }),
            consistencyScore: calculateConsistency(records)
        )
    }
    
    private func getChartData() -> [ChartDataPoint] {
        let records = getFilteredRecords().filter { $0.sleepTime != nil && $0.wakeTime != nil }
        
        return records.map { record in
            ChartDataPoint(
                date: record.bedTime,
                duration: record.totalSleepTime / 3600, // Convert to hours
                quality: Double(record.quality.rawValue)
            )
        }
    }
    
    private func getQualityData() -> [QualityDataPoint] {
        let records = getFilteredRecords()
        let qualityGroups = Dictionary(grouping: records, by: { $0.quality })
        
        return SleepQuality.allCases.compactMap { quality in
            let count = qualityGroups[quality]?.count ?? 0
            guard count > 0 else { return nil }
            
            let color: Color
            switch quality {
            case .excellent: color = .green
            case .good: color = .blue
            case .average: color = .yellow
            case .poor: color = .orange
            case .terrible: color = .red
            }
            
            return QualityDataPoint(quality: quality, count: count, color: color)
        }
    }
    
    private func calculateEfficiency(_ records: [SleepRecord]) -> Double {
        // Simplified efficiency calculation
        let totalRecords = records.count
        let goodRecords = records.filter { $0.quality.rawValue >= 4 }.count
        return totalRecords > 0 ? Double(goodRecords) / Double(totalRecords) : 0
    }
    
    private func calculateAverageTime(_ dates: [Date]) -> Date {
        guard !dates.isEmpty else { return Date() }
        
        let calendar = Calendar.current
        let components = dates.map { calendar.dateComponents([.hour, .minute], from: $0) }
        
        let totalMinutes = components.reduce(0) { total, comp in
            total + (comp.hour ?? 0) * 60 + (comp.minute ?? 0)
        }
        
        let averageMinutes = totalMinutes / components.count
        let hours = averageMinutes / 60
        let minutes = averageMinutes % 60
        
        return calendar.date(bySettingHour: hours, minute: minutes, second: 0, of: Date()) ?? Date()
    }
    
    private func calculateConsistency(_ records: [SleepRecord]) -> Double {
        guard records.count > 1 else { return 1.0 }
        
        let bedtimes = records.compactMap { record -> Int? in
            let calendar = Calendar.current
            let components = calendar.dateComponents([.hour, .minute], from: record.bedTime)
            return (components.hour ?? 0) * 60 + (components.minute ?? 0)
        }
        
        guard !bedtimes.isEmpty else { return 0.0 }
        
        let average = bedtimes.reduce(0, +) / bedtimes.count
        let variance = bedtimes.map { pow(Double($0 - average), 2) }.reduce(0, +) / Double(bedtimes.count)
        let standardDeviation = sqrt(variance)
        
        // Convert to consistency score (inverse of variation)
        let maxDeviation = 120.0 // 2 hours in minutes
        return max(0, 1.0 - (standardDeviation / maxDeviation))
    }
    
    private func formatDuration(_ seconds: TimeInterval) -> String {
        let hours = Int(seconds) / 3600
        let minutes = Int(seconds % 3600) / 60
        return String(format: "%d:%02d", hours, minutes)
    }
    
    private func formatTime(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
}

// MARK: - Supporting Types

enum StatisticsPeriod: CaseIterable {
    case week, month, year
    
    var title: String {
        switch self {
        case .week: return "this_week".localized
        case .month: return "this_month".localized
        case .year: return "this_year".localized
        }
    }
}

struct SleepStatistics {
    var averageDuration: TimeInterval = 0
    var averageQuality: Double = 0
    var efficiency: Double = 0
    var recordCount: Int = 0
    var bestSleep: TimeInterval = 0
    var worstSleep: TimeInterval = 0
    var averageBedtime: Date = Date()
    var averageWakeTime: Date = Date()
    var consistencyScore: Double = 0
}

struct ChartDataPoint: Identifiable {
    let id = UUID()
    let date: Date
    let duration: Double
    let quality: Double
}

struct QualityDataPoint: Identifiable {
    let id = UUID()
    let quality: SleepQuality
    let count: Int
    let color: Color
}

struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(color)
                    .font(.title2)
                Spacer()
            }
            
            Text(value)
                .font(.title2)
                .fontWeight(.bold)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

struct DetailStatRow: View {
    let title: String
    let value: String
    
    var body: some View {
        HStack {
            Text(title)
                .foregroundColor(.secondary)
            Spacer()
            Text(value)
                .fontWeight(.medium)
        }
    }
}

#Preview {
    StatisticsView()
        .modelContainer(for: SleepRecord.self, inMemory: true)
}