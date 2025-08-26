//
//  GoalsView.swift
//  sleep Ai
//
//  Created by oct on 2025/8/26.
//

import SwiftUI
import SwiftData

struct GoalsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var goals: [SleepGoal]
    @Query(sort: \SleepRecord.bedTime, order: .reverse) private var sleepRecords: [SleepRecord]
    
    @State private var showingGoalEditor = false
    
    private var activeGoal: SleepGoal? {
        goals.first { $0.isActive }
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                LazyVStack(spacing: 20) {
                    if let goal = activeGoal {
                        currentGoalSection(goal)
                        progressSection(goal)
                        weeklyProgressSection(goal)
                    } else {
                        noGoalSection
                    }
                    
                    achievementsSection
                }
                .padding()
            }
            .navigationTitle("sleep_goals".localized)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(activeGoal == nil ? "set_goals".localized : "edit".localized) {
                        showingGoalEditor = true
                    }
                }
            }
            .sheet(isPresented: $showingGoalEditor) {
                if let goal = activeGoal {
                    GoalEditorView(goal: goal)
                } else {
                    GoalCreatorView()
                }
            }
        }
    }
    
    @ViewBuilder
    private func currentGoalSection(_ goal: SleepGoal) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("current_goal".localized)
                .font(.headline)
            
            VStack(spacing: 16) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("daily_sleep_target".localized)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        
                        Text(goal.formattedTargetDuration)
                            .font(.title)
                            .fontWeight(.bold)
                            .foregroundColor(.green)
                    }
                    
                    Spacer()
                    
                    Image(systemName: "target")
                        .font(.largeTitle)
                        .foregroundColor(.green)
                }
                .padding()
                .background(
                    LinearGradient(
                        gradient: Gradient(colors: [Color.green.opacity(0.1), Color.mint.opacity(0.1)]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .cornerRadius(16)
                
                HStack(spacing: 20) {
                    GoalTimeInfo(
                        title: "target_bedtime".localized,
                        time: goal.targetBedTime,
                        icon: "bed.double.fill"
                    )
                    
                    GoalTimeInfo(
                        title: "target_wake_time".localized,
                        time: goal.targetWakeTime,
                        icon: "sun.max.fill"
                    )
                }
            }
        }
    }
    
    @ViewBuilder
    private func progressSection(_ goal: SleepGoal) -> some View {
        let progress = calculateProgress(for: goal)
        
        VStack(alignment: .leading, spacing: 16) {
            Text("goal_progress".localized)
                .font(.headline)
            
            VStack(spacing: 16) {
                ProgressCard(
                    title: "this_week".localized,
                    achieved: progress.weekAchieved,
                    total: progress.weekTotal,
                    color: .blue
                )
                
                ProgressCard(
                    title: "this_month".localized,
                    achieved: progress.monthAchieved,
                    total: progress.monthTotal,
                    color: .purple
                )
            }
        }
    }
    
    @ViewBuilder
    private func weeklyProgressSection(_ goal: SleepGoal) -> some View {
        let weeklyData = getWeeklyProgress(for: goal)
        
        VStack(alignment: .leading, spacing: 16) {
            Text("weekly_progress".localized)
                .font(.headline)
            
            HStack(spacing: 8) {
                ForEach(weeklyData.indices, id: \.self) { index in
                    let day = weeklyData[index]
                    DayProgressCircle(
                        dayName: day.dayName,
                        achieved: day.achieved,
                        isToday: day.isToday
                    )
                }
            }
            .padding()
            .background(Color(.systemGray6))
            .cornerRadius(16)
        }
    }
    
    private var noGoalSection: some View {
        VStack(spacing: 20) {
            Image(systemName: "target")
                .font(.system(size: 60))
                .foregroundColor(.gray)
            
            VStack(spacing: 8) {
                Text("no_sleep_goal".localized)
                    .font(.title2)
                    .fontWeight(.medium)
                
                Text("set_goal_description".localized)
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
            
            Button("set_goals".localized) {
                showingGoalEditor = true
            }
            .buttonStyle(.borderedProminent)
        }
        .padding()
    }
    
    private var achievementsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("achievements".localized)
                .font(.headline)
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 16) {
                AchievementCard(
                    title: "consistent_sleeper".localized,
                    description: "7_days_streak".localized,
                    icon: "calendar",
                    color: .orange,
                    isUnlocked: checkConsistentSleeperAchievement()
                )
                
                AchievementCard(
                    title: "early_bird".localized,
                    description: "wake_before_7am".localized,
                    icon: "sunrise.fill",
                    color: .yellow,
                    isUnlocked: checkEarlyBirdAchievement()
                )
                
                AchievementCard(
                    title: "quality_sleeper".localized,
                    description: "excellent_sleep_week".localized,
                    icon: "star.fill",
                    color: .blue,
                    isUnlocked: checkQualitySleeperAchievement()
                )
                
                AchievementCard(
                    title: "goal_crusher".localized,
                    description: "30_days_goal_met".localized,
                    icon: "trophy.fill",
                    color: .purple,
                    isUnlocked: checkGoalCrusherAchievement()
                )
            }
        }
    }
    
    private func calculateProgress(for goal: SleepGoal) -> GoalProgress {
        let calendar = Calendar.current
        let now = Date()
        
        // This week
        let startOfWeek = calendar.dateInterval(of: .weekOfYear, for: now)?.start ?? now
        let weekRecords = sleepRecords.filter { $0.bedTime >= startOfWeek }
        let weekAchieved = weekRecords.filter { meetsGoal($0, goal: goal) }.count
        let weekTotal = calendar.dateComponents([.day], from: startOfWeek, to: now).day ?? 0
        
        // This month
        let startOfMonth = calendar.dateInterval(of: .month, for: now)?.start ?? now
        let monthRecords = sleepRecords.filter { $0.bedTime >= startOfMonth }
        let monthAchieved = monthRecords.filter { meetsGoal($0, goal: goal) }.count
        let monthTotal = calendar.dateComponents([.day], from: startOfMonth, to: now).day ?? 0
        
        return GoalProgress(
            weekAchieved: weekAchieved,
            weekTotal: min(weekTotal, 7),
            monthAchieved: monthAchieved,
            monthTotal: min(monthTotal, 31)
        )
    }
    
    private func getWeeklyProgress(for goal: SleepGoal) -> [DayProgress] {
        let calendar = Calendar.current
        let today = Date()
        
        var weekData: [DayProgress] = []
        
        for i in 0..<7 {
            let date = calendar.date(byAdding: .day, value: i - 6, to: today) ?? today
            let dayName = calendar.shortWeekdaySymbols[calendar.component(.weekday, from: date) - 1]
            
            let dayRecord = sleepRecords.first { record in
                calendar.isDate(record.bedTime, inSameDayAs: date)
            }
            
            let achieved = dayRecord != nil ? meetsGoal(dayRecord!, goal: goal) : false
            let isToday = calendar.isDate(date, inSameDayAs: today)
            
            weekData.append(DayProgress(dayName: dayName, achieved: achieved, isToday: isToday))
        }
        
        return weekData
    }
    
    private func meetsGoal(_ record: SleepRecord, goal: SleepGoal) -> Bool {
        guard let sleepTime = record.sleepTime, let wakeTime = record.wakeTime else { return false }
        
        let duration = wakeTime.timeIntervalSince(sleepTime)
        return duration >= goal.targetSleepDuration * 0.9 // Allow 10% tolerance
    }
    
    // Achievement checks
    private func checkConsistentSleeperAchievement() -> Bool {
        // Check if user has 7 consecutive days of sleep records
        guard sleepRecords.count >= 7 else { return false }
        
        let calendar = Calendar.current
        let last7Days = sleepRecords.prefix(7)
        
        var consecutiveDays = 0
        var lastDate: Date?
        
        for record in last7Days {
            if let lastDate = lastDate {
                let daysBetween = calendar.dateComponents([.day], from: record.bedTime, to: lastDate).day ?? 0
                if daysBetween == 1 {
                    consecutiveDays += 1
                } else {
                    break
                }
            } else {
                consecutiveDays = 1
            }
            lastDate = record.bedTime
        }
        
        return consecutiveDays >= 7
    }
    
    private func checkEarlyBirdAchievement() -> Bool {
        let recentRecords = sleepRecords.prefix(7)
        let earlyWakes = recentRecords.filter { record in
            guard let wakeTime = record.wakeTime else { return false }
            let calendar = Calendar.current
            let hour = calendar.component(.hour, from: wakeTime)
            return hour < 7
        }
        return earlyWakes.count >= 5
    }
    
    private func checkQualitySleeperAchievement() -> Bool {
        let recentRecords = sleepRecords.prefix(7)
        let excellentSleeps = recentRecords.filter { $0.quality == .excellent || $0.quality == .good }
        return excellentSleeps.count >= 5
    }
    
    private func checkGoalCrusherAchievement() -> Bool {
        guard let goal = activeGoal else { return false }
        let recentRecords = sleepRecords.prefix(30)
        let goalMet = recentRecords.filter { meetsGoal($0, goal: goal) }
        return goalMet.count >= 25 // 25 out of 30 days
    }
}

