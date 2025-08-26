//
//  SleepTimerView.swift
//  sleep Ai
//
//  Created by oct on 2025/8/26.
//

import SwiftUI

struct SleepTimerView: View {
    @Binding var minutes: Int
    @Binding var isPresented: Bool
    
    @State private var selectedMinutes = 30
    @State private var isTimerActive = false
    @State private var remainingTime = 0
    @State private var timer: Timer?
    
    let timerOptions = [5, 10, 15, 20, 30, 45, 60, 90, 120]
    
    var body: some View {
        NavigationView {
            VStack(spacing: 30) {
                if isTimerActive {
                    activeTimerView
                } else {
                    timerSetupView
                }
            }
            .padding()
            .navigationTitle("sleep_timer".localized)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("cancel".localized) {
                        stopTimer()
                        isPresented = false
                    }
                }
                
                if !isTimerActive {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("start_timer".localized) {
                            startTimer()
                        }
                        .disabled(selectedMinutes <= 0)
                    }
                }
            }
        }
        .onAppear {
            selectedMinutes = minutes
        }
    }
    
    private var timerSetupView: some View {
        VStack(spacing: 30) {
            VStack(spacing: 16) {
                Text("select_duration".localized)
                    .font(.title2)
                    .fontWeight(.medium)
                
                Text("timer_description".localized)
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 16) {
                ForEach(timerOptions, id: \.self) { option in
                    TimerOptionButton(
                        minutes: option,
                        isSelected: selectedMinutes == option
                    ) {
                        selectedMinutes = option
                    }
                }
            }
            
            VStack(spacing: 12) {
                Text("selected_duration".localized)
                    .font(.headline)
                
                Text(formatDuration(selectedMinutes))
                    .font(.title)
                    .fontWeight(.bold)
                    .foregroundColor(.blue)
            }
            .padding()
            .background(Color(.systemGray6))
            .cornerRadius(16)
            
            Spacer()
        }
    }
    
    private var activeTimerView: some View {
        VStack(spacing: 40) {
            Spacer()
            
            VStack(spacing: 20) {
                Text("timer_running".localized)
                    .font(.title2)
                    .fontWeight(.medium)
                
                ZStack {
                    Circle()
                        .stroke(Color(.systemGray5), lineWidth: 8)
                        .frame(width: 200, height: 200)
                    
                    Circle()
                        .trim(from: 0, to: progress)
                        .stroke(Color.blue, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                        .frame(width: 200, height: 200)
                        .rotationEffect(.degrees(-90))
                        .animation(.easeInOut(duration: 1), value: progress)
                    
                    VStack {
                        Text(formatTime(remainingTime))
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .monospacedDigit()
                        
                        Text("remaining".localized)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                
                Text("timer_will_stop_sounds".localized)
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
            
            Spacer()
            
            HStack(spacing: 20) {
                Button("stop_timer".localized) {
                    stopTimer()
                    isPresented = false
                }
                .buttonStyle(.bordered)
                .foregroundColor(.red)
                
                Button("add_5_minutes".localized) {
                    addFiveMinutes()
                }
                .buttonStyle(.borderedProminent)
            }
        }
    }
    
    private var progress: Double {
        let total = selectedMinutes * 60
        return total > 0 ? Double(total - remainingTime) / Double(total) : 0
    }
    
    private func startTimer() {
        minutes = selectedMinutes
        remainingTime = selectedMinutes * 60
        isTimerActive = true
        
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            if remainingTime > 0 {
                remainingTime -= 1
            } else {
                timerFinished()
            }
        }
    }
    
    private func stopTimer() {
        timer?.invalidate()
        timer = nil
        isTimerActive = false
        remainingTime = 0
    }
    
    private func addFiveMinutes() {
        remainingTime += 300 // 5 minutes
    }
    
    private func timerFinished() {
        stopTimer()
        // TODO: Stop any playing sounds
        // TODO: Show completion notification
        isPresented = false
    }
    
    private func formatDuration(_ minutes: Int) -> String {
        if minutes < 60 {
            return "\(minutes) \("minutes".localized)"
        } else {
            let hours = minutes / 60
            let remainingMinutes = minutes % 60
            if remainingMinutes == 0 {
                return "\(hours) \("hours".localized)"
            } else {
                return "\(hours) \("hours".localized) \(remainingMinutes) \("minutes".localized)"
            }
        }
    }
    
    private func formatTime(_ seconds: Int) -> String {
        let minutes = seconds / 60
        let seconds = seconds % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}

struct TimerOptionButton: View {
    let minutes: Int
    let isSelected: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 4) {
                Text("\(minutes)")
                    .font(.title2)
                    .fontWeight(.bold)
                
                Text("min")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .frame(height: 60)
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(isSelected ? Color.blue.opacity(0.2) : Color(.systemGray6))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(isSelected ? Color.blue : Color.clear, lineWidth: 2)
                    )
            )
            .foregroundColor(isSelected ? .blue : .primary)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

#Preview {
    SleepTimerView(minutes: .constant(30), isPresented: .constant(true))
}