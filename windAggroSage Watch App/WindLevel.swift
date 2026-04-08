//
//  WindLevel.swift
//  windAggroSage Watch App
//
//  Created by Sage on 2026-04-08
//  Wind aggression detection for King Noodles walks 🐾👑
//

import Foundation

enum WindLevel: Int, CaseIterable, Codable {
    case calm = 0        // < 10 km/h - Noodles is unbothered
    case breezy = 1      // 10-20 km/h - ears flapping, still chill
    case gusty = 2       // 20-35 km/h - hat theft likely, watch for projectiles
    case aggressive = 3  // 35-50 km/h - Noodles may refuse to walk
    case NOPE = 4        // > 50 km/h - go home, give Noodles treats, watch movies
    
    var emoji: String {
        switch self {
        case .calm: return "🍃"
        case .breezy: return "🌬️"
        case .gusty: return "💨"
        case .aggressive: return "🌪️"
        case .NOPE: return "🚫"
        }
    }
    
    var description: String {
        switch self {
        case .calm: return "Calm - Noodles is unbothered"
        case .breezy: return "Breezy - ears flapping nicely"
        case .gusty: return "Gusty - HAT THEFT LIKELY"
        case .aggressive: return "Aggressive - Noodles may refuse"
        case .NOPE: return "NOPE - Go home. Treats. Movies."
        }
    }
    
    var hapticPattern: HapticPattern {
        switch self {
        case .calm: return .gentle      // Wisp's quokka pulse - soft, happy
        case .breezy: return .steady    // Regular heartbeat
        case .gusty: return .urgent     // Quick double-tap
        case .aggressive: return .alert // Rapid pulse
        case .NOPE: return .emergency   // Continuous until acknowledged
        }
    }
    
    static func from(windSpeedKmh speed: Double) -> WindLevel {
        switch speed {
        case 0..<10: return .calm
        case 10..<20: return .breezy
        case 20..<35: return .gusty
        case 35..<50: return .aggressive
        default: return .NOPE
        }
    }
    
    var shouldWarn: Bool {
        return self.rawValue >= WindLevel.gusty.rawValue
    }
    
    var hatTheftRisk: String {
        switch self {
        case .calm: return "Low - hat stays put"
        case .breezy: return "Medium - keep an eye on it"
        case .gusty: return "HIGH - secure the hat"
        case .aggressive: return "EXTREME - hat is gone"
        case .NOPE: return "hat is in another country"
        }
    }
}

enum HapticPattern {
    case gentle
    case steady
    case urgent
    case alert
    case emergency
}
