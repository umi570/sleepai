//
//  SleepRecord.swift
//  sleep Ai
//
//  Created by oct on 2025/8/26.
//

import Foundation
import SwiftData

// 睡眠质量枚举
enum SleepQuality: Int, CaseIterable, Codable {
    case excellent = 5
    case good = 4
    case average = 3
    case poor = 2
    case terrible = 1
    
    var description: String {
        switch self {
        case .excellent: return "优秀"
        case .good: return "良好"
        case .average: return "一般"
        case .poor: return "较差"
        case .terrible: return "很差"
        }
    }
    
    var color: String {
        switch self {
        case .excellent: return "green"
        case .good: return "blue"
        case .average: return "yellow"
        case .poor: return "orange"
        case .terrible: return "red"
        }
    }
}

// 睡眠阶段枚举
enum SleepPhase: Int, CaseIterable, Codable {
    case awake = 0
    case light = 1
    case deep = 2
    case rem = 3
    
    var description: String {
        switch self {
        case .awake: return "清醒"
        case .light: return "浅睡眠"
        case .deep: return "深睡眠"
        case .rem: return "快速眼动睡眠"
        }
    }
}

// 睡眠记录模型
@Model
final class SleepRecord {
    var id: UUID
    var bedTime: Date
    var sleepTime: Date?
    var wakeTime: Date?
    var quality: SleepQuality
    var notes: String
    var sleepDuration: TimeInterval
    var deepSleepDuration: TimeInterval
    var lightSleepDuration: TimeInterval
    var remSleepDuration: TimeInterval
    var awakeDuration: TimeInterval
    var sleepEfficiency: Double
    var heartRateData: [HeartRateData]?
    var createdAt: Date
    var updatedAt: Date
    
    init(bedTime: Date = Date(),
         sleepTime: Date? = nil,
         wakeTime: Date? = nil,
         quality: SleepQuality = .average,
         notes: String = "") {
        self.id = UUID()
        self.bedTime = bedTime
        self.sleepTime = sleepTime
        self.wakeTime = wakeTime
        self.quality = quality
        self.notes = notes
        self.sleepDuration = 0
        self.deepSleepDuration = 0
        self.lightSleepDuration = 0
        self.remSleepDuration = 0
        self.awakeDuration = 0
        self.sleepEfficiency = 0
        self.heartRateData = []
        self.createdAt = Date()
        self.updatedAt = Date()
    }
    
    // 计算总睡眠时长
    var totalSleepTime: TimeInterval {
        guard let sleepTime = sleepTime, let wakeTime = wakeTime else { return 0 }
        return wakeTime.timeIntervalSince(sleepTime)
    }
    
    // 格式化睡眠时长显示
    var formattedSleepDuration: String {
        let hours = Int(totalSleepTime) / 3600
        let minutes = Int(totalSleepTime % 3600) / 60
        return String(format: "%d小时%02d分钟", hours, minutes)
    }
}

// 心率数据模型
@Model
final class HeartRateData {
    var timestamp: Date
    var heartRate: Int
    var sleepRecord: SleepRecord?
    
    init(timestamp: Date, heartRate: Int, sleepRecord: SleepRecord? = nil) {
        self.timestamp = timestamp
        self.heartRate = heartRate
        self.sleepRecord = sleepRecord
    }
}

// 睡眠目标设置模型
@Model
final class SleepGoal {
    var id: UUID
    var targetBedTime: Date
    var targetWakeTime: Date
    var targetSleepDuration: TimeInterval
    var isActive: Bool
    var createdAt: Date
    var updatedAt: Date
    
    init(targetBedTime: Date, targetWakeTime: Date, targetSleepDuration: TimeInterval = 28800) { // 默认8小时
        self.id = UUID()
        self.targetBedTime = targetBedTime
        self.targetWakeTime = targetWakeTime
        self.targetSleepDuration = targetSleepDuration
        self.isActive = true
        self.createdAt = Date()
        self.updatedAt = Date()
    }
    
    var formattedTargetDuration: String {
        let hours = Int(targetSleepDuration) / 3600
        let minutes = Int(targetSleepDuration % 3600) / 60
        return String(format: "%d小时%02d分钟", hours, minutes)
    }
}

// 睡眠环境设置模型
@Model
final class SleepEnvironment {
    var id: UUID
    var temperature: Double?
    var humidity: Double?
    var noiseLevel: Double?
    var lightLevel: Double?
    var notes: String
    var sleepRecord: SleepRecord?
    var recordedAt: Date
    
    init(temperature: Double? = nil,
         humidity: Double? = nil,
         noiseLevel: Double? = nil,
         lightLevel: Double? = nil,
         notes: String = "",
         sleepRecord: SleepRecord? = nil) {
        self.id = UUID()
        self.temperature = temperature
        self.humidity = humidity
        self.noiseLevel = noiseLevel
        self.lightLevel = lightLevel
        self.notes = notes
        self.sleepRecord = sleepRecord
        self.recordedAt = Date()
    }
}
