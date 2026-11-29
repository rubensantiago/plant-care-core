import Foundation

/// Represents a care event recorded for a plant
public struct CareEvent: Identifiable, Codable, Hashable {
    public let id: String
    public let plantId: String
    public let eventType: EventType
    public let timestamp: Date
    public let soilMoistureBefore: SoilMoistureLevel?
    public let soilMoistureAfter: SoilMoistureLevel?
    public let notes: String?
    public let environmentalConditions: EnvironmentalConditions?
    public let outcome: HealthOutcome?
    
    public init(
        id: String = UUID().uuidString,
        plantId: String,
        eventType: EventType,
        timestamp: Date = Date(),
        soilMoistureBefore: SoilMoistureLevel? = nil,
        soilMoistureAfter: SoilMoistureLevel? = nil,
        notes: String? = nil,
        environmentalConditions: EnvironmentalConditions? = nil,
        outcome: HealthOutcome? = nil
    ) {
        self.id = id
        self.plantId = plantId
        self.eventType = eventType
        self.timestamp = timestamp
        self.soilMoistureBefore = soilMoistureBefore
        self.soilMoistureAfter = soilMoistureAfter
        self.notes = notes
        self.environmentalConditions = environmentalConditions
        self.outcome = outcome
    }
}

/// Types of care events
public enum EventType: String, Codable {
    case watering
    case fertilizing
    case repotting
    case pruning
    case leafCleaning
    case pestTreatment
    case soilCheck  // Just checking moisture without action
    
    var description: String {
        switch self {
        case .watering: return "Watering"
        case .fertilizing: return "Fertilizing"
        case .repotting: return "Repotting"
        case .pruning: return "Pruning"
        case .leafCleaning: return "Leaf Cleaning"
        case .pestTreatment: return "Pest Treatment"
        case .soilCheck: return "Soil Check"
        }
    }
}

/// Enhanced watering details for better history tracking
public struct WateringDetails: Codable, Hashable {
    public let amountML: Double?
    public let wateringMethod: WateringMethod?
    public let waterQuality: WaterQuality?
    
    public init(
        amountML: Double? = nil,
        wateringMethod: WateringMethod? = nil,
        waterQuality: WaterQuality? = nil
    ) {
        self.amountML = amountML
        self.wateringMethod = wateringMethod
        self.waterQuality = waterQuality
    }
}

/// Watering method options for better history tracking
public enum WateringMethod: String, Codable {
    case topWatering = "top-watering"
    case bottomWatering = "bottom-watering" 
    case misting = "misting"
    case soaking = "soaking"
    
    var description: String {
        switch self {
        case .topWatering: return "Top watering (from top of soil)"
        case .bottomWatering: return "Bottom watering (from tray)"
        case .misting: return "Misting (spraying leaves)"
        case .soaking: return "Soaking (entire pot in water)"
        }
    }
}

/// Water quality options for better history tracking
public enum WaterQuality: String, Codable {
    case tapWater = "tap-water"
    case distilledWater = "distilled-water"
    case rainwater = "rainwater"
    case filteredWater = "filtered-water"
    
    var description: String {
        switch self {
        case .tapWater: return "Tap water"
        case .distilledWater: return "Distilled water"
        case .rainwater: return "Rainwater"
        case .filteredWater: return "Filtered water"
        }
    }
}

/// Environmental conditions during care event
public struct EnvironmentalConditions: Codable, Hashable {
    public let lightLevel: LightRequirement?
    public let temperatureCelsius: Double?
    public let humidityPercent: Int?
    public let season: Season?
    
    public init(
        lightLevel: LightRequirement? = nil,
        temperatureCelsius: Double? = nil,
        humidityPercent: Int? = nil,
        season: Season? = nil
    ) {
        self.lightLevel = lightLevel
        self.temperatureCelsius = temperatureCelsius
        self.humidityPercent = humidityPercent
        self.season = season
    }
}

/// Season enum for environmental conditions
public enum Season: String, Codable {
    case spring
    case summer
    case fall
    case winter
}

/// Health outcome of a care event
public enum HealthOutcome: String, Codable {
    case thriving
    case healthy
    case struggling
    case stressed
    
    var description: String {
        switch self {
        case .thriving: return "Thriving - looks great, new growth"
        case .healthy: return "Healthy - looks good"
        case .struggling: return "Struggling - showing signs of stress"
        case .stressed: return "Stressed - clear signs of distress"
        }
    }
}
