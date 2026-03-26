import SwiftUI

@Observable @MainActor
final class MemoryCollectionViewModel {
    var memories: [MemoryItem] = []
    var tags: [TagItem] = []
    var selectedTag: String?
    var searchText = ""
    var isLoading = false

    var filteredMemories: [MemoryItem] {
        var result = memories
        if let tag = selectedTag {
            result = result.filter { $0.tags.contains(tag) }
        }
        if !searchText.isEmpty {
            let query = searchText.lowercased()
            result = result.filter {
                $0.title.lowercased().contains(query) || $0.cityName.lowercased().contains(query)
            }
        }
        return result
    }

    func load() async {
        isLoading = true
        do {
            let memResponse = try await MemoryAPIService.fetchAll(limit: 50)
            memories = memResponse.memories
        } catch {
            print("❌ Collection memories error: \(error)")
        }
        do {
            tags = try await MemoryAPIService.fetchTags()
        } catch {
            print("❌ Collection tags error: \(error)")
        }
        isLoading = false
    }
}
