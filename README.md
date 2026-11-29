# Plant Care Core

Platform-agnostic Swift library for managing plant care with smart watering recommendations.

## Overview

This library provides core functionality for:
- **Plant species management** - Database of common plants with care requirements
- **Soil moisture modeling** - Manual assessment levels (no sensors needed)
- **Smart watering algorithm** - Calculates when plants need water based on species and history
- **Learning system** - Adjusts recommendations based on your actual care patterns
- **Watering history tracking** - Records and analyzes watering events for better plant care insights

## Architecture

```
PlantCareCore/
├── SoilMoisture.swift          # Moisture level enum and dryness preferences
├── PlantSpecies.swift          # Species database and care requirements
├── CareEvent.swift             # Data structures for care history
├── WateringAlgorithm.swift     # Core watering recommendation logic
├── PlantLearning.swift         # Learning from care history
└── PlantManager.swift          # High-level plant management API
```

## Key Concepts

### Soil Moisture Levels (1-7 scale)
| Level | Description |
|-------|-------------|
| 1 - Bone Dry | Completely dry, pot feels very light |
| 2 - Very Dry | Dry to touch, pulls away from sides |
| 3 - Slightly Dry | Top inch dry, moist below |
| 4 - Moderate | Evenly moist |
| 5 - Slightly Wet | Clearly moist, holds shape |
| 6 - Wet | Very damp, may drip |
| 7 - Saturated | Standing water present |

### Dryness Preferences
- **very-dry** - Cacti, succulents, snake plants (dry completely between waterings)
- **moderate-dry** - Pothos, monstera, ZZ plants (dry somewhat between waterings)
- **moderate** - Many tropicals (consistently moist)
- **consistently-moist** - Ferns, calatheas (always keep moist)

## Usage Example

```swift
import PlantCareCore

// Get a plant species
let pothos = SpeciesDatabase.find(byId: "pothos")!

// Create care history
var careHistory = [CareEvent]()
careHistory.append(CareEvent(
    plantId: "my-pothos",
    eventType: .watering,
    timestamp: Date(),
    soilMoistureBefore: .veryDry,
    soilMoistureAfter: .wet,
    outcome: .healthy
))

// Calculate recommendation
let recommendation = WateringAlgorithm.calculateRecommendation(
    for: pothos,
    careHistory: careHistory,
    lastSoilMoistureLevel: .moderate
)

print("Needs water now: \(recommendation.needsWaterNow)")
print("Confidence: \(recommendation.confidence)")

// Learn from history
let learningData = PlantLearningAlgorithm.analyzePlant(
    plantId: "my-pothos",
    careHistory: careHistory
)
```

## Platform Integration

The core library is designed to be:
- **Framework agnostic** - No UIKit, SwiftUI, or AppKit dependencies
- **Platform independent** - Works on macOS, iOS, Linux
- **Testable** - Pure functions make unit testing straightforward

### Future Integrations
- **Web app** - Compile to WebAssembly for browser use
- **iOS app** - Native SwiftUI interface using this core
- **CLI tool** - Command-line plant management
- **Backend API** - Node.js or Python wrapper

## Persistence Helpers

The library now includes a simple JSON persistence layer via `Persistence`:
```swift
let manager = PlantManager()
// ... modify manager …
try Persistence.save(manager, to: "/path/to/file.json")
let loaded: PlantManager = try Persistence.load(from: "/path/to/file.json")
```

## Demo Executable

An example command‑line demo is provided as the `PlantCareCoreDemo` executable. Build and run it with:
```bash
swift build -c release --product PlantCareCoreDemo
.build/release/PlantCareCoreDemo
```
It creates a temporary JSON file, round‑trips a `PlantManager`, and prints a success message.

## Running Tests

```bash
cd plant-care-core
swift test
```

```bash
cd plant-care-core
swift test
```

## Next Steps

1. Run `swift build` to verify compilation
2. Run tests with `swift test`
3. Integrate into your frontend of choice
