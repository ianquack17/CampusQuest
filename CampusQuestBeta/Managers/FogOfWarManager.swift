import Foundation

/// Lightweight fog presentation policy. ExplorationManager owns progress; this object decides
/// which tiles should be visually muted on the map so the fog style can evolve independently.
final class FogOfWarManager {
    func fogTiles(from tiles: [ExplorationTile], discoveredTileIDs: Set<ExplorationTile.ID>) -> [ExplorationTile] {
        tiles.filter { !discoveredTileIDs.contains($0.id) }
    }
}
