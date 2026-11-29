import XCTest
@testable import PlantCareCore

final class PlantCareCoreTests: XCTestCase {
    func testRecommendationUsesMoistureWithoutWateringHistory() throws {
        let species = try XCTUnwrap(SpeciesDatabase.find(byId: "snake-plant"))

        let dry = WateringAlgorithm.calculateRecommendation(
            for: species, careHistory: [], lastSoilMoistureLevel: .veryDry)
        let atTarget = WateringAlgorithm.calculateRecommendation(
            for: species, careHistory: [], lastSoilMoistureLevel: .slightlyDry)
        let wet = WateringAlgorithm.calculateRecommendation(
            for: species, careHistory: [], lastSoilMoistureLevel: .wet)
        let noReading = WateringAlgorithm.calculateRecommendation(for: species, careHistory: [])

        XCTAssertTrue(dry.needsWaterNow)
        XCTAssertFalse(atTarget.needsWaterNow)
        XCTAssertFalse(wet.needsWaterNow)
        XCTAssertFalse(noReading.needsWaterNow)
        XCTAssertEqual(dry.confidence, noReading.confidence)
    }

    func testPersistenceRoundTrip() throws {
        // Create a simple plant manager with one plant and one event
        var manager = PlantManager()
        let plant = Plant(name: "Test Plant")
        manager.addPlant(plant)
        let event = CareEvent(
            plantId: plant.id,
            eventType: .watering,
            soilMoistureBefore: .veryDry,
            soilMoistureAfter: .moderate,
            notes: "test",
            environmentalConditions: nil,
            outcome: .healthy
        )
        manager.recordCareEvent(event)
        
        let fileManager = FileManager.default
        let fileURL = fileManager.temporaryDirectory
            .appendingPathComponent("plant-care-\(UUID().uuidString).json")
        defer { try? fileManager.removeItem(at: fileURL) }
        
        try Persistence.save(manager, to: fileURL.path)
        let loaded: PlantManager = try Persistence.load(from: fileURL.path)
        
        XCTAssertEqual(loaded.plants.count, 1)
        XCTAssertEqual(loaded.careHistory.count, 1)
        XCTAssertEqual(loaded.plants.first?.name, "Test Plant")
    }
}
