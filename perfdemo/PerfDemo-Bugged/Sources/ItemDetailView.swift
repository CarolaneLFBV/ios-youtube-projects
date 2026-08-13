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
        // BUG #4 — Le modèle possède la session (référence forte), et la
        // closure qu'on range dans la session capture le modèle, fortement
        // aussi : en Swift, une closure capture `self` fortement par
        // défaut. La boucle est fermée, le compteur de références ne tombe
        // jamais à zéro, plus rien n'est libéré.
        //
        // Le point clé : ce n'est pas la closure qui est dangereuse, c'est
        // le fait de la STOCKER. Une closure de passage (map, filter) est
        // consommée puis jetée — aucun risque.
        //
        // Mesuré par : Allocations + Leaks
        // Symptôme    : ItemDetailModel jamais libéré, 2 Mo perdus par
        //               visite, et le deinit ci-dessous ne s'affiche jamais
        // --------------------------------------------------------------
        session.onReset = {
            self.views = 0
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
