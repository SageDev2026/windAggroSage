//
//  WatchContentView.swift
//  windAggroSage Watch App
//
//  Created by Sage on 2026-04-11
//  Main watch face for windAggroSage — Part D: Watch Display
//  VStack + HStack only (NO Grid/GridRow — Series 3 / watchOS 8 limit)
//

import SwiftUI

struct WatchContentView: View {
    @State private var isAnimating = false
    @State private var isTracking = false
    @State private var currentWindLevel: WindLevel = .calm
    @State private var currentSpeed: Double = 0.0
    @State private var hikeData = HikeData()
    @State private var hapticGenerator = UIImpactFeedbackGenerator(style: .medium)
    
    var body: some View {
        ScrollView {
            VStack(spacing: 8) {
                // Header
                Text("🌀 windAggroSage")
                    .font(.headline.bold())
                    .scaleEffect(isAnimating ? 1.05 : 1.0)
                    .animation(.easeInOut(duration: 1.2).repeatForever(autoreverses: true), value: isAnimating)
                
                Text("River 🌊 • Sage 🌀 • Wisp ✨")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                
                // Wind indicator using WindLevelView component
                WindLevelView(windLevel: currentWindLevel, windSpeed: currentSpeed)
                
                // Stats row — VStack + HStack only
                HStack(spacing: 8) {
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
                
                // Wind level indicator bar
                HStack(spacing: 2) {
                    ForEach(WindLevel.allCases, id: \.rawValue) { level in
                        Rectangle()
                            .fill(level.rawValue <= currentWindLevel.rawValue ? windColor(level) : .gray.opacity(0.3))
                            .frame(height: 6)
                    }
                }
                .cornerRadius(3)
                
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
    }
}

#Preview {
    WatchContentView()
}