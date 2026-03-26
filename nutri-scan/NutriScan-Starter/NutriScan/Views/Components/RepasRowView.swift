import SwiftUI

struct RepasRowView: View {
    // TODO: Ajouter la propriete :
    //   - repas: Repas

    var body: some View {
        // TODO: Implementer la ligne de repas
        // - HStack avec :
        //   - Nom du repas a gauche (.white)
        //   - Spacer
        //   - Calories a droite (ex: "450 kcal", .secondary)
        // - Padding vertical leger
        Text("TODO: Ligne repas")
            .foregroundStyle(.white)
    }
}

#Preview {
    RepasRowView()
        .background(Color.fondPrincipal)
}
