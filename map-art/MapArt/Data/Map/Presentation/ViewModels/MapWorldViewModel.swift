import SwiftUI
import MapKit

@Observable @MainActor
final class MapWorldViewModel {
    var memories: [MemoryItem] = []
    var isLoading = false
    var showCreateFlow = false
    var selectedMemory: MemoryItem?
    var cameraPosition: MapCameraPosition = .automatic

    func loadMemories() async {
        isLoading = true
        do {
            let response = try await MemoryAPIService.fetchAll(limit: 50)
            memories = response.memories
        } catch {}
        isLoading = false
    }
}
