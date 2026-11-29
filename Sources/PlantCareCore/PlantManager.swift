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
    
    /// Calculate watering recommendations for a specific plant
    public func calculateRecommendation(for plantId: String) -> WateringRecommendation? {
        guard let _ = plants.first(where: { $0.id == plantId }) else { return nil }
        
        // Get care history for this plant
        _ = careHistory.filter { $0.plantId == plantId } // unused currently
        
        // For now, just use a default recommendation since we need species info
        return WateringRecommendation(
            targetMoistureLevel: .moderate,
            confidence: 0.5,
            needsWaterNow: false,
            reasoning: ["No species information available for this plant"]
        )
    }
}
