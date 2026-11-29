import Foundation

/// Core algorithm for calculating watering recommendations
public struct WateringAlgorithm {
    
    /// Calculate a watering recommendation for a plant
    public static func calculateRecommendation(
        for species: PlantSpecies,
        careHistory: [CareEvent],
        lastSoilMoistureLevel: SoilMoistureLevel? = nil
    ) -> WateringRecommendation {
        
        let targetMoisture = getTargetMoisture(for: species.drynessPreference)
        let moistureBelowTarget = lastSoilMoistureLevel.map {
            $0.numericValue < targetMoisture.numericValue
        } ?? false
        let wateringEvents = careHistory.filter { $0.eventType == .watering }
        guard !wateringEvents.isEmpty else {
            var reasoning = ["No watering history found for this plant"]
            if let currentMoisture = lastSoilMoistureLevel {
                reasoning.append("Current moisture is \(currentMoisture.description)")
            }
            reasoning.append(species.drynessPreference.description)
            return WateringRecommendation(
                targetMoistureLevel: targetMoisture,
                confidence: 0.3,
                needsWaterNow: moistureBelowTarget,
                reasoning: reasoning
            )
        }
        
        // Calculate days since last watering
        let lastWatering = wateringEvents.last!
        let calendar = Calendar.current
        let daysSinceLastWatering = calendar.dateComponents([.day], from: lastWatering.timestamp, to: Date()).day ?? 0
        
        if let currentMoisture = lastSoilMoistureLevel, moistureBelowTarget {
            return WateringRecommendation(
                targetMoistureLevel: targetMoisture,
                confidence: 0.8,
                needsWaterNow: true,
                reasoning: [
                    "Current moisture is \(currentMoisture.description)",
                    "Based on species: \(species.drynessPreference.description)"
                ]
            )
        }
        
        // Estimate based on time and species average
        let avgInterval = (species.waterFrequencyDays.lowerBound + species.waterFrequencyDays.upperBound) / 2
        
        return WateringRecommendation(
            targetMoistureLevel: targetMoisture,
            estimatedDaysUntilWatering: max(1, avgInterval - daysSinceLastWatering),
            confidence: 0.6,
            needsWaterNow: false,
            reasoning: [
                "Last watered \(daysSinceLastWatering) days ago",
                "Based on species average: \(avgInterval) days"
            ]
        )
    }
    
    /// Get target moisture level based on dryness preference
    private static func getTargetMoisture(for preference: SoilDrynessPreference) -> SoilMoistureLevel {
        switch preference {
        case .veryDry:
            return .slightlyDry  // Allow to dry significantly before watering
        case .moderateDry:
            return .moderate  // Water when starting to dry out
        case .moderate:
            return .slightlyWet  // Keep fairly moist
        case .consistentlyMoist:
            return .wet  // Always keep moist
        }
    }
}
