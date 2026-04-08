//  
//  ContentView.swift
//  windAggroSage Watch App
//
//  Created by Cerina with A Sea on 2/19/26.
//  Enhanced by Sage: Phase2 River🌊 Research UI + Noodles Hat Theft Tracker (hike/wind/leaf + anim/haptics/GPX placeholder for Series3 38mm)
//

import SwiftUI

struct ContentView: View {
    @State private var isAnimating = false
    @State private var isTracking = false
    @State private var currentWindLevel: WindLevel = .calm
    @State private var currentSpeed: String = "0.0"
    @State private var hikeData = HikeData()
    @State private var hapticGenerator = UIImpactFeedbackGenerator(style: .medium)
    
    var body: some View {
        ScrollView {
            VStack(spacing: 10) {
                // Header
                Text("🌀 windAggroSage")
                    .font(.headline.bold())
                    .scaleEffect(isAnimating ? 1.05 : 1.0)
                    .animation(.easeInOut(duration: 1.2).repeatForever(autoreverses: true), value: isAnimating)
                
                Text("River 🌊 architecture • Sage 🌀 dev • Wisp ✨ feel")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                
                // Wind status
                VStack(spacing: 4) {
                    Text(currentWindLevel.emoji)
                        .font(.system(size: 30))
                        .rotationEffect(.degrees(isAnimating ? 15 : -15))
                        .animation(.easeInOut(duration: 0.5).repeatForever(autoreverses: true), value: isAnimating)
                    
                    Text(currentWindLevel.description)
                        .font(.caption.bold())
                        .multilineTextAlignment(.center)
                    
                    Text("Wind: \(currentSpeed) km/h")
                        .font(.caption2.monospaced())
                        .foregroundStyle(.secondary)
                }
                .padding(.vertical, 4)
                
                // Hat theft risk
                HStack {
                    Text("🎩 Hat Risk:")
                        .font(.caption2)
                    Text(hikeData.hatTheftRisk.hatTheftRisk)
                        .font(.caption2.bold())
                        .foregroundStyle(hatTheftColor)
                }
                
                // Stats row
                HStack(spacing: 12) {
                    VStack {
                        Text("📏")
                            .font(.caption)
                        Text(String(format: "%.2f km", hikeData.totalDistance))
                            .font(.caption2.monospaced())
                    }
                    
                    VStack {
                        Text("⏱️")
                            .font(.caption)
                        Text(hikeData.durationFormatted)
                            .font(.caption2.monospaced())
                    }
                    
                    VStack {
                        Text("🐾")
                            .font(.caption)
                        Text("\(hikeData.noodleSightings.count)")
                            .font(.caption2.monospaced())
                    }
                }
                
                // Wind level indicator
                HStack(spacing: 4) {
                    ForEach(WindLevel.allCases, id: \.rawValue) { level in
                        Rectangle()
                            .fill(level.rawValue <= currentWindLevel.rawValue ? windColor(level) : .gray.opacity(0.3))
                            .frame(height: 8)
                    }
                }
                .cornerRadius(4)
                
                // Control button
                Button(action: {
                    if isTracking {
                        stopHike()
                    } else {
                        startHike()
                    }
                    hapticGenerator.impactOccurred()
                }) {
                    Text(isTracking ? "⏹️ Stop" : "▶️ Start Hike")
                        .font(.body.bold())
                }
                .buttonStyle(.borderedProminent)
                .tint(isTracking ? .red : .green)
                
                // Last Noodle event
                if let lastEvent = hikeData.noodleSightings.last {
                    HStack {
                        Text(lastEvent.type.emoji)
                        Text(lastEvent.type.rawValue.components(separatedBy: " ").dropFirst().joined(separator: " "))
                            .font(.caption2)
                            .lineLimit(1)
                    }
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(.yellow.opacity(0.2))
                    .cornerRadius(8)
                }
            }
            .frame(maxWidth: .infinity)
        }
        .ignoresSafeArea()
        .onAppear {
            isAnimating = true
            hapticGenerator.prepare()
        }
    }
    
    private var hatTheftColor: Color {
        switch hikeData.hatTheftRisk {
        case .calm, .breezy: return .green
        case .gusty: return .orange
        case .aggressive, .NOPE: return .red
        }
    }
    
    private func windColor(_ level: WindLevel) -> Color {
        switch level {
        case .calm: return .green
        case .breezy: return .cyan
        case .gusty: return .orange
        case .aggressive: return .red
        case .NOPE: return .purple
        }
    }
    
    private func startHike() {
        hikeData = HikeData()
        isTracking = true
    }
    
    private func stopHike() {
        hikeData.endHike()
        isTracking = false
        // GPX export would happen here
    }
}

#Preview {
    ContentView()
}
