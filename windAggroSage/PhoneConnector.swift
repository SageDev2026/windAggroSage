//
//  PhoneConnector.swift
//  windAggroSage
//
//  Created by Sage on 2026-04-11
//  WCSession bridge: iPhone → Watch communication 🐾👑
//

import Foundation
import WatchConnectivity

/// Sends wind data and events from iPhone to Apple Watch
class PhoneConnector: NSObject, WCSessionDelegate {
    
    static let shared = PhoneConnector()
    
    private var session: WCSession?
    
    private override init() {
        super.init()
    }
    
    /// Activate WCSession — call this from AppDelegate or main view
    func activate() {
        guard WCSession.isSupported() else {
            print("PhoneConnector: WCSession not supported on this device")
            return
        }
        
        session = WCSession.default
        session?.delegate = self
        session?.activate()
        print("PhoneConnector: WCSession activated")
    }
    
    /// Send a wind update to the watch
    func sendWindUpdate(level: String, speedKmh: Double, speedMph: Double) {
        let message: [String: Any] = [
            "type": "windUpdate",
            "windLevel": level,
            "speedKmh": speedKmh,
            "speedMph": speedMph,
            "timestamp": Date().timeIntervalSince1970
        ]
        
        sendMessage(message)
    }
    
    /// Send a noodle event to the watch (hat theft, refusal, etc.)
    func sendNoodleEvent(description: String) {
        let message: [String: Any] = [
            "type": "noodleEvent",
            "description": description,
            "timestamp": Date().timeIntervalSince1970
        ]
        
        sendMessage(message)
    }
    
    /// Send hike status (start/stop)
    func sendHikeStatus(isActive: Bool) {
        let message: [String: Any] = [
            "type": "hikeStatus",
            "isActive": isActive,
            "timestamp": Date().timeIntervalSince1970
        ]
        
        sendMessage(message)
    }
    
    /// Send location update
    func sendLocationUpdate(latitude: Double, longitude: Double) {
        let message: [String: Any] = [
            "type": "locationUpdate",
            "latitude": latitude,
            "longitude": longitude,
            "timestamp": Date().timeIntervalSince1970
        ]
        
        sendMessage(message)
    }
    
    // MARK: - Private
    
    private func sendMessage(_ message: [String: Any]) {
        guard let session = session, session.isReachable else {
            // Watch not reachable — queue for later or use transferUserInfo
            session?.transferUserInfo(message)
            return
        }
        
        session.sendMessage(message, replyHandler: nil) { error in
            print("PhoneConnector: Send failed — \(error.localizedDescription)")
            // Fallback to transferUserInfo
            self.session?.transferUserInfo(message)
        }
    }
    
    // MARK: - WCSessionDelegate
    
    func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {
        if let error = error {
            print("PhoneConnector: Activation error — \(error.localizedDescription)")
        } else {
            print("PhoneConnector: Activation complete — state: \(activationState.rawValue)")
        }
    }
    
    func sessionDidBecomeInactive(_ session: WCSession) {
        print("PhoneConnector: Session inactive")
    }
    
    func sessionDidDeactivate(_ session: WCSession) {
        print("PhoneConnector: Session deactivated — reactivating")
        // Reactivate for watch switching
        WCSession.default.activate()
    }
}
