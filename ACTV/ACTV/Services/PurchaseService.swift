import Foundation
import StoreKit

protocol PurchaseServiceProtocol {
    var isPremium: Bool { get }
    func loadProducts() async throws -> [Product]
    func purchase(_ product: Product) async throws -> Bool
    func restorePurchases() async throws
}

final class PurchaseService: PurchaseServiceProtocol, ObservableObject {
    static let shared = PurchaseService()

    @Published private(set) var isPremium: Bool = false

    private let productID = "com.actv.premium.monthly"

    private init() {
        // Load saved premium status
        isPremium = UserDefaults.standard.bool(forKey: "is_premium")

        // In production, start transaction listener
        // Task { await listenForTransactions() }
    }

    func loadProducts() async throws -> [Product] {
        // Load products from App Store Connect
        let products = try await Product.products(for: [productID])
        return products
    }

    func purchase(_ product: Product) async throws -> Bool {
        let result = try await product.purchase()

        switch result {
        case .success(let verification):
            // Verify transaction
            switch verification {
            case .verified(let transaction):
                // Grant access
                await transaction.finish()
                await MainActor.run {
                    self.isPremium = true
                    UserDefaults.standard.set(true, forKey: "is_premium")
                }
                return true
            case .unverified:
                return false
            }
        case .userCancelled:
            return false
        case .pending:
            return false
        @unknown default:
            return false
        }
    }

    func restorePurchases() async throws {
        // Restore purchases
        for await result in Transaction.currentEntitlements {
            switch result {
            case .verified(let transaction):
                if transaction.productID == productID {
                    await MainActor.run {
                        self.isPremium = true
                        UserDefaults.standard.set(true, forKey: "is_premium")
                    }
                }
            case .unverified:
                break
            }
        }
    }

    // MARK: - Development Helper

    func togglePremiumForDev() {
        isPremium.toggle()
        UserDefaults.standard.set(isPremium, forKey: "is_premium")
    }
}
