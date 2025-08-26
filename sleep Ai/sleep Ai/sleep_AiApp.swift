//
//  sleep_AiApp.swift
//  sleep Ai
//
//  Created by oct on 2025/8/26.
//

import SwiftUI
import SwiftData

@main
struct sleep_AiApp: App {
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            SleepRecord.self,
            HeartRateData.self,
            SleepGoal.self,
            SleepEnvironment.self,
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(sharedModelContainer)
    }
}
