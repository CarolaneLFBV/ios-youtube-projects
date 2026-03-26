import SwiftUI

struct TagChipView: View {
    let tag: String
    var isSelected: Bool = false
    var onTap: (() -> Void)?

    var body: some View {
        Button { onTap?() } label: {
            Text(tag)
                .font(.caption.weight(isSelected ? .semibold : .regular))
                .padding(.horizontal, Padding.component)
                .padding(.vertical, Padding.element)
                .background(isSelected ? Color.primary : Color(UIColor.tertiarySystemFill))
                .foregroundStyle(isSelected ? Color(UIColor.systemBackground) : .primary)
                .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}
