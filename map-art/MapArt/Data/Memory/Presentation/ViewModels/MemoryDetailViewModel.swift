import SwiftUI

@Observable @MainActor
final class MemoryDetailViewModel {
    var memory: MemoryItem
    var showDeleteConfirmation = false
    var showEditSheet = false
    var isDeleting = false
    let onUpdate: () -> Void

    init(memory: MemoryItem, onUpdate: @escaping () -> Void) {
        self.memory = memory
        self.onUpdate = onUpdate
    }

    func deleteMemory() async -> Bool {
        isDeleting = true
        do {
            try await MemoryAPIService.delete(id: memory.id)
            isDeleting = false
            return true
        } catch {
            print("❌ Delete error: \(error)")
            isDeleting = false
            return false
        }
    }

    func refresh() async {
        do {
            memory = try await MemoryAPIService.fetch(id: memory.id)
        } catch {}
    }
}
