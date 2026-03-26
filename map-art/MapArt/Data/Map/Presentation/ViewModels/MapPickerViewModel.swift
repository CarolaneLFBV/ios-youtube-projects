import SwiftUI
import MapKit

@Observable @MainActor
final class MapPickerViewModel {
    var searchText = ""
    var searchResults: [MKLocalSearchCompletion] = []
    var cameraPosition: MapCameraPosition = .region(
        MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: 48.8566, longitude: 2.3522),
            span: MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.05)
        )
    )
    var selectedRegion = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 48.8566, longitude: 2.3522),
        span: MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.05)
    )
    var selectedTitle = "PARIS"
    var selectedSubtitle = "FRANCE"

    private let completer = MKLocalSearchCompleter()
    private var completerDelegate: SearchCompleterDelegate?

    init() {
        let delegate = SearchCompleterDelegate()
        self.completerDelegate = delegate
        completer.delegate = delegate
        completer.resultTypes = [.address, .pointOfInterest, .query]

        delegate.onResults = { [weak delegate] in
            guard let delegate else { return }
            Task { @MainActor [weak self] in
                self?.searchResults = delegate.results
            }
        }
    }

    func updateSearch(_ query: String) {
        completer.queryFragment = query
    }

    func selectResult(_ result: MKLocalSearchCompletion) async {
        let request = MKLocalSearch.Request(completion: result)
        do {
            let response = try await MKLocalSearch(request: request).start()
            if let item = response.mapItems.first {
                // Use the search response's bounding region for accurate zoom,
                // but cap the span for street-level addresses
                let responseRegion = response.boundingRegion
                let span = MKCoordinateSpan(
                    latitudeDelta: min(responseRegion.span.latitudeDelta, 0.01),
                    longitudeDelta: min(responseRegion.span.longitudeDelta, 0.01)
                )
                let region = MKCoordinateRegion(
                    center: item.placemark.coordinate,
                    span: span
                )
                selectedRegion = region
                cameraPosition = .region(region)
                selectedTitle = (item.placemark.locality ?? item.placemark.name ?? result.title).uppercased()
                selectedSubtitle = (item.placemark.country ?? "").uppercased()
                searchText = ""
                searchResults = []
            }
        } catch {
            // Silent fail for MVP
        }
    }
}

// MARK: - Search Completer Delegate

private final class SearchCompleterDelegate: NSObject, MKLocalSearchCompleterDelegate, @unchecked Sendable {
    var results: [MKLocalSearchCompletion] = []
    var onResults: (@Sendable () -> Void)?

    func completerDidUpdateResults(_ completer: MKLocalSearchCompleter) {
        results = completer.results
        onResults?()
    }

    func completer(_ completer: MKLocalSearchCompleter, didFailWithError error: Error) {}
}
