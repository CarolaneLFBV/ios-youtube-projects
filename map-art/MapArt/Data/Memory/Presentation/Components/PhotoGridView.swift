import SwiftUI

struct PhotoGridView: View {
    let photos: [MemoryPhotoItem]
    var onAdd: (() -> Void)?

    var body: some View {
        ScrollView(.horizontal) {
            HStack(spacing: Padding.element) {
                if let onAdd {
                    Button(action: onAdd) {
                        RoundedRectangle(cornerRadius: CornerRadius.medium)
                            .fill(Color(UIColor.tertiarySystemFill))
                            .frame(width: 72, height: 72)
                            .overlay {
                                Image(systemName: "plus").font(.title3).foregroundStyle(.secondary)
                            }
                    }
                }
                ForEach(photos) { photo in
                    if let url = APIClient.shared.imageURL(path: photo.imagePath) {
                        AsyncImage(url: url) { image in
                            image.resizable().scaledToFill()
                        } placeholder: {
                            Color(UIColor.tertiarySystemFill)
                        }
                        .frame(width: 72, height: 72)
                        .clipShape(RoundedRectangle(cornerRadius: CornerRadius.medium))
                    }
                }
            }
        }
        .scrollIndicators(.hidden)
    }
}
