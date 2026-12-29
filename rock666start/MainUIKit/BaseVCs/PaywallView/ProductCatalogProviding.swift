import ApphudSDK
import StoreKit

protocol ProductCatalogProviding: AnyObject {
    func resolveAvailableProducts() async -> [Product]
}

protocol TransactionExecuting: AnyObject {
    func executePurchase(for product: Product, completion: @escaping (FeatureAccessResult) -> Void)
    func restoreEntitlements(completion: @escaping (FeatureAccessResult) -> Void)
}

protocol SubscriptionStateChecking: AnyObject {
    var isEntitlementActive: Bool { get }
}
