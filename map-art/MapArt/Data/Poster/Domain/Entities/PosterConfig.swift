import MapKit

struct PosterConfig {
    var region: MKCoordinateRegion
    var title: String
    var subtitle: String
    var palette: ColorPalette
    var style: MapStyle

    static let `default` = PosterConfig(
        region: .init(
            center: CLLocationCoordinate2D(latitude: 48.8566, longitude: 2.3522),
            span: MKCoordinateSpan(latitudeDelta: 0.08, longitudeDelta: 0.08)
        ),
        title: "PARIS",
        subtitle: "FRANCE",
        palette: .classic,
        style: .monochrome
    )
}
