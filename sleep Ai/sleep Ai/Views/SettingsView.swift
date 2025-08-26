//
//  SettingsView.swift
//  sleep Ai
//
//  Created by oct on 2025/8/26.
//

import SwiftUI
import SwiftData

struct SettingsView: View {
    @Environment(\.modelContext) private var modelContext
    
    @AppStorage("bedtimeReminder") private var bedtimeReminderEnabled = true
    @AppStorage("wakeUpAlarm") private var wakeUpAlarmEnabled = true
    @AppStorage("weeklyReport") private var weeklyReportEnabled = true
    @AppStorage("soundVolume") private var soundVolume: Double = 0.5
    @AppStorage("darkModePreference") private var darkModePreference = "system"
    @AppStorage("userAge") private var userAge = 25
    @AppStorage("userName") private var userName = ""
    
    @State private var showingExportSheet = false
    @State private var showingAboutSheet = false
    @State private var showingDeleteAlert = false
    
    var body: some View {
        NavigationView {
            Form {
                userProfileSection
                notificationSection
                appSettingsSection
                dataSection
                aboutSection
            }
            .navigationTitle("settings".localized)
        }
        .sheet(isPresented: $showingExportSheet) {
            DataExportView()
        }
        .sheet(isPresented: $showingAboutSheet) {
            AboutView()
        }
        .alert("confirm_delete_all".localized, isPresented: $showingDeleteAlert) {
            Button("delete".localized, role: .destructive) {
                deleteAllData()
            }
            Button("cancel".localized, role: .cancel) { }
        } message: {
            Text("delete_all_data_warning".localized)
        }
    }
    
    private var userProfileSection: some View {
        Section("user_profile".localized) {
            HStack {
                Image(systemName: "person.circle.fill")
                    .font(.title2)
                    .foregroundColor(.blue)
                
                VStack(alignment: .leading, spacing: 4) {
                    if userName.isEmpty {
                        Text("tap_to_set_name".localized)
                            .foregroundColor(.secondary)
                    } else {
                        Text(userName)
                            .fontWeight(.medium)
                        Text("age".localized + ": \(userAge)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                
                Spacer()
                
                Button("edit".localized) {
                    // TODO: Show profile editor
                }
                .font(.caption)
                .foregroundColor(.blue)
            }
            .padding(.vertical, 4)
        }
    }
    
    private var notificationSection: some View {
        Section("notifications".localized) {
            NotificationSettingRow(
                icon: "bed.double.fill",
                title: "bedtime_reminder".localized,
                description: "remind_when_bedtime".localized,
                isEnabled: $bedtimeReminderEnabled
            )
            
            NotificationSettingRow(
                icon: "alarm.fill",
                title: "wake_up_alarm".localized,
                description: "smart_alarm_description".localized,
                isEnabled: $wakeUpAlarmEnabled
            )
            
            NotificationSettingRow(
                icon: "chart.bar.fill",
                title: "weekly_report".localized,
                description: "weekly_summary_notification".localized,
                isEnabled: $weeklyReportEnabled
            )
        }
    }
    
    private var appSettingsSection: some View {
        Section("app_settings".localized) {
            HStack {
                Label("dark_mode".localized, systemImage: "moon.fill")
                
                Spacer()
                
                Picker("", selection: $darkModePreference) {
                    Text("system".localized).tag("system")
                    Text("light".localized).tag("light")
                    Text("dark".localized).tag("dark")
                }
                .pickerStyle(MenuPickerStyle())
            }
            
            VStack {
                HStack {
                    Label("sound_volume".localized, systemImage: "speaker.wave.2.fill")
                    Spacer()
                    Text("\(Int(soundVolume * 100))%")
                        .foregroundColor(.secondary)
                        .font(.caption)
                }
                
                HStack {
                    Image(systemName: "speaker.fill")
                        .foregroundColor(.secondary)
                        .font(.caption)
                    
                    Slider(value: $soundVolume, in: 0...1)
                        .accentColor(.blue)
                    
                    Image(systemName: "speaker.wave.3.fill")
                        .foregroundColor(.secondary)
                        .font(.caption)
                }
            }
            .padding(.vertical, 4)
            
            HStack {
                Label("language".localized, systemImage: "globe")
                
                Spacer()
                
                Text("chinese_simplified".localized)
                    .foregroundColor(.secondary)
            }
        }
    }
    
    private var dataSection: some View {
        Section("data_management".localized) {
            Button {
                showingExportSheet = true
            } label: {
                Label("export_sleep_data".localized, systemImage: "square.and.arrow.up")
                    .foregroundColor(.blue)
            }
            
            Button {
                // TODO: Implement data sync
            } label: {
                Label("sync_with_health".localized, systemImage: "heart.fill")
                    .foregroundColor(.green)
            }
            
            Button {
                showingDeleteAlert = true
            } label: {
                Label("delete_all_data".localized, systemImage: "trash.fill")
                    .foregroundColor(.red)
            }
        }
    }
    
    private var aboutSection: some View {
        Section("about".localized) {
            Button {
                showingAboutSheet = true
            } label: {
                Label("about_app".localized, systemImage: "info.circle")
                    .foregroundColor(.blue)
            }
            
            Button {
                // TODO: Open feedback form
            } label: {
                Label("feedback".localized, systemImage: "envelope")
                    .foregroundColor(.blue)
            }
            
            Button {
                // TODO: Open help documentation
            } label: {
                Label("help_support".localized, systemImage: "questionmark.circle")
                    .foregroundColor(.blue)
            }
            
            HStack {
                Label("version".localized, systemImage: "gear")
                
                Spacer()
                
                Text("1.0.0")
                    .foregroundColor(.secondary)
            }
        }
    }
    
    private func deleteAllData() {
        // Delete all sleep records
        let sleepRecordsDescriptor = FetchDescriptor<SleepRecord>()
        if let sleepRecords = try? modelContext.fetch(sleepRecordsDescriptor) {
            for record in sleepRecords {
                modelContext.delete(record)
            }
        }
        
        // Delete all goals
        let goalsDescriptor = FetchDescriptor<SleepGoal>()
        if let goals = try? modelContext.fetch(goalsDescriptor) {
            for goal in goals {
                modelContext.delete(goal)
            }
        }
        
        // Delete all heart rate data
        let heartRateDescriptor = FetchDescriptor<HeartRateData>()
        if let heartRateData = try? modelContext.fetch(heartRateDescriptor) {
            for data in heartRateData {
                modelContext.delete(data)
            }
        }
        
        // Delete all sleep environment data
        let environmentDescriptor = FetchDescriptor<SleepEnvironment>()
        if let environments = try? modelContext.fetch(environmentDescriptor) {
            for environment in environments {
                modelContext.delete(environment)
            }
        }
        
        do {
            try modelContext.save()
        } catch {
            print("Failed to delete data: \(error)")
        }
    }
}

struct NotificationSettingRow: View {
    let icon: String
    let title: String
    let description: String
    @Binding var isEnabled: Bool
    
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
            
            Spacer()
            
            Toggle("", isOn: $isEnabled)
                .labelsHidden()
        }
        .padding(.vertical, 4)
    }
}

struct DataExportView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var exportFormat: ExportFormat = .json
    @State private var includePersonalData = false
    @State private var showingShareSheet = false
    @State private var exportedData: String = ""
    
