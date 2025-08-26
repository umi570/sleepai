//
//  SleepAssistantView.swift
//  sleep Ai
//
//  Created by oct on 2025/8/26.
//

import SwiftUI
import AVFoundation

struct SleepAssistantView: View {
    @State private var isPlaying = false
    @State private var selectedSound: SleepSound?
    @State private var volume: Double = 0.5
    @State private var timer: Timer?
    @State private var timerMinutes = 30
    @State private var showingTimer = false
    
    let sleepSounds = SleepSound.allSounds
    
    var body: some View {
        NavigationView {
            ScrollView {
                LazyVStack(spacing: 20) {
                    headerSection
                    soundsSection
                    meditationSection
                    timerSection
                }
                .padding()
            }
            .navigationTitle("sleep_assistant".localized)
            .sheet(isPresented: $showingTimer) {
                SleepTimerView(minutes: $timerMinutes, isPresented: $showingTimer)
            }
        }
    }
    
    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading) {
                    Text("relaxing_tonight".localized)
                        .font(.title2)
                        .fontWeight(.medium)
                    Text("choose_your_companion".localized)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                Spacer()
                Image(systemName: "moon.stars.fill")
                    .font(.largeTitle)
                    .foregroundColor(.blue)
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
        }
    }
    
    private var soundsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("nature_sounds".localized)
                .font(.headline)
                .padding(.horizontal)
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 16) {
                ForEach(sleepSounds) { sound in
                    SoundCard(
                        sound: sound,
                        isSelected: selectedSound?.id == sound.id,
                        isPlaying: isPlaying && selectedSound?.id == sound.id
                    ) {
                        toggleSound(sound)
                    }
                }
            }
            .padding(.horizontal)
            
            if isPlaying {
                VolumeControl(volume: $volume)
                    .padding(.horizontal)
            }
        }
    }
    
    private var meditationSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("meditation".localized)
                .font(.headline)
                .padding(.horizontal)
            
            VStack(spacing: 12) {
                MeditationCard(
                    title: "breathing_exercise".localized,
                    description: "4_7_8_breathing".localized,
                    icon: "lungs.fill",
                    color: .green
                ) {
                    // Start breathing exercise
                }
                
                MeditationCard(
                    title: "body_scan".localized,
                    description: "progressive_relaxation".localized,
                    icon: "figure.wave",
                    color: .purple
                ) {
                    // Start body scan
                }
                
                MeditationCard(
                    title: "sleep_stories".localized,
                    description: "calming_bedtime_stories".localized,
                    icon: "book.fill",
                    color: .orange
                ) {
                    // Show sleep stories
                }
            }
            .padding(.horizontal)
        }
    }
    
    private var timerSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("sleep_timer".localized)
                .font(.headline)
                .padding(.horizontal)
            
            Button {
                showingTimer = true
            } label: {
                HStack {
                    Image(systemName: "timer")
                        .foregroundColor(.blue)
                    
                    VStack(alignment: .leading) {
                        Text("set_timer".localized)
                            .font(.headline)
                        Text("auto_stop_sounds".localized)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    
                    Spacer()
                    
                    Text("\(timerMinutes) min")
                        .foregroundColor(.blue)
                        .fontWeight(.medium)
                    
                    Image(systemName: "chevron.right")
                        .foregroundColor(.secondary)
                        .font(.caption)
                }
                .padding()
                .background(Color(.systemBackground))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color(.systemGray4), lineWidth: 1)
                )
            }
            .buttonStyle(PlainButtonStyle())
            .padding(.horizontal)
        }
    }
    
    private func toggleSound(_ sound: SleepSound) {
        if selectedSound?.id == sound.id && isPlaying {
            stopSound()
        } else {
            playSound(sound)
        }
    }
    
    private func playSound(_ sound: SleepSound) {
        selectedSound = sound
        isPlaying = true
        // TODO: Implement actual audio playback
    }
    
    private func stopSound() {
        isPlaying = false
        selectedSound = nil
        // TODO: Stop audio playback
    }
}

struct SoundCard: View {
    let sound: SleepSound
    let isSelected: Bool
    let isPlaying: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(sound.color.opacity(0.2))
                        .frame(width: 60, height: 60)
                    
                    if isPlaying {
                        Image(systemName: "pause.fill")
                            .font(.title2)
                            .foregroundColor(sound.color)
                    } else {
                        Image(systemName: sound.icon)
                            .font(.title2)
                            .foregroundColor(sound.color)
                    }
                }
                
                Text(sound.name)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .multilineTextAlignment(.center)
            }
            .padding(.vertical, 16)
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color(.systemBackground))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(isSelected ? sound.color : Color(.systemGray5), lineWidth: isSelected ? 2 : 1)
                    )
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct VolumeControl: View {
    @Binding var volume: Double
    
    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Text("volume".localized)
                    .font(.subheadline)
                    .fontWeight(.medium)
                Spacer()
                Text("\(Int(volume * 100))%")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            HStack {
                Image(systemName: "speaker.fill")
                    .foregroundColor(.secondary)
                    .font(.caption)
                
                Slider(value: $volume, in: 0...1)
                    .accentColor(.blue)
                
                Image(systemName: "speaker.wave.3.fill")
                    .foregroundColor(.secondary)
                    .font(.caption)
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

struct MeditationCard: View {
    let title: String
    let description: String
    let icon: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundColor(color)
                    .frame(width: 30)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.headline)
                        .multilineTextAlignment(.leading)
                    
                    Text(description)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.leading)
                }
                
                Spacer()
                
                Image(systemName: "play.circle.fill")
                    .font(.title)
                    .foregroundColor(color)
            }
            .padding()
            .background(Color(.systemBackground))
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color(.systemGray4), lineWidth: 1)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Sleep Sound Model

struct SleepSound: Identifiable {
    let id = UUID()
    let name: String
    let icon: String
    let color: Color
    let filename: String?
    
    static let allSounds = [
        SleepSound(name: "rain".localized, icon: "cloud.rain.fill", color: .blue, filename: "rain"),
        SleepSound(name: "ocean_waves".localized, icon: "wave.3.right", color: .cyan, filename: "ocean"),
        SleepSound(name: "forest".localized, icon: "leaf.fill", color: .green, filename: "forest"),
        SleepSound(name: "white_noise".localized, icon: "waveform", color: .gray, filename: "whitenoise"),
        SleepSound(name: "campfire".localized, icon: "flame.fill", color: .orange, filename: "campfire"),
        SleepSound(name: "thunderstorm".localized, icon: "cloud.bolt.rain.fill", color: .purple, filename: "thunderstorm")
    ]
}

#Preview {
    SleepAssistantView()
}