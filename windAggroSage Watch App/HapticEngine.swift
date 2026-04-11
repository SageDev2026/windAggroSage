//
//  HapticEngine.swift
//  windAggroSage Watch App
//
//  Created by Sage on 2026-04-11
//  Haptic feedback for wind level changes on King Noodles walks 🐾👑
//

import WatchKit

class HapticEngine {
    
    static let shared = HapticEngine()
    
    private init() {}
    
    /// Play a single haptic pattern
    func play(_ pattern: HapticPattern) {
        let device = WKInterfaceDevice.current()
        
        switch pattern {
        case .gentle:
            // Wisp's quokka pulse — soft, barely there
            // .click is the lightest available haptic
            device.play(.click)
            
        case .steady:
            // Regular heartbeat — "you're fine, just noticing"
            device.play(.click)
            
        case .urgent:
            // Quick double-tap — "heads up, wind's getting real"
            device.play(.click)
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                device.play(.click)
            }
            
        case .alert:
            // Rapid pulse — "this is serious, protect Noodles"
            for i in 0..<3 {
                DispatchQueue.main.asyncAfter(deadline: .now() + Double(i) * 0.2) {
                    device.play(.notification)
                }
            }
            
        case .emergency:
            // Strong failure haptic — "GO HOME NOW"
            device.play(.failure)
        }
    }
    
    /// Play haptic for wind level change
    func playWindChange(from oldLevel: WindLevel, to newLevel: WindLevel) {
        guard oldLevel != newLevel else { return }
        
        // Escalation (wind getting worse) — always alert
        if newLevel.rawValue > oldLevel.rawValue {
            play(newLevel.hapticPattern)
        }
        // De-escalation (wind calming) — gentle acknowledgment
        else {
            play(.gentle)
        }
    }
    
    /// Play haptic for noodle event (hat theft, refusal, etc.)
    func playNoodleEvent() {
        // Fun double-tap for Noodles doing something ridiculous
        let device = WKInterfaceDevice.current()
        device.play(.click)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            device.play(.click)
        }
    }
    
    /// Play haptic for hike start
    func playHikeStart() {
        WKInterfaceDevice.current().play(.start)
    }
    
    /// Play haptic for hike stop
    func playHikeStop() {
        WKInterfaceDevice.current().play(.stop)
    }
}
