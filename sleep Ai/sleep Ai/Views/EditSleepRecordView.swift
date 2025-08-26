//
//  EditSleepRecordView.swift
//  sleep Ai
//
//  Created by oct on 2025/8/26.
//

import SwiftUI
import SwiftData

struct EditSleepRecordView: View {
    @Environment(\.dismiss) private var dismiss
    @Bindable var record: SleepRecord
    
    @State private var showingDeleteAlert = false
    @State private var showingAlert = false
    @State private var alertMessage = ""
    
    private var isValidRecord: Bool {
        if let sleepTime = record.sleepTime, let wakeTime = record.wakeTime {
            return wakeTime > sleepTime
        }
        return true
    }
    
    var body: some View {
        NavigationView {
            Form {
                Section("sleep_times".localized) {
                    DatePicker("bedtime".localized, 
                             selection: $record.bedTime, 
                             displayedComponents: [.date, .hourAndMinute])
                    
                    OptionalDatePickerBinding(
                        title: "sleep_time".localized,
                        selection: $record.sleepTime,
                        displayedComponents: [.hourAndMinute]
                    )
                    
                    OptionalDatePickerBinding(
                        title: "wake_time".localized,
                        selection: $record.wakeTime,
                        displayedComponents: [.hourAndMinute]
                    )
                }
                
                Section("sleep_quality".localized) {
                    QualityPickerBinding(selection: $record.quality)
                }
                
                Section("notes".localized) {
                    TextField("sleep_notes_placeholder".localized, text: $record.notes, axis: .vertical)
                        .lineLimit(3...6)
                }
                
                if let sleepTime = record.sleepTime, let wakeTime = record.wakeTime {
                    Section("summary".localized) {
                        SleepSummaryRow(sleepTime: sleepTime, wakeTime: wakeTime, quality: record.quality)
                    }
                }
                
                Section {
                    Button("delete".localized) {
                        showingDeleteAlert = true
                    }
                    .foregroundColor(.red)
                }
            }
            .navigationTitle("edit_sleep_record".localized)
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
            .alert("confirm_delete".localized, isPresented: $showingDeleteAlert) {
                Button("delete".localized, role: .destructive) {
                    deleteRecord()
                }
                Button("cancel".localized, role: .cancel) { }
            } message: {
                Text("delete_record_message".localized)
            }
            .alert("error_title".localized, isPresented: $showingAlert) {
                Button("confirm".localized) { }
            } message: {
                Text(alertMessage)
            }
        }
    }
    
    private func saveRecord() {
        record.updatedAt = Date()
        dismiss()
    }
    
    private func deleteRecord() {
        record.modelContext?.delete(record)
        dismiss()
    }
}

struct OptionalDatePickerBinding: View {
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
            
            Button(isEnabled ? "done".localized : (selection != nil ? "edit".localized : "set".localized)) {
                isEnabled.toggle()
                if isEnabled && selection == nil {
                    selection = internalDate
                } else if !isEnabled && selection != nil {
                    // Keep the current selection
                }
            }
            .font(.caption)
            .foregroundColor(.blue)
        }
        .onAppear {
            if let selection = selection {
                internalDate = selection
                isEnabled = false
            }
        }
        .onChange(of: selection) { _, newValue in
            if let newValue = newValue {
                internalDate = newValue
                isEnabled = true
            } else {
                isEnabled = false
            }
        }
    }
}

struct QualityPickerBinding: View {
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

#Preview {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: SleepRecord.self, configurations: config)
    let context = container.mainContext
    
    let sampleRecord = SleepRecord(
        bedTime: Date(),
        sleepTime: Calendar.current.date(byAdding: .minute, value: -15, to: Date()),
        wakeTime: Calendar.current.date(byAdding: .hour, value: 8, to: Date()),
        quality: .good,
        notes: "感觉不错"
    )
    context.insert(sampleRecord)
    
    return EditSleepRecordView(record: sampleRecord)
        .modelContainer(container)
}