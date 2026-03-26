import SwiftUI

/// Ligne affichant un repas avec son image (si dispo), son nom et ses calories
struct RepasRowView: View {
    var repas: Repas

    var body: some View {
        HStack(spacing: 12) {
            repasImage

            Text(repas.nom)
                .foregroundStyle(.white)
                .lineLimit(1)

            Spacer()

            Text("\(repas.calories) kcal")
                .foregroundStyle(.gray)
        }
        .padding(.vertical, 4)
    }

    @ViewBuilder
    private var repasImage: some View {
        if let data = repas.imageData, let uiImage = UIImage(data: data) {
            Image(uiImage: uiImage)
                .resizable()
                .scaledToFill()
                .frame(width: 40, height: 40)
                .clipShape(RoundedRectangle(cornerRadius: 8))
        } else if let imageURL = repas.imageURL, let url = URL(string: imageURL) {
            AsyncImage(url: url) { image in
                image.resizable().scaledToFill()
            } placeholder: {
                Color.fondCarte
            }
            .frame(width: 40, height: 40)
            .clipShape(RoundedRectangle(cornerRadius: 8))
        }
    }
}
