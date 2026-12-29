import ApphudSDK
import StoreKit

final class DefaultProductCatalogResolver: ProductCatalogProviding {
    func resolveAvailableProducts() async -> [Product] {
        do {
            return try await Apphud.fetchProducts()
        } catch {
            return []
        }
    }
}
