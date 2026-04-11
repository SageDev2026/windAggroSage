//
//  WindLevelView.swift
//  windAggroSage Watch App
//
//  Created by Sage on 2026-04-11
//  Reusable wind indicator component for watch face
//

import SwiftUI

struct WindLevelView: View {
    let windLevel: WindLevel
    let windSpeed: Double  // km/h
    
    var body: some View {
        VStack(spacing: 4) {
            // Wind level emoji with animation
            Text(windLevel.emoji)
                .font(.system(size: 30))
                .rotationEffect(.degrees(windLevel == .calm ? 0 : 15))
                .animation(
                    windLevel == .calm ? nil : 
                    .easeInOut(duration: 0.5).repeatForever(autoreverses: true),
                    value: windLevel
                )
            
            // Wind level description
            Text(windLevel.description)
                .font(.caption.bold())
                .multilineTextAlignment(.center)
                .foregroundColor(windLevelColor)
            
            // Wind speed
            Text("Wind: \(String(format: "%.1f", windSpeed)) km/h")
                .font(.caption2.monospaced())
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 4)
    }
    
    private var windLevelColor: Color {
        switch windLevel {
        case .calm: return .green
        case .breezy: return .cyan
        case .gusty: return .orange
        case .aggressive: return .red
        case .NOPE: return .purple
        }
    }
}

// Preview with simulated data
#Preview {
    VStack(spacing: 20) {
        WindLevelView(windLevel: .calm, windSpeed: 2.5)
        WindLevelView(windLevel: .breezy, windSpeed: 12.3)
        WindLevelView(windLevel: .gusty, windSpeed: 22.7)
        WindLevelView(windLevel: .aggressive, windSpeed: 35.1)
        WindLevelView(windLevel: .NOPE, windSpeed: 50.0)
    }
}