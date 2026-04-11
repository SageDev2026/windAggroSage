//
//  WatchReceiver.swift
//  windAggroSage Watch App
//
//  Created by Sage on 2026-04-11
//  WCSession bridge: receives iPhone → Watch events 🐾👑
//

import Foundation
import WatchConnectivity
import Combine

/// Receives wind data and events from iPhone on Apple Watch
class WatchReceiver: NSObject, WCSessionDelegate, ObservableObject {
    
    static let shared = WatchReceiver()
    
    // MARK: - Published state (binds to SwiftUI)
    @Published var currentWindLevel: String = "calm"
    @Published var currentSpeedKmh: Double = 0.0
    @Published var currentSpeedMph: Double = 0.0
    @Published var lastNoodleEvent: String = "No noodle events yet"
    @Published var isHikeActive: Bool = false
    @Published var phoneLatitude: Double = 0.0
    @Published var phoneLongitude: Double = 0.0
    @Published var lastUpdateTime: Date = Date()
    
    private var session: WCSession?
    
    private override init() {
        super.init()
    }
    
    /// Activate WCSession — call from your App init
    func activate() {
        guard WCSession.isSupported() else {
            print("WatchReceiver: WCSession not supported")
            return
        }
        
        session = WCSession.default
        session?.delegate = self
        session?.activate()
        print("WatchReceiver: WCSession activated")
    }
    
    // MARK: - WCSessionDelegate
    
    func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {
        if let error = error {
            print("WatchReceiver: Activation error — \(error.localizedDescription)")
        } else {
            print("WatchReceiver: Activation complete — state: \(activationState.rawValue)")
        }
    }
    
    /// Receive messages from iPhone
    func session(_ session: WCSession, didReceiveMessage message: [String: Any]) {
        handleMessage(message)
    }
    
    /// Receive messages with reply handler
    func session(_ session: WCSession, didReceiveMessage message: [String: Any], replyHandler: @escaping ([String: Any]) -> Void) {
        handleMessage(message)
        replyHandler(["received": true])
    }
    
    /// Receive userInfo (queued delivery when watch not reachable)
    func session(_ session: WCSession, didReceiveUserInfo userInfo: [String: Any] = [:]) {
        handleMessage(userInfo)
    }
    
    // MARK: - Message handling
    
    private func handleMessage(_ message: [String: Any]) {
        guard let type = message["type"] as? String else {
            print("WatchReceiver: No message type")
            return
        }
        
        DispatchQueue.main.async {
            self.lastUpdateTime = Date()
            
            switch type {
            case "windUpdate":
                self.handleWindUpdate(message)
            case "noodleEvent":
                self.handleNoodleEvent(message)
            case "hikeStatus":
                self.handleHikeStatus(message)
            case "locationUpdate":
                self.handleLocationUpdate(message)
            default:
                print("WatchReceiver: Unknown message type — \(type)")
            }
        }
    }
    
    private func handleWindUpdate(_ message: [String: Any]) {
        if let level = message["windLevel"] as? String {
            currentWindLevel = level
        }
        if let speedKmh = message["speedKmh"] as? Double {
            currentSpeedKmh = speedKmh
        }
        if let speedMph = message["speedMph"] as? Double {
            currentSpeedMph = speedMph
        }
        
        // Trigger haptic for wind change
        if let level = WindLevel.from(string: currentWindLevel) {
            HapticEngine.shared.play(level.hapticPattern)
        }
        
        print("WatchReceiver: Wind update — \(currentWindLevel) at \(currentSpeedKmh) km/h")
    }
    
    private func handleNoodleEvent(_ message: [String: Any]) {
        if let description = message["description"] as? String {
            lastNoodleEvent = description
            HapticEngine.shared.playNoodleEvent()
            print("WatchReceiver: Noodle event — \(description)")
        }
    }
    
    private func handleHikeStatus(_ message: [String: Any]) {
        if let isActive = message["isActive"] as? Bool {
            isHikeActive = isActive
            if isActive {
                HapticEngine.shared.playHikeStart()
            } else {
                HapticEngine.shared.playHikeStop()
            }
            print("WatchReceiver: Hike \(isActive ? "started" : "stopped")")
        }
    }
    
    private func handleLocationUpdate(_ message: [String: Any]) {
        if let lat = message["latitude"] as? Double {
            phoneLatitude = lat
        }
        if let lon = message["longitude"] as? Double {
            phoneLongitude = lon
        }
        print("WatchReceiver: Location — \(phoneLatitude), \(phoneLongitude)")
    }
}

// MARK: - WindLevel string parser

extension WindLevel {
    /// Parse wind level from string (sent via WCSession)
    static func from(string: String) -> WindLevel? {
        switch string.lowercased() {
        case "calm": return .calm
        case "breezy": return .breezy
        case "gusty": return .gusty
        case "aggressive": return .aggressive
        case "nope": return .NOPE
        default: return nil
        }
    }
}
