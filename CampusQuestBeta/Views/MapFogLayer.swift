import CoreLocation
import MapKit
import SwiftUI

struct MapFogLayer: MapContent {
    let isFogVisible: Bool
    let isInternalTileGridVisible: Bool
    let revealPoints: [RevealPoint]
    let currentPlayerCoordinate: CLLocationCoordinate2D?
    let currentRevealRadius: CLLocationDistance
    let tileDebugOverlay: [ExplorationTile]

    var body: some MapContent {
        if isFogVisible {
            MapPolygon(coordinates: campusFogBoundary)
                .foregroundStyle(Color.black.opacity(0.18))
                .stroke(Color.clear, lineWidth: 0)

            ForEach(revealPoints) { point in
                MapCircle(center: point.coordinate, radius: point.radius)
                    .foregroundStyle(Color.white.opacity(0.20))
                    .stroke(GameTheme.questGreen.opacity(0.22), lineWidth: 1)
            }

            if let currentPlayerCoordinate {
                MapCircle(center: currentPlayerCoordinate, radius: currentRevealRadius)
                    .foregroundStyle(Color.white.opacity(0.28))
                    .stroke(GameTheme.lakerGold.opacity(0.62), lineWidth: 2)
            }
        }

        if isInternalTileGridVisible {
            ForEach(tileDebugOverlay) { tile in
                MapPolygon(coordinates: tile.polygonCoordinates)
                    .foregroundStyle(Color.gray.opacity(0.22))
                    .stroke(Color.white.opacity(0.35), lineWidth: 0.7)
            }
        }
    }

    private var campusFogBoundary: [CLLocationCoordinate2D] {
        [
            CLLocationCoordinate2D(latitude: 42.96020, longitude: -85.89335),
            CLLocationCoordinate2D(latitude: 42.96020, longitude: -85.88490),
            CLLocationCoordinate2D(latitude: 42.96710, longitude: -85.88490),
            CLLocationCoordinate2D(latitude: 42.96710, longitude: -85.89335)
        ]
    }
}
