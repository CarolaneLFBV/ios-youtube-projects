import Foundation

/// Produit retourné par l'API OpenFoodFacts
struct OFFProduit: Identifiable {
    let id: String // barcode
    let nom: String
    let marque: String?
    let calories: Int
    let proteines: Int
    let glucides: Int
    let lipides: Int
    let imageURL: String?
}

/// Erreurs possibles lors de la recherche OpenFoodFacts
enum OFFError: LocalizedError {
    case rechercheEchouee
    case aucunResultat
    case donneesIncompletes
    case barcodeInvalide

    var errorDescription: String? {
        switch self {
        case .rechercheEchouee:
            return "Impossible de contacter OpenFoodFacts."
        case .aucunResultat:
            return "Aucun produit trouvé."
        case .donneesIncompletes:
            return "Les données nutritionnelles sont incomplètes pour ce produit."
        case .barcodeInvalide:
            return "Le code-barres scanné n'est pas valide."
        }
    }
}

/// Service de recherche de produits alimentaires via l'API OpenFoodFacts
struct OpenFoodFactsService {

    private static let baseURL = "https://world.openfoodfacts.org"
    private static let userAgent = "NutriScan iOS/1.0 (contact: carolanelefebvre@okorp.fr)"

    /// Recherche un produit par code-barres
    static func rechercherParBarcode(_ barcode: String) async throws -> OFFProduit {
        // Validation : un barcode EAN/UPC est strictement numérique, 8 à 13 chiffres
        guard barcode.allSatisfy(\.isNumber), (8...13).contains(barcode.count) else {
            throw OFFError.barcodeInvalide
        }

        var components = URLComponents(string: baseURL)!
        components.path = "/api/v2/product/\(barcode)"
        components.queryItems = [
            URLQueryItem(name: "fields", value: "code,product_name,brands,nutriments,image_front_small_url")
        ]

        guard let url = components.url else {
            throw OFFError.rechercheEchouee
        }

        var request = URLRequest(url: url)
        request.setValue(userAgent, forHTTPHeaderField: "User-Agent")

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
            throw OFFError.rechercheEchouee
        }

        guard let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let status = json["status"] as? Int, status == 1,
              let product = json["product"] as? [String: Any],
              let produit = parseProduit(product) else {
            throw OFFError.aucunResultat
        }

        return produit
    }

    /// Recherche des produits par nom
    static func rechercher(terme: String) async throws -> [OFFProduit] {
        // Limiter la longueur du terme de recherche
        let termeSanitise = String(terme.prefix(100))

        var components = URLComponents(string: baseURL)!
        components.path = "/cgi/search.pl"
        components.queryItems = [
            URLQueryItem(name: "search_terms", value: termeSanitise),
            URLQueryItem(name: "search_simple", value: "1"),
            URLQueryItem(name: "action", value: "process"),
            URLQueryItem(name: "json", value: "1"),
            URLQueryItem(name: "page_size", value: "10"),
            URLQueryItem(name: "fields", value: "code,product_name,brands,nutriments,image_front_small_url")
        ]

        guard let url = components.url else {
            throw OFFError.rechercheEchouee
        }

        var request = URLRequest(url: url)
        request.setValue(userAgent, forHTTPHeaderField: "User-Agent")

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
            throw OFFError.rechercheEchouee
        }

        guard let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let products = json["products"] as? [[String: Any]] else {
            throw OFFError.rechercheEchouee
        }

        let produits = products.compactMap { parseProduit($0) }

        if produits.isEmpty {
            throw OFFError.aucunResultat
        }

        return produits
    }

    /// Parse un produit depuis le JSON OpenFoodFacts
    private static func parseProduit(_ json: [String: Any]) -> OFFProduit? {
        guard let code = json["code"] as? String,
              let nom = json["product_name"] as? String,
              !nom.isEmpty,
              let nutriments = json["nutriments"] as? [String: Any] else {
            return nil
        }

        let calories = extraireInt(nutriments, cle: "energy-kcal_100g")
        let proteines = extraireInt(nutriments, cle: "proteins_100g")
        let glucides = extraireInt(nutriments, cle: "carbohydrates_100g")
        let lipides = extraireInt(nutriments, cle: "fat_100g")

        guard calories > 0 else { return nil }

        return OFFProduit(
            id: code,
            nom: nom,
            marque: json["brands"] as? String,
            calories: calories,
            proteines: proteines,
            glucides: glucides,
            lipides: lipides,
            imageURL: json["image_front_small_url"] as? String
        )
    }

    /// Extrait un entier depuis les nutriments (gère Double et Int)
    private static func extraireInt(_ nutriments: [String: Any], cle: String) -> Int {
        if let val = nutriments[cle] as? Double {
            return Int(val.rounded())
        }
        if let val = nutriments[cle] as? Int {
            return val
        }
        return 0
    }
}
