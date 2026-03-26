import SwiftUI

struct MemoryCardView: View {
    let memory: MemoryItem

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if let thumbPath = memory.thumbnailPath, let url = APIClient.shared.imageURL(path: thumbPath) {
                AsyncImage(url: url) { image in
                    image.resizable().scaledToFill()
                } placeholder: {
                    Rectangle().fill(memory.palette.background)
                }
                .frame(height: 140)
                .clipped()
            } else {
                Rectangle().fill(memory.palette.background).frame(height: 140)
            }

            VStack(alignment: .leading, spacing: Padding.tight) {
                Text(memory.title).font(.subheadline.weight(.semibold)).lineLimit(1)
                Text(memory.displayDate).font(.caption).foregroundStyle(.secondary)
                if !memory.tags.isEmpty {
                    HStack(spacing: Padding.tight) {
                        ForEach(memory.tags.prefix(2), id: \.self) { tag in
                            Text(tag).font(.caption2)
                                .padding(.horizontal, 6).padding(.vertical, 2)
                                .background(Color(UIColor.tertiarySystemFill))
                                .clipShape(Capsule())
                        }
                    }
                }
            }
            .padding(Padding.component)
        }
        .background(Color(UIColor.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: CornerRadius.large))
        .shadow(color: .black.opacity(0.06), radius: 8, y: 4)
    }
}
