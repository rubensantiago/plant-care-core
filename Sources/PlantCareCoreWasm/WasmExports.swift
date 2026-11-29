// MARK: - WASI export for recommendation JSON
// This file provides a C‑compatible entry point that can be called from JavaScript (or any WASI runtime).
// It returns a null‑terminated UTF‑8 string containing a minimal JSON representation of the watering recommendation.

import Foundation
import PlantCareCore

@_cdecl("recommendationJSON")
public func recommendationJSON(_ speciesIdPtr: UnsafePointer<CChar>?, _ moistureLevelRaw: Int32) -> UnsafePointer<CChar>? {
    // Guard against a null pointer or unknown species ID
    guard let cStr = speciesIdPtr,
          let species = SpeciesDatabase.find(byId: String(cString: cStr)) else { return nil }

    // Map the raw integer (0‑6) to a SoilMoistureLevel; any out‑of‑range value defaults to .moderate.
    let level = soilMoistureFromRaw(moistureLevelRaw)

    // For this demo we have no care history – just compute based on current moisture.
    let rec = WateringAlgorithm.calculateRecommendation(
        for: species,
        careHistory: [],
        lastSoilMoistureLevel: level)

    // Encode a tiny JSON payload that the JS side can parse.
    struct SimpleRec: Codable {
        var needsWaterNow: Bool
        var currentMoisture: String
        var targetMoisture: String
        var confidence: Double
    }
    let simple = SimpleRec(
        needsWaterNow: rec.needsWaterNow,
        currentMoisture: level.rawValue,
        targetMoisture: rec.targetMoistureLevel.rawValue,
        confidence: rec.confidence)
    let jsonData = try! JSONEncoder().encode(simple)

    // The caller frees the returned C string with the module's allocator.
    let jsonString = String(decoding: jsonData, as: UTF8.self)
    return UnsafePointer(strdup(jsonString))
}

private func soilMoistureFromRaw(_ raw: Int32) -> SoilMoistureLevel {
    switch raw {
    case 0: return .boneDry
    case 1: return .veryDry
    case 2: return .slightlyDry
    case 3: return .moderate
    case 4: return .slightlyWet
    case 5: return .wet
    case 6: return .saturated
    default: return .moderate
    }
}
