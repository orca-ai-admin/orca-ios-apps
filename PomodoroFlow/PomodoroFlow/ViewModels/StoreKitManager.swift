// StoreKitManager.swift — PomodoroFlow
import Foundation
import StoreKit
import Observation

@Observable
final class StoreKitManager {
    static let shared = StoreKitManager()

    var products: [Product] = []
    var purchasedProductIDs: Set<String> = []
    var isLoading = false
    var errorMessage: String?

    /// Cached premium flag so cold launches show correct UI immediately.
    var isPremium: Bool {
        if !purchasedProductIDs.isEmpty {
            UserDefaults.standard.set(true, forKey: "cachedIsPremium")
            return true
        }
        return UserDefaults.standard.bool(forKey: "cachedIsPremium")
    }

    private let productIDs = [
        "com.orcaai.pomodoroflow.yearly",
        "com.orcaai.pomodoroflow.monthly"
    ]

    private var updateListenerTask: Task<Void, Error>?

    private init() {
        updateListenerTask = listenForTransactions()
        Task {
            await loadProducts()
            await updatePurchasedProducts()
        }
    }

    deinit {
        updateListenerTask?.cancel()
    }

    // MARK: - Load

    func loadProducts() async {
        isLoading = true
        errorMessage = nil
        do {
            products = try await Product.products(for: productIDs)
            products.sort { $0.price < $1.price }
        } catch {
            errorMessage = "Unable to load products."
        }
        isLoading = false
    }

    // MARK: - Purchase

    func purchase(_ product: Product) async -> Bool {
        do {
            let result = try await product.purchase()
            switch result {
            case .success(let verification):
                let transaction = try checkVerified(verification)
                await updatePurchasedProducts()
                await transaction.finish()
                return true
            case .userCancelled, .pending:
                return false
            @unknown default:
                return false
            }
        } catch {
            errorMessage = "Purchase failed."
            return false
        }
    }

    func restorePurchases() async {
        do {
            try await AppStore.sync()
            await updatePurchasedProducts()
        } catch {
            errorMessage = "Restore failed."
        }
    }

    // MARK: - Product Accessors

    func monthlyProduct() -> Product? {
        products.first { $0.id == "com.orcaai.pomodoroflow.monthly" }
    }

    func yearlyProduct() -> Product? {
        products.first { $0.id == "com.orcaai.pomodoroflow.yearly" }
    }

    // MARK: - Private

    private func updatePurchasedProducts() async {
        var purchased: Set<String> = []
        for await result in Transaction.currentEntitlements {
            do {
                let transaction = try checkVerified(result)
                if transaction.revocationDate == nil {
                    purchased.insert(transaction.productID)
                }
            } catch {}
        }
        purchasedProductIDs = purchased
        UserDefaults.standard.set(!purchased.isEmpty, forKey: "cachedIsPremium")
    }

    private func listenForTransactions() -> Task<Void, Error> {
        Task.detached {
            for await result in Transaction.updates {
                do {
                    let transaction = try self.checkVerified(result)
                    await self.updatePurchasedProducts()
                    await transaction.finish()
                } catch {}
            }
        }
    }

    private func checkVerified<T>(_ result: VerificationResult<T>) throws -> T {
        switch result {
        case .unverified:  throw StoreError.failedVerification
        case .verified(let safe): return safe
        }
    }
}

enum StoreError: Error {
    case failedVerification
}
