import SwiftUI

/// Barre de progression horizontale pour un macronutriment
struct BarreMacroView: View {
    var nom: String
    var valeur: Double
    var objectif: Double
    var couleur: Color

    private var progression: Double {
        min(valeur / objectif, 1.0)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(nom)
                    .font(.subheadline.bold())
                    .foregroundStyle(.white)
                Spacer()
                Text("\(Int(valeur))g / \(Int(objectif))g")
                    .font(.caption)
                    .foregroundStyle(.gray)
            }

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.fondCarte)
                        .frame(height: 8)

                    RoundedRectangle(cornerRadius: 4)
                        .fill(couleur)
                        .frame(width: geo.size.width * progression, height: 8)
                        .animation(.spring(), value: valeur)
                }
            }
            .frame(height: 8)
        }
    }
}
