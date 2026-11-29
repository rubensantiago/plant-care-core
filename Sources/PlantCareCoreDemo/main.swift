// Simple demo executable for PlantCareCore
import Foundation
@testable import PlantCareCore // using @testable to access internal init if needed

func runDemo() {
    var manager = PlantManager()
    let plant = Plant(name: "Demo Plant")
    manager.addPlant(plant)
    let event = CareEvent(
        plantId: plant.id,
        eventType: .watering,
        soilMoistureBefore: .boneDry,
        soilMoistureAfter: .moderate,
        notes: "demo",
        environmentalConditions: nil,
        outcome: .healthy
    )
    manager.recordCareEvent(event)
    
    // Save to temporary file in caches directory
    let tempDir = try! FileManager.default.url(for: .cachesDirectory, in: .userDomainMask, appropriateFor: nil, create: true)
    let path = tempDir.appendingPathComponent("demo_manager.json").path
    try! Persistence.save(manager, to: path)
    let loaded: PlantManager = try! Persistence.load(from: path)
    assert(loaded.plants.count == 1 && loaded.careHistory.count == 1, "Round‑trip failed")
    print("Demo success – round‑trip persisted \(loaded.plants.first!.name)")
}

runDemo()
