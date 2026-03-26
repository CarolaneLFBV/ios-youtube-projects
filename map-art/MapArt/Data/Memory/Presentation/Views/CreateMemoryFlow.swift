import SwiftUI
import MapKit

struct CreateMemoryFlow: View {
    var onComplete: () -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var step = 1
    @State private var selectedRegion = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 48.8566, longitude: 2.3522),
        span: MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.05)
    )
    @State private var selectedTitle = "PARIS"
    @State private var selectedSubtitle = "FRANCE"

    var body: some View {
        NavigationStack {
            Group {
                switch step {
                case 1:
                    MapPickerView(onSelect: { region, title, subtitle in
                        selectedRegion = region
                        selectedTitle = title
                        selectedSubtitle = subtitle
                        withAnimation { step = 2 }
                    })
                default:
                    MemoryEditorView(
                        region: selectedRegion,
                        cityName: selectedTitle,
                        country: selectedSubtitle,
                        onComplete: { dismiss(); onComplete() }
                    )
                }
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Annuler") { dismiss() }
                }
            }
        }
    }
}

#if DEBUG
#Preview {
    CreateMemoryFlow(onComplete: {})
}
#endif
