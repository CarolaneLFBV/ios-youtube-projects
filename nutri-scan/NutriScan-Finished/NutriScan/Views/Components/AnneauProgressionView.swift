import SwiftUI

/// Anneau de progression animé affichant les calories consommées
struct AnneauProgressionView: View {
    var caloriesConsommees: Int
    var objectifCalories: Int = OBJECTIF_CALORIES

    private var progression: Double {
        min(Double(caloriesConsommees) / Double(objectifCalories), 1.5)
    }

    private var couleur: Color {
        let ratio = Double(caloriesConsommees) / Double(objectifCalories)
        if ratio > 1.0 { return .red }
        if ratio > 0.9 { return .accentOrange }
        return .accentVert
    }

    var body: some View {
        ZStack {
            Circle()
                .stroke(Color.fondCarte, lineWidth: 20)

            Circle()
                .trim(from: 0, to: min(progression, 1.0))
                .stroke(couleur, style: StrokeStyle(lineWidth: 20, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(.spring(), value: progression)

            VStack(spacing: 4) {
                Text("\(caloriesConsommees)")
                    .font(.system(size: 40, weight: .bold))
                    .foregroundStyle(.white)
                Text("/ \(objectifCalories) kcal")
                    .font(.subheadline)
                    .foregroundStyle(.gray)
            }
        }
        .frame(width: 220, height: 220)
    }
}
