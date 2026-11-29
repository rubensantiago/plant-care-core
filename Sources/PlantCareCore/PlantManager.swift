import Foundation

/// Represents a plant in the user's collection
public struct Plant: Identifiable, Codable {
    public let id: String
    public let name: String
    public let speciesId: String?
    
    public init(
        id: String = UUID().uuidString,
        name: String,
        speciesId: String? = nil
    ) {
        self.id = id
        self.name = name
        self.speciesId = speciesId
    }
}

/// Manages collections of plants and their care
public struct PlantManager: Codable {
    private(set) var plants: [Plant]
    private(set) var careHistory: [CareEvent]
    
    public init(plants: [Plant] = [], careHistory: [CareEvent] = []) {
        self.plants = plants
        self.careHistory = careHistory
    }
    
    /// Add a new plant to the collection
    public mutating func addPlant(_ plant: Plant) {
        plants.append(plant)
    }
    
    /// Record a care event
    public mutating func recordCareEvent(_ event: CareEvent) {
        careHistory.append(event)
    }
    
    /// Get all watering events for a specific plant
    public func getWateringHistory(for plantId: String) -> [CareEvent] {
        careHistory.filter { $0.plantId == plantId && $0.eventType == .watering }
    }
    
    /// Get recent watering events (last X days)
    public func getRecentWateringHistory(for plantId: String, days: Int = 30) -> [CareEvent] {
        let cutoffDate = Date().addingTimeInterval(-Double(days * 24 * 60 * 60))
        return getWateringHistory(for: plantId).filter { $0.timestamp >= cutoffDate }
    }
    
    /// Calculate the average time between watering events for a plant
    public func calculateAverageWateringInterval(for plantId: String) -> Int? {
        let wateringEvents = getWateringHistory(for: plantId)
        guard wateringEvents.count >= 2 else { return nil }
        
        // Sort by timestamp
        let sorted = wateringEvents.sorted { $0.timestamp < $1.timestamp }
        
        // Calculate intervals between consecutive events
        var intervals: [Int] = []
        for i in 1..<sorted.count {
            let interval = sorted[i].timestamp.timeIntervalSince(sorted[i-1].timestamp)
            let days = Int(interval / (24 * 60 * 60))
            intervals.append(days)
        }
        
        // If we have at least one interval, return the average
        guard !intervals.isEmpty else { return nil }
        
        let sum = intervals.reduce(0, +)
        return Int(Double(sum) / Double(intervals.count))
    }
    
    /// Calculate watering recommendations for a specific plant
    public func calculateRecommendation(for plantId: String) -> WateringRecommendation? {
        guard let _ = plants.first(where: { $0.id == plantId }) else { return nil }
        
        // For now, just use a default recommendation since we need species info
        return WateringRecommendation(
            targetMoistureLevel: .moderate,
            confidence: 0.5,
            estimatedDaysUntilWatering: nil,
            needsWaterNow: false,
            reasoning: ["No species information available for this plant"]
        )
    }
}