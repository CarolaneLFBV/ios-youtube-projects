import SwiftUI

struct BarreMacroView: View {
    // TODO: Ajouter les proprietes :
    //   - nom: String (ex: "Proteines")
    //   - valeur: Double (grammes consommees)
    //   - objectif: Double (grammes objectif)
    //   - couleur: Color (bleu, orange, ou rose)

    var body: some View {
        // TODO: Implementer la barre de progression
        // - HStack avec :
        //   - Label a gauche (nom)
        //   - GeometryReader avec RoundedRectangle pour la barre
        //     - Fond : fondCarte
        //     - Progression : couleur passee en parametre
        //     - Hauteur ~8pt, cornerRadius 4
        //   - Valeur a droite ("87g / 150g")
        // - Animation : .animation(.spring(), value: valeur)
        Text("TODO: Barre macro")
            .foregroundStyle(.white)
    }
}

#Preview {
    BarreMacroView()
        .background(Color.fondPrincipal)
        .padding()
}
