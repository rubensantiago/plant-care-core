import Foundation

/// Represents a plant species with its care requirements
public struct PlantSpecies: Identifiable, Codable, Hashable {
    public let id: String
    public let commonName: String
    public let scientificName: String?
    public let description: String?
    public let lightRequirements: LightRequirement
    public let waterFrequencyDays: ClosedRange<Int>
    public let drynessPreference: SoilDrynessPreference
    
    public init(
        id: String,
        commonName: String,
        scientificName: String? = nil,
        description: String? = nil,
        lightRequirements: LightRequirement = .brightIndirect,
        waterFrequencyDays: ClosedRange<Int> = 7...14,
        drynessPreference: SoilDrynessPreference = .moderateDry
    ) {
        self.id = id
        self.commonName = commonName
        self.scientificName = scientificName
        self.description = description
        self.lightRequirements = lightRequirements
        self.waterFrequencyDays = waterFrequencyDays
        self.drynessPreference = drynessPreference
    }
}

/// Pre-populated species database
public struct SpeciesDatabase {
    public static let all: [PlantSpecies] = [
        PlantSpecies(
            id: "snake-plant",
            commonName: "Snake Plant",
            scientificName: "Dracaena trifasciata",
            description: "Very tolerant of low light and infrequent watering.",
            lightRequirements: .brightIndirect,
            waterFrequencyDays: 10...21,
            drynessPreference: .veryDry
        ),
        PlantSpecies(
            id: "pothos",
            commonName: "Pothos",
            scientificName: "Epipremnum aureum",
            description: "Easy to grow vine that thrives on neglect.",
            lightRequirements: .brightIndirect,
            waterFrequencyDays: 5...14,
            drynessPreference: .moderateDry
        ),
        PlantSpecies(
            id: "zz-plant",
            commonName: "ZZ Plant",
            scientificName: "Zamioculcas zamiifolia",
            description: "Almost indestructible, stores water in rhizomes.",
            lightRequirements: .lowLight,
            waterFrequencyDays: 10...21,
            drynessPreference: .veryDry
        ),
        PlantSpecies(
            id: "monstera",
            commonName: "Monstera Deliciosa",
            scientificName: "Monstera deliciosa",
            description: "Famous for its split leaves. Prefers consistent moisture.",
            lightRequirements: .brightIndirect,
            waterFrequencyDays: 7...14,
            drynessPreference: .moderate
        ),
        PlantSpecies(
            id: "ficus",
            commonName: "Fiddle Leaf Fig",
            scientificName: "Ficus lyrata",
            description: "Large glossy leaves, likes bright indirect light and moderate watering.",
            lightRequirements: .brightIndirect,
            waterFrequencyDays: 7...10,
            drynessPreference: .moderate
        ),
        PlantSpecies(
            id: "fern",
            commonName: "Boston Fern",
            scientificName: "Nephrolepis exaltata",
            description: "Loves high humidity and consistently moist soil.",
            lightRequirements: .brightIndirect,
            waterFrequencyDays: 3...7,
            drynessPreference: .consistentlyMoist
        )
    ]
    
    public static func find(byId id: String) -> PlantSpecies? {
        all.first { $0.id == id }
    }
    
    public static func find(byCommonName name: String) -> [PlantSpecies] {
        all.filter { $0.commonName.lowercased().contains(name.lowercased()) }
    }
}
