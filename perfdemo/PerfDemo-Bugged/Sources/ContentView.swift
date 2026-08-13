import SwiftUI
import UIKit

struct ContentView: View {

    let store: ItemStore

    var body: some View {
        NavigationStack {
            List(store.items) { item in
                NavigationLink(value: item.id) {
                    ItemRow(item: item)
                }
            }
            .listStyle(.plain)
            .navigationTitle("Catalogue")
            .navigationDestination(for: Int.self) { id in
                if let item = store.items.first(where: { $0.id == id }) {
                    ItemDetailView(item: item)
                }
            }
        }
    }
}

struct ItemRow: View {

    let item: Item

    var body: some View {
        HStack(spacing: 12) {
            // --------------------------------------------------------------
            // BUG #2 — La vignette est redessinée à chaque fois que la ligne
            // repasse à l'écran, alors que le résultat est toujours identique.
            // Une liste ne garde pas ses cellules : elle les recycle, donc ce
            // body est rejoué à chaque passage.
            //
            // Mesuré par : Time Profiler
            // Symptôme    : le corps de la cellule pèse 47,8 % du CPU
            // --------------------------------------------------------------
            Image(uiImage: ItemRow.makeThumbnail(hue: item.hue))
                .resizable()
                .frame(width: 56, height: 56)
                .clipShape(RoundedRectangle(cornerRadius: 12))

            VStack(alignment: .leading, spacing: 4) {
                Text(item.reference)
                    .font(.headline)

                Text(ItemRow.formattedDate(item.date))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
    }

    // ------------------------------------------------------------------
    // BUG #3 — Un DateFormatter est construit à CHAQUE ligne affichée.
    // Formater une date ne coûte presque rien ; c'est *fabriquer* le
    // formatter qui est cher. Pendant un scroll rapide, 20 à 30 lignes
    // apparaissent par image : autant de formatters à construire dans un
    // budget de 8,3 ms.
    //
    // Mesuré par : Animation Hitches
    // Symptôme    : 91 images en retard, 1,58 s de retard cumulé
    // ------------------------------------------------------------------
    static func formattedDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "fr_FR")
        formatter.dateStyle = .full
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }

    // ------------------------------------------------------------------
    // BONUS (pas traité dans la vidéo) — la vignette est dessinée en
    // 240×240 alors qu'elle est affichée en 56×56 : 18 fois plus de pixels
    // calculés que de pixels montrés. Le surplus est jeté à l'affichage.
    // ------------------------------------------------------------------
    static func makeThumbnail(hue: Double) -> UIImage {
        let size = CGSize(width: 240, height: 240)
        let renderer = UIGraphicsImageRenderer(size: size)
        return renderer.image { context in
            UIColor(hue: hue, saturation: 0.55, brightness: 0.95, alpha: 1)
                .setFill()
            context.fill(CGRect(origin: .zero, size: size))

            for step in 0..<40 {
                let ratio = Double(step) / 40.0
                let inset = ratio * 110
                UIColor(
                    hue: (hue + ratio * 0.2).truncatingRemainder(dividingBy: 1),
                    saturation: 0.7,
                    brightness: 0.9,
                    alpha: 0.05
                ).setStroke()
                let rect = CGRect(origin: .zero, size: size).insetBy(
                    dx: inset,
                    dy: inset
                )
                let circle = UIBezierPath(ovalIn: rect)
                circle.lineWidth = 3
                circle.stroke()
            }
        }
    }
}
