//
//  AddSleepRecordView.swift
//  sleep Ai
//
//  Created by oct on 2025/8/26.
//

import SwiftUI
import SwiftData

struct AddSleepRecordView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    @State private var bedTime = Calendar.current.date(bySettingHour: 23, minute: 0, second: 0, of: Date()) ?? Date()
    @State private var sleepTime: Date?
    @State private var wakeTime: Date?
    @State private var quality: SleepQuality = .average
    @State private var notes = ""
    @State private var showingAlert = false
    @State private var alertMessage = ""
    
    private var isValidRecord: Bool {
        if let sleepTime = sleepTime, let wakeTime = wakeTime {
            return wakeTime > sleepTime
        }
        return true
    }
    
    var body: some View {
        NavigationView {
            Form {
                Section("sleep_times".localized) {
                    DatePicker("bedtime".localized, 
                             selection: $bedTime, 
                             displayedComponents: [.date, .hourAndMinute])
                    
                    OptionalDatePicker(
                        title: "sleep_time".localized,
                        selection: $sleepTime,
                        displayedComponents: [.hourAndMinute]
                    )
                    
                    OptionalDatePicker(
                        title: "wake_time".localized,
                        selection: $wakeTime,
                        displayedComponents: [.hourAndMinute]
                    )
                }
                
                Section("sleep_quality".localized) {
                    QualityPicker(selection: $quality)
                }
                
                Section("notes".localized) {
                    TextField("sleep_notes_placeholder".localized, text: $notes, axis: .vertical)
                        .lineLimit(3...6)
                }
                
                if let sleepTime = sleepTime, let wakeTime = wakeTime {
                    Section("summary".localized) {
                        SleepSummaryRow(sleepTime: sleepTime, wakeTime: wakeTime, quality: quality)
                    }
                }
            }
            .navigationTitle("add_sleep_record".localized)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("cancel".localized) {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .topBarTrailing) {
                    Button("save".localized) {
                        saveRecord()
                    }
                    .disabled(!isValidRecord)
                }
            }
            .alert("error_title".localized, isPresented: $showingAlert) {
                Button("confirm".localized) { }
            } message: {
                Text(alertMessage)
            }
        }
    }
    
    private func saveRecord() {
        let record = SleepRecord(
            bedTime: bedTime,
            sleepTime: sleepTime,
            wakeTime: wakeTime,
            quality: quality,
            notes: notes
        )
        
        modelContext.insert(record)
        
        do {
            try modelContext.save()
            dismiss()
        } catch {
            alertMessage = "error_save_failed".localized
            showingAlert = true
        }
    }
}

struct OptionalDatePicker: View {
    let title: String
    @Binding var selection: Date?
    let displayedComponents: DatePickerComponents
    
    @State private var isEnabled = false
    @State private var internalDate = Date()
    
    var body: some View {
        HStack {
            Text(title)
            Spacer()
            
            if isEnabled {
                DatePicker("", selection: $internalDate, displayedComponents: displayedComponents)
                    .labelsHidden()
                    .onChange(of: internalDate) { _, newValue in
                        selection = newValue
                    }
            }
            
            Button(isEnabled ? "done".localized : "set".localized) {
                isEnabled.toggle()
                if isEnabled {
                    selection = internalDate
                } else {
                    selection = nil
                }
            }
            .font(.caption)
            .foregroundColor(.blue)
        }
        .onAppear {
            if let selection = selection {
                internalDate = selection
                isEnabled = true
            }
        }
    }
}

struct QualityPicker: View {
    @Binding var selection: SleepQuality
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                ForEach(SleepQuality.allCases.reversed(), id: \.self) { quality in
                    QualityOption(
                        quality: quality,
                        isSelected: selection == quality
                    ) {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            selection = quality
                        }
                    }
                }
            }
        }
    }
}

struct QualityOption: View {
    let quality: SleepQuality
    let isSelected: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 6) {
                ZStack {
                    Circle()
                        .fill(qualityColor.opacity(isSelected ? 1.0 : 0.3))
                        .frame(width: 40, height: 40)
                    
                    if isSelected {
                        Image(systemName: "checkmark")
                            .foregroundColor(.white)
                            .font(.system(size: 14, weight: .bold))
                    }
                }
                
                Text(quality.description)
                    .font(.caption2)
                    .foregroundColor(isSelected ? qualityColor : .secondary)
                    .fontWeight(isSelected ? .medium : .regular)
            }
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    private var qualityColor: Color {
        switch quality {
        case .excellent: return .green
        case .good: return .blue
        case .average: return .yellow
        case .poor: return .orange
        case .terrible: return .red
        }
    }
}

struct SleepSummaryRow: View {
    let sleepTime: Date
    let wakeTime: Date
    let quality: SleepQuality
    
    private var duration: TimeInterval {
        wakeTime.timeIntervalSince(sleepTime)
    }
    
    private var formattedDuration: String {
        let hours = Int(duration) / 3600
        let minutes = Int(duration % 3600) / 60
        return "hours_minutes_format".localized(with: hours, minutes)
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("sleep_duration".localized)
                    .foregroundColor(.secondary)
                Spacer()
                Text(formattedDuration)
                    .fontWeight(.medium)
            }
            
            HStack {
                Text("sleep_quality".localized)
                    .foregroundColor(.secondary)
                Spacer()
                Text(quality.description)
                    .fontWeight(.medium)
                    .foregroundColor(qualityColor)
            }
        }
    }
    
    private var qualityColor: Color {
        switch quality {
        case .excellent: return .green
        case .good: return .blue
        case .average: return .yellow
        case .poor: return .orange
        case .terrible: return .red
        }
    }
}

#Preview {
    AddSleepRecordView()
        .modelContainer(for: SleepRecord.self, inMemory: true)
}