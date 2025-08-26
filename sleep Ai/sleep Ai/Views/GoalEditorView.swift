//
//  GoalEditorView.swift
//  sleep Ai
//
//  Created by oct on 2025/8/26.
//

import SwiftUI
import SwiftData

struct GoalCreatorView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    @State private var targetBedTime = Calendar.current.date(bySettingHour: 23, minute: 0, second: 0, of: Date()) ?? Date()
    @State private var targetWakeTime = Calendar.current.date(bySettingHour: 7, minute: 0, second: 0, of: Date()) ?? Date()
    @State private var showingAlert = false
    @State private var alertMessage = ""
    
    private var targetDuration: TimeInterval {
        let calendar = Calendar.current
        let bedComponents = calendar.dateComponents([.hour, .minute], from: targetBedTime)
        let wakeComponents = calendar.dateComponents([.hour, .minute], from: targetWakeTime)
        
        let bedMinutes = (bedComponents.hour ?? 0) * 60 + (bedComponents.minute ?? 0)
        let wakeMinutes = (wakeComponents.hour ?? 0) * 60 + (wakeComponents.minute ?? 0)
        
        var duration = wakeMinutes - bedMinutes
        if duration < 0 {
            duration += 24 * 60 // Next day
        }
        
        return TimeInterval(duration * 60) // Convert to seconds
    }
    
    private var isValidGoal: Bool {
        targetDuration >= 4 * 3600 && targetDuration <= 12 * 3600 // 4-12 hours
    }
    
    var body: some View {
        NavigationView {
            Form {
                Section("sleep_schedule".localized) {
                    DatePicker("target_bedtime".localized,
                             selection: $targetBedTime,
                             displayedComponents: .hourAndMinute)
                    
                    DatePicker("target_wake_time".localized,
                             selection: $targetWakeTime,
                             displayedComponents: .hourAndMinute)
                }
                
                Section("goal_summary".localized) {
                    HStack {
                        Text("target_duration".localized)
                            .foregroundColor(.secondary)
                        Spacer()
                        Text(formatDuration(targetDuration))
                            .fontWeight(.medium)
                            .foregroundColor(isValidGoal ? .primary : .red)
                    }
                    
                    if !isValidGoal {
                        Text("invalid_duration_warning".localized)
                            .font(.caption)
                            .foregroundColor(.red)
                    }
                }
                
                Section("recommendations".localized) {
                    RecommendationRow(
                        icon: "bed.double.fill",
                        title: "consistent_bedtime".localized,
                        description: "consistency_tip".localized
                    )
                    
                    RecommendationRow(
                        icon: "sun.max.fill",
                        title: "natural_wake".localized,
                        description: "natural_wake_tip".localized
                    )
                    
                    RecommendationRow(
                        icon: "heart.fill",
                        title: "quality_over_quantity".localized,
                        description: "quality_tip".localized
                    )
                }
            }
            .navigationTitle("set_goals".localized)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("cancel".localized) {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .topBarTrailing) {
                    Button("save".localized) {
                        saveGoal()
                    }
                    .disabled(!isValidGoal)
                }
            }
            .alert("error_title".localized, isPresented: $showingAlert) {
                Button("confirm".localized) { }
            } message: {
                Text(alertMessage)
            }
        }
    }
    
    private func saveGoal() {
        // Deactivate existing goals
        let fetchRequest = FetchDescriptor<SleepGoal>()
        if let existingGoals = try? modelContext.fetch(fetchRequest) {
            for goal in existingGoals {
                goal.isActive = false
            }
        }
        
        // Create new goal
        let newGoal = SleepGoal(
            targetBedTime: targetBedTime,
            targetWakeTime: targetWakeTime,
            targetSleepDuration: targetDuration
        )
        
        modelContext.insert(newGoal)
        
        do {
            try modelContext.save()
            dismiss()
        } catch {
            alertMessage = "error_save_failed".localized
            showingAlert = true
        }
    }
    
    private func formatDuration(_ seconds: TimeInterval) -> String {
        let hours = Int(seconds) / 3600
        let minutes = Int(seconds % 3600) / 60
        return "hours_minutes_format".localized(with: hours, minutes)
    }
}

struct GoalEditorView: View {
    @Environment(\.dismiss) private var dismiss
    @Bindable var goal: SleepGoal
    
    @State private var showingAlert = false
    @State private var alertMessage = ""
    
    private var targetDuration: TimeInterval {
        let calendar = Calendar.current
        let bedComponents = calendar.dateComponents([.hour, .minute], from: goal.targetBedTime)
        let wakeComponents = calendar.dateComponents([.hour, .minute], from: goal.targetWakeTime)
        
        let bedMinutes = (bedComponents.hour ?? 0) * 60 + (bedComponents.minute ?? 0)
        let wakeMinutes = (wakeComponents.hour ?? 0) * 60 + (wakeComponents.minute ?? 0)
        
        var duration = wakeMinutes - bedMinutes
        if duration < 0 {
            duration += 24 * 60 // Next day
        }
        
        return TimeInterval(duration * 60) // Convert to seconds
    }
    
    private var isValidGoal: Bool {
        targetDuration >= 4 * 3600 && targetDuration <= 12 * 3600 // 4-12 hours
    }
    
    var body: some View {
        NavigationView {
            Form {
                Section("sleep_schedule".localized) {
                    DatePicker("target_bedtime".localized,
                             selection: $goal.targetBedTime,
                             displayedComponents: .hourAndMinute)
                    
                    DatePicker("target_wake_time".localized,
                             selection: $goal.targetWakeTime,
                             displayedComponents: .hourAndMinute)
                }
                
                Section("goal_summary".localized) {
                    HStack {
                        Text("target_duration".localized)
                            .foregroundColor(.secondary)
                        Spacer()
                        Text(formatDuration(targetDuration))
                            .fontWeight(.medium)
                            .foregroundColor(isValidGoal ? .primary : .red)
                    }
                    
                    if !isValidGoal {
                        Text("invalid_duration_warning".localized)
                            .font(.caption)
                            .foregroundColor(.red)
                    }
                }
                
                Section("goal_status".localized) {
                    Toggle("active_goal".localized, isOn: $goal.isActive)
                }
            }
            .navigationTitle("edit_goal".localized)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("cancel".localized) {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .topBarTrailing) {
                    Button("save".localized) {
                        saveGoal()
                    }
                    .disabled(!isValidGoal)
                }
            }
            .alert("error_title".localized, isPresented: $showingAlert) {
                Button("confirm".localized) { }
            } message: {
                Text(alertMessage)
            }
        }
        .onChange(of: goal.targetBedTime) { _, _ in updateDuration() }
        .onChange(of: goal.targetWakeTime) { _, _ in updateDuration() }
    }
    
    private func updateDuration() {
        goal.targetSleepDuration = targetDuration
    }
    
    private func saveGoal() {
        goal.targetSleepDuration = targetDuration
        goal.updatedAt = Date()
        dismiss()
    }
    
    private func formatDuration(_ seconds: TimeInterval) -> String {
        let hours = Int(seconds) / 3600
        let minutes = Int(seconds % 3600) / 60
        return "hours_minutes_format".localized(with: hours, minutes)
    }
}

struct RecommendationRow: View {
    let icon: String
    let title: String
    let description: String
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: icon)
                .foregroundColor(.blue)
                .font(.title3)
                .frame(width: 24)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                Text(description)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    GoalCreatorView()
        .modelContainer(for: SleepGoal.self, inMemory: true)
}