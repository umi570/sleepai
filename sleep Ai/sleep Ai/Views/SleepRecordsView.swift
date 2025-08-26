//
//  SleepRecordsView.swift
//  sleep Ai
//
//  Created by oct on 2025/8/26.
//

import SwiftUI
import SwiftData

struct SleepRecordsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \SleepRecord.bedTime, order: .reverse) private var sleepRecords: [SleepRecord]
    @State private var showingAddRecord = false
    @State private var selectedRecord: SleepRecord?
    
    var body: some View {
        NavigationView {
            ZStack {
                if sleepRecords.isEmpty {
                    EmptyRecordsView {
                        showingAddRecord = true
                    }
                } else {
                    recordsList
                }
            }
            .navigationTitle("sleep_record".localized)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingAddRecord = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingAddRecord) {
                AddSleepRecordView()
            }
            .sheet(item: $selectedRecord) { record in
                EditSleepRecordView(record: record)
            }
        }
    }
    
    private var recordsList: some View {
        List {
            if let latestRecord = sleepRecords.first {
                Section {
                    LatestRecordCard(record: latestRecord) {
                        selectedRecord = latestRecord
                    }
                }
                .listRowInsets(EdgeInsets())
                .listRowBackground(Color.clear)
            }
            
            if sleepRecords.count > 1 {
                Section("previous_records".localized) {
                    ForEach(Array(sleepRecords.dropFirst()), id: \.id) { record in
                        SleepRecordRow(record: record) {
                            selectedRecord = record
                        }
                    }
                    .onDelete(perform: deleteRecords)
                }
            }
        }
        .listStyle(InsetGroupedListStyle())
    }
    
    private func deleteRecords(offsets: IndexSet) {
        withAnimation {
            for index in offsets {
                let adjustedIndex = index + 1 // 因为跳过了第一个记录
                if adjustedIndex < sleepRecords.count {
                    modelContext.delete(sleepRecords[adjustedIndex])
                }
            }
        }
    }
}

struct LatestRecordCard: View {
    let record: SleepRecord
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    VStack(alignment: .leading) {
                        Text("last_night_sleep".localized)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        Text(record.formattedSleepDuration)
                            .font(.title)
                            .fontWeight(.bold)
                    }
                    
                    Spacer()
                    
                    VStack(alignment: .trailing) {
                        Text(record.bedTime, format: .dateTime.day().month().weekday(.wide))
                            .font(.caption)
                            .foregroundColor(.secondary)
                        SleepQualityBadge(quality: record.quality)
                    }
                }
                
                HStack(spacing: 20) {
                    SleepTimeInfo(title: "bedtime".localized, 
                                time: record.bedTime, 
                                icon: "bed.double.fill")
                    
                    if let wakeTime = record.wakeTime {
                        SleepTimeInfo(title: "wake_time".localized, 
                                    time: wakeTime, 
                                    icon: "sun.max.fill")
                    }
                }
            }
            .padding()
            .background(
                LinearGradient(
                    gradient: Gradient(colors: [Color.blue.opacity(0.1), Color.purple.opacity(0.1)]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .cornerRadius(16)
            .padding(.horizontal)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct SleepTimeInfo: View {
    let title: String
    let time: Date
    let icon: String
    
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .foregroundColor(.blue)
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

struct SleepQualityBadge: View {
    let quality: SleepQuality
    
    var body: some View {
        Text(quality.description)
            .font(.caption)
            .fontWeight(.medium)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(qualityColor.opacity(0.2))
            .foregroundColor(qualityColor)
            .cornerRadius(8)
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

struct SleepRecordRow: View {
    let record: SleepRecord
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(record.bedTime, format: .dateTime.day().month().weekday(.abbreviated))
                        .font(.subheadline)
                        .fontWeight(.medium)
                    
                    if let sleepTime = record.sleepTime, let wakeTime = record.wakeTime {
                        Text("\(sleepTime, format: .dateTime.hour().minute()) - \(wakeTime, format: .dateTime.hour().minute())")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text(record.formattedSleepDuration)
                        .font(.subheadline)
                        .fontWeight(.medium)
                    
                    SleepQualityBadge(quality: record.quality)
                }
            }
            .padding(.vertical, 4)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct EmptyRecordsView: View {
    let onAddRecord: () -> Void
    
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "bed.double")
                .font(.system(size: 60))
                .foregroundColor(.gray)
            
            VStack(spacing: 8) {
                Text("no_sleep_records".localized)
                    .font(.title2)
                    .fontWeight(.medium)
                
                Text("tap_to_add_record".localized)
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
            
            Button("add_sleep_record".localized) {
                onAddRecord()
            }
            .buttonStyle(.borderedProminent)
        }
        .padding()
    }
}

#Preview {
    SleepRecordsView()
        .modelContainer(for: SleepRecord.self, inMemory: true)
}