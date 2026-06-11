import CoreLocation
import Foundation

struct ExplorationDiscoveryResult: Equatable {
    let event: ExplorationDiscoveryEvent
    let xpEarned: Int
}

/// Owns fog-of-war tile state. This remains separate from discoveries: tiles reward map
/// coverage, while discoveries reward specific campus locations.
final class ExplorationManager: ObservableObject {
    @Published private(set) var tiles: [ExplorationTile]
    @Published private(set) var discoveredTileIDs: Set<ExplorationTile.ID>
    @Published private(set) var completedDistrictIDs: Set<District.ID>
    @Published private(set) var recentDiscoveryEvents: [ExplorationDiscoveryEvent]

    let tileSizeMeters: CLLocationDistance
    let tileXPReward: Int
    let districtCompletionXPReward: Int

    private let discoveredTileIDsKey = "discoveredExplorationTileIDs"
    private let completedDistrictIDsKey = "completedExplorationDistrictIDs"
    private let userDefaults: UserDefaults
    private let districtsByID: [District.ID: District]

    init(
        districts: [District] = District.allDistricts,
        tileSizeMeters: CLLocationDistance = 75,
        tileXPReward: Int = 15,
        districtCompletionXPReward: Int = 100,
        userDefaults: UserDefaults = .standard
    ) {
        self.tileSizeMeters = tileSizeMeters
        self.tileXPReward = tileXPReward
        self.districtCompletionXPReward = districtCompletionXPReward
        self.userDefaults = userDefaults
        self.districtsByID = Dictionary(uniqueKeysWithValues: districts.map { ($0.id, $0) })
        self.tiles = Self.generateTiles(tileSizeMeters: tileSizeMeters, districts: districts)
        self.discoveredTileIDs = Set(userDefaults.stringArray(forKey: discoveredTileIDsKey) ?? [])
        self.completedDistrictIDs = Set(userDefaults.stringArray(forKey: completedDistrictIDsKey) ?? [])
        self.recentDiscoveryEvents = []
    }

    var summary: ExplorationProgressSummary {
        ExplorationProgressSummary(discoveredTiles: discoveredTileIDs.count, totalTiles: tiles.count, totalXP: totalXP)
    }

    var totalXP: Int {
        discoveredTileIDs.count * tileXPReward + completedDistrictIDs.count * districtCompletionXPReward
    }

    var undiscoveredTiles: [ExplorationTile] {
        tiles.filter { !isDiscovered($0) }
    }

    func isDiscovered(_ tile: ExplorationTile) -> Bool {
        discoveredTileIDs.contains(tile.id)
    }

    func districtName(for tile: ExplorationTile) -> String {
        districtsByID[tile.districtID]?.name ?? "Campus"
    }

    func districtProgress() -> [DistrictExplorationProgress] {
        districtsByID.values.sorted { $0.name < $1.name }.map { district in
            let districtTiles = tiles.filter { $0.districtID == district.id }
            let discovered = districtTiles.filter { discoveredTileIDs.contains($0.id) }.count
            return DistrictExplorationProgress(district: district, discoveredTiles: discovered, totalTiles: districtTiles.count)
        }
    }

    @discardableResult
    func discoverTile(at location: CLLocation?) -> ExplorationDiscoveryResult? {
        guard let coordinate = location?.coordinate,
              let tile = tiles.first(where: { $0.contains(coordinate) }),
              !discoveredTileIDs.contains(tile.id) else { return nil }

        discoveredTileIDs.insert(tile.id)
        var xpEarned = tileXPReward
        var completedDistrict = false

        if isDistrictComplete(tile.districtID), !completedDistrictIDs.contains(tile.districtID) {
            completedDistrictIDs.insert(tile.districtID)
            xpEarned += districtCompletionXPReward
            completedDistrict = true
        }

        persistProgress()

        let event = ExplorationDiscoveryEvent(
            tile: tile,
            districtName: districtName(for: tile),
            xpEarned: xpEarned,
            updatedPercentageText: summary.percentageText,
            districtCompleted: completedDistrict
        )
        recentDiscoveryEvents.insert(event, at: 0)
        recentDiscoveryEvents = Array(recentDiscoveryEvents.prefix(8))
        return ExplorationDiscoveryResult(event: event, xpEarned: xpEarned)
    }

    func resetProgress() {
        discoveredTileIDs = []
        completedDistrictIDs = []
        recentDiscoveryEvents = []
        userDefaults.removeObject(forKey: discoveredTileIDsKey)
        userDefaults.removeObject(forKey: completedDistrictIDsKey)
    }

    private func isDistrictComplete(_ districtID: District.ID) -> Bool {
        let districtTiles = tiles.filter { $0.districtID == districtID }
        guard !districtTiles.isEmpty else { return false }
        return districtTiles.allSatisfy { discoveredTileIDs.contains($0.id) }
    }

    private func persistProgress() {
        userDefaults.set(Array(discoveredTileIDs), forKey: discoveredTileIDsKey)
        userDefaults.set(Array(completedDistrictIDs), forKey: completedDistrictIDsKey)
    }

    private static func generateTiles(tileSizeMeters: CLLocationDistance, districts: [District]) -> [ExplorationTile] {
        let centerLatitude = 42.9636
        let latitudeDelta = tileSizeMeters / 111_000
        let longitudeDelta = tileSizeMeters / (111_000 * cos(centerLatitude * .pi / 180))
        let minLatitude = 42.96045
        let maxLatitude = 42.96685
        let minLongitude = -85.89310
        let maxLongitude = -85.88515
        let districtLookup = buildDiscoveryDistrictLookup(districts: districts)

        var generatedTiles: [ExplorationTile] = []
        var row = 0
        var latitude = minLatitude + latitudeDelta / 2

        while latitude <= maxLatitude {
            var column = 0
            var longitude = minLongitude + longitudeDelta / 2
            while longitude <= maxLongitude {
                let districtID = nearestDistrictID(
                    latitude: latitude,
                    longitude: longitude,
                    districtLookup: districtLookup,
                    fallbackDistrictID: districts.first?.id ?? "campus"
                )
                generatedTiles.append(
                    ExplorationTile(
                        id: "tile-\(row)-\(column)",
                        latitude: latitude,
                        longitude: longitude,
                        latitudeDelta: latitudeDelta,
                        longitudeDelta: longitudeDelta,
                        districtID: districtID
                    )
                )
                column += 1
                longitude += longitudeDelta
            }
            row += 1
            latitude += latitudeDelta
        }

        return generatedTiles
    }

    private static func buildDiscoveryDistrictLookup(districts: [District]) -> [(Discovery, District.ID)] {
        Discovery.sampleDiscoveries.compactMap { discovery in
            guard let district = districts.first(where: { $0.discoveryIDs.contains(discovery.id) }) else { return nil }
            return (discovery, district.id)
        }
    }

    private static func nearestDistrictID(
        latitude: Double,
        longitude: Double,
        districtLookup: [(Discovery, District.ID)],
        fallbackDistrictID: District.ID
    ) -> District.ID {
        let location = CLLocation(latitude: latitude, longitude: longitude)
        return districtLookup.min { left, right in
            location.distance(from: left.0.location) < location.distance(from: right.0.location)
        }?.1 ?? fallbackDistrictID
    }
}
