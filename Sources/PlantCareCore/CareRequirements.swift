import Foundation

/// Represents care requirements for light
public enum LightRequirement: String, Codable {
    case lowLight = "low"
    case brightIndirect = "bright-indirect"
    case brightDirect = "bright-direct"
    case partialSun = "partial-sun"
    case fullSun = "full-sun"
    
    var description: String {
        switch self {
        case .lowLight: return "Low light - 0-200 foot candles"
        case .brightIndirect: return "Bright indirect - 200-1000 foot candles"
        case .brightDirect: return "Bright direct - 1000-2000 foot candles"
        case .partialSun: return "Partial sun - 2000-4000 foot candles"
        case .fullSun: return "Full sun - 4000+ foot candles"
        }
    }
}

/// Represents humidity preference
public enum HumidityPreference: String, Codable {
    case low = "low"          // 10-30% RH
    case medium = "medium"    // 30-50% RH
    case high = "high"        // 50-60%+ RH
    
    var description: String {
        switch self {
        case .low: return "Low humidity (10-30% RH)"
        case .medium: return "Medium humidity (30-50% RH)"
        case .high: return "High humidity (50%+ RH)"
        }
    }
}
