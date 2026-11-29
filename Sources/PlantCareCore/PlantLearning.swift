import Foundation

/// Represents learned patterns for a specific plant
public struct PlantLearningData: Codable {
    public let plantId: String
    public var confidenceLevel: Double
    public var optimalWateringInterval: Int?
    public var thrivingMoistureRange: MoistureRange?
    public let eventCount: Int
    public let lastUpdated: Date
    
    public init(
        plantId: String,
        confidenceLevel: Double = 0.0,
        optimalWateringInterval: Int? = nil,
        thrivingMoistureRange: MoistureRange? = nil,
        eventCount: Int = 0,
        lastUpdated: Date = Date()
    ) {
        self.plantId = plantId
        self.confidenceLevel = confidenceLevel
        self.optimalWateringInterval = optimalWateringInterval
        self.thrivingMoistureRange = thrivingMoistureRange
        self.eventCount = eventCount
        self.lastUpdated = lastUpdated
    }
}

/// Represents a range of moisture levels
public struct MoistureRange: Codable, Hashable {
    public let min: Double
    public let max: Double
    
    public init(min: Double, max: Double) {
        self.min = min
        self.max = max
    }
    
    public func contains(_ value: Double) -> Bool {
        value >= min && value <= max
    }
}

/// Represents watering recommendations
public struct WateringRecommendation: Codable {
    public var targetMoistureLevel: SoilMoistureLevel
    public var estimatedDaysUntilWatering: Int?
    public var confidence: Double
    public var needsWaterNow: Bool
    public var reasoning: [String]
    public let timestamp: Date
    
    public init(
        targetMoistureLevel: SoilMoistureLevel,
        estimatedDaysUntilWatering: Int? = nil,
        confidence: Double = 0.0,
        needsWaterNow: Bool = false,
        reasoning: [String] = [],
        timestamp: Date = Date()
    ) {
        self.targetMoistureLevel = targetMoistureLevel
        self.estimatedDaysUntilWatering = estimatedDaysUntilWatering
        self.confidence = confidence
        self.needsWaterNow = needsWaterNow
        self.reasoning = reasoning
        self.timestamp = timestamp
    }
}

/// Learning algorithm that adjusts recommendations based on care history
public struct PlantLearningAlgorithm {
    
    /// Analyze care history and generate learning data for a plant
    public static func analyzePlant(
        plantId: String,
        species: PlantSpecies,
        careHistory: [CareEvent]
    ) -> PlantLearningData {
        
        let wateringEvents = careHistory.filter { $0.eventType == .watering }
        let thrivingEvents = wateringEvents.filter { 
            $0.outcome == .thriving || $0.outcome == .healthy
        }
        
        // Calculate optimal watering interval using a simple Bayesian update
        var optimalInterval: Int?
        let priorMean = Double((species.waterFrequencyDays.lowerBound + species.waterFrequencyDays.upperBound) / 2)
        let priorWeight: Double = 2.0 // give the species default some weight
        if thrivingEvents.count >= 1 {
            let intervals = calculateIntervals(events: thrivingEvents)
            if !intervals.isEmpty {
                let observedMean = intervals.reduce(0, +) / Double(intervals.count)
                let posterior = (priorWeight * priorMean + Double(intervals.count) * observedMean) / (priorWeight + Double(intervals.count))
                optimalInterval = Int(round(posterior))
            }
        }
        
        // Calculate confidence based on amount of data (same as before)
        let eventCount = careHistory.count
        let confidence: Double
        if eventCount < 3 {
            confidence = 0.2 + (Double(eventCount) * 0.15)
        } else if eventCount < 8 {
            confidence = 0.6
        } else {
            confidence = 0.9
        }
        
        return PlantLearningData(
            plantId: plantId,
            confidenceLevel: confidence,
            optimalWateringInterval: optimalInterval,
            thrivingMoistureRange: nil,
            eventCount: eventCount,
            lastUpdated: Date()
        )
    }
    
    /// Calculate intervals between events
    private static func calculateIntervals(events: [CareEvent]) -> [Double] {
        guard events.count >= 2 else { return [] }
        
        let calendar = Calendar.current
        var intervals = [Double]()
        for i in 1..<events.count {
            let interval = Double(calendar.dateComponents([.day], from: events[i-1].timestamp, to: events[i].timestamp).day ?? 0)
            if interval > 0 {
                intervals.append(interval)
            }
        }
        return intervals
    }
    
    /// Adjust a watering recommendation based on learned data
    public static func adjustRecommendation(
        _ baseRecommendation: WateringRecommendation,
        with learningData: PlantLearningData
    ) -> WateringRecommendation {
        
        guard learningData.eventCount >= 3 else {
            return baseRecommendation
        }
        
        var adjusted = baseRecommendation
        adjusted.confidence = max(baseRecommendation.confidence, learningData.confidenceLevel)
        
        if let optimalInterval = learningData.optimalWateringInterval,
           let estimatedDays = adjusted.estimatedDaysUntilWatering {
            
            let adjustmentFactor = 0.3
            let newEstimate = Int(Double(estimatedDays) * (1 - adjustmentFactor) + 
                                  Double(optimalInterval) * adjustmentFactor)
            adjusted.estimatedDaysUntilWatering = newEstimate
            
            var reasoning = adjusted.reasoning
            reasoning.append("Adjusted based on \(learningData.eventCount) previous waterings")
            if optimalInterval != estimatedDays {
                reasoning.append("Learned optimal interval: \(optimalInterval) days")
            }
            adjusted.reasoning = reasoning
        }
        
        return adjusted
    }
}
