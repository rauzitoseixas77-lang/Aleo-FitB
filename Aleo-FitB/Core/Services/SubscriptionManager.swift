import Foundation
import StoreKit
import Observation

@MainActor
@Observable
final class SubscriptionManager {

    // MARK: - Product IDs

    static let monthlyProductId = "com.ironforge.premium.monthly"
    static let yearlyProductId = "com.ironforge.premium.yearly"
    private static let productIds: Set<String> = [monthlyProductId, yearlyProductId]

    // MARK: - State

    /// All users have full access — premium distinction removed.
    private(set) var isPremium = true
    private(set) var products: [Product] = []
    private(set) var purchasedProductId: String?
    private(set) var isLoading = false
    private(set) var errorMessage: String?

    private nonisolated(unsafe) var updateListenerTask: Task<Void, Never>?

    // MARK: - Lifecycle

    nonisolated init() {
        updateListenerTask = listenForTransactions()
    }

    deinit {
        updateListenerTask?.cancel()
    }

    // MARK: - Public API

    func loadProducts() async {
        do {
            products = try await Product.products(for: Self.productIds)
                .sorted { $0.price < $1.price }
        } catch {
            errorMessage = "Failed to load products"
        }
    }

    func checkEntitlements() async {
        // All users have full access — keep isPremium = true regardless of StoreKit state.
        // Still track purchased product for potential future use.
        for await result in Transaction.currentEntitlements {
            if case .verified(let transaction) = result {
                if Self.productIds.contains(transaction.productID),
                   transaction.revocationDate == nil {
                    purchasedProductId = transaction.productID
                }
            }
        }
    }

    func purchase(_ product: Product) async throws {
        isLoading = true
        defer { isLoading = false }

        let result = try await product.purchase()

        switch result {
        case .success(let verification):
            switch verification {
            case .verified(let transaction):
                await transaction.finish()
                isPremium = true
                purchasedProductId = transaction.productID
            case .unverified:
                throw SubscriptionError.verificationFailed
            }
        case .userCancelled:
            throw SubscriptionError.userCancelled
        case .pending:
            throw SubscriptionError.purchasePending
        @unknown default:
            throw SubscriptionError.unknown
        }
    }

    func restorePurchases() async throws {
        isLoading = true
        defer { isLoading = false }

        try await AppStore.sync()
        await checkEntitlements()
    }


    // MARK: - Private

    private nonisolated func listenForTransactions() -> Task<Void, Never> {
        Task.detached { [weak self] in
            for await result in Transaction.updates {
                if case .verified(let transaction) = result {
                    await transaction.finish()
                    await self?.checkEntitlements()
                }
            }
        }
    }
}

// MARK: - Error Types

enum SubscriptionError: LocalizedError, Equatable {
    case productNotFound
    case verificationFailed
    case userCancelled
    case purchasePending
    case noPurchasesFound
    case unknown

    var errorDescription: String? {
        switch self {
        case .productNotFound:
            return "Product not found in the App Store"
        case .verificationFailed:
            return "Purchase verification failed"
        case .userCancelled:
            return "Purchase was cancelled"
        case .purchasePending:
            return "Purchase is pending approval"
        case .noPurchasesFound:
            return "No previous purchases found"
        case .unknown:
            return "An unknown error occurred"
        }
    }
}
