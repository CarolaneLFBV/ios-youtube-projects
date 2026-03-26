import SwiftUI

/// Ligne affichant un produit OpenFoodFacts dans les résultats de recherche
struct ProduitRowView: View {
    let produit: OFFProduit
    let isSelected: Bool

    var body: some View {
        HStack(spacing: 12) {
            produitImage
            produitInfo
            Spacer()
            Text("\(produit.calories) kcal")
                .font(.subheadline)
                .foregroundStyle(Color.accentOrange)
        }
        .padding(12)
        .background(isSelected ? Color.accentBleu.opacity(0.2) : Color.fondSecondaire)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(isSelected ? Color.accentBleu : Color.clear, lineWidth: 2)
        )
    }

    @ViewBuilder
    private var produitImage: some View {
        if let imageURL = produit.imageURL, let url = URL(string: imageURL) {
            AsyncImage(url: url) { image in
                image.resizable().scaledToFit()
            } placeholder: {
                Image(systemName: "fork.knife").foregroundStyle(.gray)
            }
            .frame(width: 44, height: 44)
            .clipShape(RoundedRectangle(cornerRadius: 8))
        } else {
            Image(systemName: "fork.knife")
                .foregroundStyle(.gray)
                .frame(width: 44, height: 44)
        }
    }

    private var produitInfo: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(produit.nom)
                .font(.subheadline.bold())
                .foregroundStyle(.white)
                .lineLimit(1)

            if let marque = produit.marque, !marque.isEmpty {
                Text(marque)
                    .font(.caption)
                    .foregroundStyle(.gray)
                    .lineLimit(1)
            }
        }
    }
}
