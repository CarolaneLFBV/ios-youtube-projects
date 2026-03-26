import MapKit
import UIKit

enum MapSnapshotService {
    static func capture(
        region: MKCoordinateRegion,
        size: CGSize = CGSize(width: 1500, height: 2000)
    ) async throws -> UIImage {
        let config = MKStandardMapConfiguration(emphasisStyle: .muted)
        config.pointOfInterestFilter = .excludingAll
        config.showsTraffic = false

        let options = MKMapSnapshotter.Options()
        options.region = region
        options.size = size
        options.preferredConfiguration = config
        options.showsBuildings = false

        let snapshotter = MKMapSnapshotter(options: options)
        let snapshot = try await snapshotter.start()
        return snapshot.image
    }
}
