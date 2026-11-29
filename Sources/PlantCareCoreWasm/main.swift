import Foundation
import PlantCareCore

print("=== Plant Care Core Demo ===\n")

// Get a species from the database
guard let snakePlant = SpeciesDatabase.find(byId: "snake-plant") else {
    fatalError("Could not find snake plant")
}

print("Species: \(snakePlant.commonName)")
print("Description: \(snakePlant.description ?? "N/A")")
print("Dryness preference: \(snakePlant.drynessPreference.description)\n")

// Create some care history
var history = [CareEvent]()
let calendar = Calendar.current

// Add watering events
for daysAgo in [14, 7] {
    let date = calendar.date(byAdding: .day, value: -daysAgo, to: Date())!
    history.append(CareEvent(
        plantId: "test-plant",
        eventType: .watering,
        timestamp: date,
        soilMoistureBefore: .veryDry,
        soilMoistureAfter: .wet
    ))
}

// Calculate recommendation with current moisture reading
let today = calendar.date(byAdding: .day, value: 0, to: Date())!
let lastWateredDate = history.last!.timestamp

print("Last watered: \(lastWateredDate)")
print("Days since last watering: \(calendar.dateComponents([.day], from: lastWateredDate, to: today).day ?? 0)\n")

// Calculate recommendation
let recommendation = WateringAlgorithm.calculateRecommendation(
    for: snakePlant,
    careHistory: history,
    lastSoilMoistureLevel: .slightlyDry  // We checked with chopstick - slightly dry
)

print("=== Recommendation ===")
print("Needs water now: \(recommendation.needsWaterNow)")
print("Target moisture level: \(recommendation.targetMoistureLevel.description)")
print("Estimated days until watering: \(recommendation.estimatedDaysUntilWatering ?? 0)")
print("Confidence: \(String(format: "%.1f", recommendation.confidence * 100))%")
print("\nReasoning:")
for line in recommendation.reasoning {
    print("- \(line)")
}

// Learn from history (using updated Bayesian signature)
let learningData = PlantLearningAlgorithm.analyzePlant(
    plantId: "test-plant",
    species: snakePlant,
    careHistory: history)
print("\n=== Learning Data ===")
print("Confidence level: \(String(format: "%.1f", learningData.confidenceLevel * 100))%")
print("Event count: \(learningData.eventCount)")
if let optimalInterval = learningData.optimalWateringInterval {
    print("Optimal watering interval: \(optimalInterval) days")
}

// Adjust recommendation with learning
let adjustedRecommendation = PlantLearningAlgorithm.adjustRecommendation(recommendation, with: learningData)
print("\n=== Adjusted Recommendation (with learning) ===")
print("Confidence: \(String(format: "%.1f", adjustedRecommendation.confidence * 100))%")
print("Estimated days until watering: \(adjustedRecommendation.estimatedDaysUntilWatering ?? 0)")
print("\nReasoning:")
for line in adjustedRecommendation.reasoning {
    print("- \(line)")
}
