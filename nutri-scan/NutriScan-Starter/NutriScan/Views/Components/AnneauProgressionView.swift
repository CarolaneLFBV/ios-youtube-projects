import SwiftUI

struct AnneauProgressionView: View {
    // TODO: Ajouter les proprietes :
    //   - caloriesConsommees: Int
    //   - objectifCalories: Int (defaut = OBJECTIF_CALORIES)

    var body: some View {
        // TODO: Implementer l'anneau de progression
        // - ZStack avec deux Circle().stroke()
        // - Cercle de fond gris (fondCarte), lineWidth 20
        // - Cercle de progression avec .trim(from:to:), lineWidth 20, lineCap .round
        // - Couleur : vert si < 90%, orange si 90-100%, rouge si depasse
        // - Rotation de -90 degres pour commencer en haut
        // - Au centre : calories consommees (gros, bold) + "/ 2000 kcal" (petit, gris)
        // - Diametre ~220pt
        // - Animation : .animation(.spring(), value: progression)
        Text("TODO: Anneau")
            .font(.title)
            .foregroundStyle(.white)
            .frame(width: 220, height: 220)
    }
}

#Preview {
    AnneauProgressionView()
        .background(Color.fondPrincipal)
}