    var body: some View {
        NavigationView {
            Form {
                Section("export_options".localized) {
                    Picker("format".localized, selection: $exportFormat) {
                        ForEach(ExportFormat.allCases, id: \.self) { format in
                            Text(format.title).tag(format)
                        }
                    }
                    
                    Toggle("include_personal_data".localized, isOn: $includePersonalData)
                }
                
                Section("privacy_note".localized) {
                    Text("export_privacy_description".localized)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Section {
                    Button("export_data".localized) {
                        exportData()
                    }
                    .buttonStyle(.borderedProminent)
                }
            }
            .navigationTitle("export_sleep_data".localized)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("cancel".localized) {
                        dismiss()
                    }
                }
            }
        }
        .sheet(isPresented: $showingShareSheet) {
            ShareSheet(activityItems: [exportedData])
        }
    }
    
    private func exportData() {
        // TODO: Implement actual data export
        exportedData = "Sample exported sleep data..."
        showingShareSheet = true
    }
}

struct AboutView: View {
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            VStack(spacing: 30) {
                VStack(spacing: 16) {
                    Image(systemName: "moon.stars.fill")
                        .font(.system(size: 80))
                        .foregroundColor(.blue)
                    
                    VStack(spacing: 8) {
                        Text("app_name".localized)
                            .font(.title)
                            .fontWeight(.bold)
                        
                        Text("version".localized + " 1.0.0")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                }
                
                VStack(alignment: .leading, spacing: 16) {
                    Text("app_description".localized)
                        .font(.body)
                        .multilineTextAlignment(.center)
                    
                    VStack(alignment: .leading, spacing: 8) {
                        FeatureRow(icon: "bed.double.fill", text: "track_sleep_patterns".localized)
                        FeatureRow(icon: "heart.fill", text: "relaxation_tools".localized)
                        FeatureRow(icon: "chart.bar.fill", text: "detailed_analytics".localized)
                        FeatureRow(icon: "target", text: "personalized_goals".localized)
                    }
                }
                
                Spacer()
                
                VStack(spacing: 8) {
                    Text("made_with_love".localized)
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Text("© 2025 Sleep AI")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            .padding()
            .navigationTitle("about_app".localized)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("done".localized) {
                        dismiss()
                    }
                }
            }
        }
    }
}

struct FeatureRow: View {
    let icon: String
    let text: String
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundColor(.blue)
                .frame(width: 20)
            
            Text(text)
                .font(.subheadline)
        }
    }
}

struct ShareSheet: UIViewControllerRepresentable {
    let activityItems: [Any]
    
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: activityItems, applicationActivities: nil)
    }
    
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

enum ExportFormat: CaseIterable {
    case json, csv
    
    var title: String {
        switch self {
        case .json: return "JSON"
        case .csv: return "CSV"
        }
    }
}

#Preview {
    SettingsView()
        .modelContainer(for: SleepRecord.self, inMemory: true)
}