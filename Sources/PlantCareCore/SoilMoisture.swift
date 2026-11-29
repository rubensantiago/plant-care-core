import Foundation

/// Represents different levels of soil moisture based on manual assessment
public enum SoilMoistureLevel: String, CaseIterable, Codable {
    case boneDry = "bone-dry"           // Completely dry, pot feels very light
    case veryDry = "very-dry"           // Dry to the touch, pulls away from sides
    case slightlyDry = "slightly-dry"   // Top inch dry, moist below
    case moderate = "moderate"          // Moist throughout, slight dampness
    case slightlyWet = "slightly-wet"   // Clearly moist, holds shape when squeezed
    case wet = "wet"                    // Soggy, water may drip
    case saturated = "saturated"        // Standing water, very heavy
    
    public var description: String {
        switch self {
        case .boneDry: return "Bone dry - completely dry throughout"
        case .veryDry: return "Very dry - dry to touch, pulls away from pot"
        case .slightlyDry: return "Slightly dry - top inch dry, moist below"
        case .moderate: return "Moderate - evenly moist"
        case .slightlyWet: return "Slightly wet - clearly moist, holds shape"
        case .wet: return "Wet - very damp, may drip"
        case .saturated: return "Saturated - standing water present"
        }
    }
    
    /// Numeric value for comparison and calculations (1-7)
    var numericValue: Double {
        switch self {
        case .boneDry: return 1.0
        case .veryDry: return 2.0
        case .slightlyDry: return 3.0
        case .moderate: return 4.0
        case .slightlyWet: return 5.0
        case .wet: return 6.0
        case .saturated: return 7.0
        }
    }
}

/// Represents the desired soil dryness preference for a plant
public enum SoilDrynessPreference: String, Codable {
    case veryDry = "very-dry"           // Cacti, succulents, snake plants
    case moderateDry = "moderate-dry"   // Pothos, monstera, ZZ plants
    case moderate = "moderate"          // Many tropicals
    case consistentlyMoist = "consistently-moist" // Ferns, calatheas
    
    public var description: String {
        switch self {
        case .veryDry: return "Prefers to dry out completely between waterings"
        case .moderateDry: return "Prefers to dry out somewhat between waterings"
        case .moderate: return "Prefers consistently moist soil"
        case .consistentlyMoist: return "Always prefers moist soil"
        }
    }
}
