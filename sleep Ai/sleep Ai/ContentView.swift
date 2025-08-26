//
//  ContentView.swift
//  sleep Ai
//
//  Created by oct on 2025/8/26.
//

import SwiftUI
import SwiftData

enum MainTab: String, CaseIterable {
    case sleepRecords = "sleep_records"
    case assistant = "assistant"
    case statistics = "statistics"
    case goals = "goals"
    case settings = "settings"
    
    var title: String {
        switch self {
        case .sleepRecords: return "tab_sleep_tracker".localized
        case .assistant: return "tab_assistant".localized
        case .statistics: return "tab_statistics".localized
        case .goals: return "tab_goals".localized
        case .settings: return "tab_settings".localized
        }
    }
    
    var systemImage: String {
        switch self {
        case .sleepRecords: return "bed.double.fill"
        case .assistant: return "heart.fill"
        case .statistics: return "chart.bar.fill"
        case .goals: return "target"
        case .settings: return "gearshape.fill"
        }
    }
}

struct ContentView: View {
    @State private var selectedTab: MainTab = .sleepRecords
    
    var body: some View {
        TabView(selection: $selectedTab) {
            // 睡眠记录标签
            Tab(MainTab.sleepRecords.title, 
                systemImage: MainTab.sleepRecords.systemImage,
                value: MainTab.sleepRecords) {
                SleepRecordsView()
            }
            
            // 助眠标签
            Tab(MainTab.assistant.title,
                systemImage: MainTab.assistant.systemImage,
                value: MainTab.assistant) {
                SleepAssistantView()
            }
            
            // 统计分析标签
            Tab(MainTab.statistics.title,
                systemImage: MainTab.statistics.systemImage,
                value: MainTab.statistics) {
                StatisticsView()
            }
            
            // 目标设置标签
            Tab(MainTab.goals.title,
                systemImage: MainTab.goals.systemImage,
                value: MainTab.goals) {
                GoalsView()
            }
            
            // 设置标签
            Tab(MainTab.settings.title,
                systemImage: MainTab.settings.systemImage,
                value: MainTab.settings) {
                SettingsView()
            }
        }
        .tabViewStyle(.sidebarAdaptable)
        .accentColor(.blue)
    }
}

#Preview {
    ContentView()
        .modelContainer(for: SleepRecord.self, inMemory: true)
}
