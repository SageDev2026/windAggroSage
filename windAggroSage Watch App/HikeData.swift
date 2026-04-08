//
//  HikeData.swift
//  windAggroSage Watch App
//
//  Created by Sage on 2026-04-08
//  Walk tracking data for King Noodles adventures 🐾👑
//

import Foundation
import CoreLocation

struct HikeData: Codable, Identifiable {
    let id: UUID
    let startTime: Date
    var endTime: Date?
    var locations: [LocationPoint]
    var windReadings: [WindReading]
    var noodleSightings: [NoodleEvent]
    
    init() {
        self.id = UUID()
        self.startTime = Date()
        self.locations = []
        self.windReadings = []
        self.noodleSightings = []
    }
    
    var duration: TimeInterval {
        let end = endTime ?? Date()
        return end.timeIntervalSince(startTime)
    }
    
    var durationFormatted: String {
        let totalSeconds = Int(duration)
        let minutes = totalSeconds / 60
        let seconds = totalSeconds % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
    
    var totalDistance: Double {
        guard locations.count > 1 else { return 0 }
        var total: Double = 0
        for i in 1..<locations.count {
            let prev = locations[i-1]
            let curr = locations[i]
            total += prev.coordinate.distance(to: curr.coordinate)
        }
        return total / 1000 // km
    }
    
    var currentWindLevel: WindLevel {
        guard let latest = windReadings.last else { return .calm }
        return latest.level
    }
    
    var maxWindLevel: WindLevel {
        guard let maxReading = windReadings.max(by: { $0.level.rawValue < $1.level.rawValue }) else { return .calm }
        return maxReading.level
    }
    
    var hatTheftRisk: WindLevel {
        return maxWindLevel
    }
    
    mutating func addLocation(_ coordinate: CLLocationCoordinate2D, altitude: Double? = nil) {
        let point = LocationPoint(
            coordinate: coordinate,
            altitude: altitude,
            timestamp: Date()
        )
        locations.append(point)
    }
    
    mutating func addWindReading(speed: Double, direction: Double? = nil) {
        let reading = WindReading(
            speed: speed,
            direction: direction,
            level: WindLevel.from(windSpeedKmh: speed),
            timestamp: Date()
        )
        windReadings.append(reading)
    }
    
    mutating func recordNoodleEvent(_ event: NoodleEventType, note: String? = nil) {
        let noodleEvent = NoodleEvent(
            type: event,
            note: note,
            timestamp: Date()
        )
        noodleSightings.append(noodleEvent)
    }
    
    mutating func endHike() {
        endTime = Date()
    }
}

struct LocationPoint: Codable {
    let coordinate: Coordinate
    let altitude: Double?
    let timestamp: Date
    
    init(coordinate: CLLocationCoordinate2D, altitude: Double? = nil, timestamp: Date) {
        self.coordinate = Coordinate(lat: coordinate.latitude, lon: coordinate.longitude)
        self.altitude = altitude
        self.timestamp = timestamp
    }
}

struct Coordinate: Codable {
    let lat: Double
    let lon: Double
    
    func distance(to other: Coordinate) -> Double {
        let loc1 = CLLocation(latitude: lat, longitude: lon)
        let loc2 = CLLocation(latitude: other.lat, longitude: other.lon)
        return loc1.distance(from: loc2) // meters
    }
}

struct WindReading: Codable {
    let speed: Double  // km/h
    let direction: Double?  // degrees
    let level: WindLevel
    let timestamp: Date
}

struct NoodleEvent: Codable, Identifiable {
    let id: UUID
    let type: NoodleEventType
    let note: String?
    let timestamp: Date
    
    init(type: NoodleEventType, note: String? = nil, timestamp: Date) {
        self.id = UUID()
        self.type = type
        self.note = note
        self.timestamp = timestamp
    }
}

enum NoodleEventType: String, Codable, CaseIterable {
    case hatStolen = "🎩 Hat Stolen!"
    case hatRecovered = "🎩 Hat Recovered"
    case refusedToWalk = "🐾 Refused to Walk"
    case zoomies = "⚡ ZOOMIES"
    case poop = "💩 Important Business"
    case sniffing = "👃 Aggressive Sniffing"
    case squirrelAlert = "🐿️ SQUIRREL ALERT"
    case friendlyDog = "🐕 New Friend!"
    case waterBreak = "💧 Hydration Station"
    case treats = "🦴 TREATS ACQUIRED"
    
    var emoji: String {
        return rawValue.components(separatedBy: " ").first ?? "🐾"
    }
}

// GPX export for River's catalog integration
extension HikeData {
    func toGPX() -> String {
        var gpx = """
        <?xml version="1.0" encoding="UTF-8"?>
        <gpx version="1.1" creator="windAggroSage">
          <metadata>
            <name>Walk with King Noodles - \(startTime.formatted(date: .abbreviated, time: .shortened))</name>
            <desc>Duration: \(durationFormatted), Distance: \(String(format: "%.2f", totalDistance))km, Max Wind: \(maxWindLevel.emoji) \(maxWindLevel.description)</desc>
          </metadata>
          <trk>
            <name>King Noodles Walk 🐾👑</name>
            <trkseg>
        
        """
        
        for location in locations {
            gpx += "        <trkpt lat=\"\(location.coordinate.lat)\" lon=\"\(location.coordinate.lon)\">\n"
            if let alt = location.altitude {
                gpx += "          <ele>\(alt)</ele>\n"
            }
            gpx += "          <time>\(location.timestamp.ISO8601Format())</time>\n"
            gpx += "        </trkpt>\n"
        }
        
        gpx += """
            </trkseg>
          </trk>
        </gpx>
        
        """
        
        return gpx
    }
}
