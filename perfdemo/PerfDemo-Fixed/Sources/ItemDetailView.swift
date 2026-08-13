import SwiftUI

/// Petit objet de service attaché à l'écran de détail.
/// Il garde un tampon de 2 Mo pour que son poids se voie à l'écran
/// dans Allocations : chaque détail ouvert et jamais libéré = +2 Mo.
final class DetailSession {
    var onReset: (() -> Void)?
    var buffer = [UInt8](repeating: 1, count: 2_000_000)
}

@Observable
final class ItemDetailModel {

    var views = 0
    let session = DetailSession()

    init() {
        // --------------------------------------------------------------
        // FIX #4 — `[weak self]` : ce lien-là ne compte pas dans le nombre
        // de références. La boucle est cassée — quand SwiftUI lâche le
        // modèle, plus personne ne le retient, il est libéré, et en partant
        // il emmène la session avec lui.
        //
        // Le réflexe à garder : dès qu'une closure utilise `self` ET qu'on
        // la STOCKE quelque part (handler, observateur, timer), se poser la
        // question du weak. Une closure de passage ne pose aucun problème.
        //
        // Résultat : plus aucune fuite dans mon code, 3,84 MiB récupérés,
        // et le deinit ci-dessous s'affiche enfin à chaque retour.
        // --------------------------------------------------------------
        session.onReset = { [weak self] in
            self?.views = 0
        }
    }

    deinit {
        print("ItemDetailModel libéré")
    }
}

struct ItemDetailView: View {

    let item: Item

    @State private var model = ItemDetailModel()

    var body: some View {
        VStack(spacing: 24) {
            Image(uiImage: ItemRow.makeThumbnail(hue: item.hue))
                .resizable()
                .frame(width: 180, height: 180)
                .clipShape(RoundedRectangle(cornerRadius: 24))

            Text(item.reference)
                .font(.largeTitle.bold())

            Text("Consulté \(model.views) fois")
                .foregroundStyle(.secondary)

            Button("Remettre à zéro") {
                model.session.onReset?()
            }
            .buttonStyle(.borderedProminent)

            Spacer()
        }
        .padding(.top, 40)
        .navigationTitle("Détail")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { model.views += 1 }
    }
}
