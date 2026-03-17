import Foundation
import StoreKit
import Observation

@Observable
final class StoreViewModel {
    var isPremium: Bool = false
    var monthlyProduct: Product?
    var yearlyProduct: Product?
    var isLoading: Bool = false
    var errorMessage: String?

    private let monthlyID = "com.orcaai.gratitudelog.monthly"
    private let yearlyID  = "com.orcaai.gratitudelog.yearly"

    init() {
        // Restore cached premium state immediately to avoid flash
        isPremium = UserDefaults.standard.bool(forKey: "isPremium")
        Task {
            await loadProducts()
            await refreshPurchaseStatus()
        }
    }

    @MainActor
    func loadProducts() async {
        isLoading = true
        do {
            let products = try await Product.products(for: [monthlyID, yearlyID])
            for product in products {
                switch product.id {
                case monthlyID: monthlyProduct = product
                case yearlyID:  yearlyProduct  = product
                default:        break
                }
            }
        } catch {
            errorMessage = "Unable to load products: \(error.localizedDescription)"
        }
        isLoading = false
    }

    @MainActor
    func purchase(_ product: Product) async {
        isLoading = true
        errorMessage = nil
        do {
            let result = try await product.purchase()
            switch result {
            case .success(let verification):
                let transaction = try checkVerified(verification)
                await transaction.finish()
                isPremium = true
                persistPremium(true)
            case .userCancelled, .pending:
                break
            @unknown default:
                break
            }
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }

    @MainActor
    func restorePurchases() async {
        isLoading = true
        do {
            try await AppStore.sync()
            await refreshPurchaseStatus()
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }

    @MainActor
    func refreshPurchaseStatus() async {
        var found = false
        for await result in Transaction.currentEntitlements {
            if case .verified(let tx) = result,
               tx.productID == monthlyID || tx.productID == yearlyID {
                found = true
                break
            }
        }
        isPremium = found
        persistPremium(found)
    }

    // MARK: - Helpers

    private func checkVerified<T>(_ result: VerificationResult<T>) throws -> T {
        switch result {
        case .unverified: throw StoreError.failedVerification
        case .verified(let value): return value
        }
    }

    private func persistPremium(_ value: Bool) {
        UserDefaults.standard.set(value, forKey: "isPremium")
    }

    enum StoreError: Error {
        case failedVerification
    }
}