// MARK: - Supporting Views and Types

struct GoalTimeInfo: View {
    let title: String
    let time: Date
    let icon: String
    
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .foregroundColor(.green)
                .font(.caption)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.caption2)
                    .foregroundColor(.secondary)
                Text(time, format: .dateTime.hour().minute())
                    .font(.subheadline)
                    .fontWeight(.medium)
            }
        }
    }
}

struct ProgressCard: View {
    let title: String
    let achieved: Int
    let total: Int
    let color: Color
    
    private var progress: Double {
        total > 0 ? Double(achieved) / Double(total) : 0
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                Spacer()
                
                Text("\(achieved)/\(total)")
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(color)
            }
            
            ProgressView(value: progress)
                .progressViewStyle(LinearProgressViewStyle(tint: color))
            
            Text(String(format: "%.0f%% " + "completed".localized, progress * 100))
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

struct DayProgressCircle: View {
    let dayName: String
    let achieved: Bool
    let isToday: Bool
    
    var body: some View {
        VStack(spacing: 6) {
            ZStack {
                Circle()
                    .fill(isToday ? Color.blue.opacity(0.2) : Color.gray.opacity(0.2))
                    .frame(width: 36, height: 36)
                
                if achieved {
                    Image(systemName: "checkmark")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.green)
                }
                
                if isToday {
                    Circle()
                        .stroke(Color.blue, lineWidth: 2)
                        .frame(width: 36, height: 36)
                }
            }
            
            Text(dayName)
                .font(.caption2)
                .fontWeight(isToday ? .bold : .regular)
                .foregroundColor(isToday ? .blue : .secondary)
        }
    }
}

struct AchievementCard: View {
    let title: String
    let description: String
    let icon: String
    let color: Color
    let isUnlocked: Bool
    
    var body: some View {
        VStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(isUnlocked ? color.opacity(0.2) : Color.gray.opacity(0.2))
                    .frame(width: 50, height: 50)
                
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundColor(isUnlocked ? color : .gray)
            }
            
            VStack(spacing: 4) {
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(isUnlocked ? .primary : .secondary)
                
                Text(description)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(isUnlocked ? color.opacity(0.05) : Color(.systemGray6))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(isUnlocked ? color.opacity(0.3) : Color.clear, lineWidth: 1)
                )
        )
    }
}

struct GoalProgress {
    let weekAchieved: Int
    let weekTotal: Int
    let monthAchieved: Int
    let monthTotal: Int
}

struct DayProgress {
    let dayName: String
    let achieved: Bool
    let isToday: Bool
}

#Preview {
    GoalsView()
        .modelContainer(for: SleepRecord.self, inMemory: true)
}