import Foundation
import StoreKit
import Observation

@MainActor
@Observable
final class StoreService {
    static let monthlyProductID = "com.orcaai.hydrolog.monthly"
    static let yearlyProductID  = "com.orcaai.hydrolog.yearly"

    var products: [Product] = []
    var isPro: Bool = false
    var purchaseError: String? = nil
    var isLoading: Bool = false

    // nonisolated(unsafe): Task.cancel() is thread-safe
    nonisolated(unsafe) private var updatesTask: Task<Void, Never>?

    init() {
        updatesTask = Task { await listenForTransactions() }
        Task {
            await loadProducts()
            await checkEntitlements()
        }
    }

    nonisolated func cancel() {
        updatesTask?.cancel()
    }

    func loadProducts() async {
        isLoading = true
        defer { isLoading = false }
        do {
            products = try await Product.products(for: [
                Self.monthlyProductID,
                Self.yearlyProductID
            ])
            products.sort { $0.price < $1.price }
        } catch {
            purchaseError = error.localizedDescription
        }
    }

    func purchase(_ product: Product) async {
        isLoading = true
        defer { isLoading = false }
        purchaseError = nil
        do {
            let result = try await product.purchase()
            switch result {
            case .success(let verification):
                let transaction = try checkVerified(verification)
                isPro = true
                await transaction.finish()
            case .userCancelled, .pending:
                break
            @unknown default:
                break
            }
        } catch {
            purchaseError = error.localizedDescription
        }
    }

    func restorePurchases() async {
        do {
            try await AppStore.sync()
            await checkEntitlements()
        } catch {
            purchaseError = error.localizedDescription
        }
    }

    func checkEntitlements() async {
        for await result in Transaction.currentEntitlements {
            if case .verified(let transaction) = result {
                if transaction.productID == Self.monthlyProductID ||
                   transaction.productID == Self.yearlyProductID {
                    let notExpired = transaction.expirationDate.map { $0 > Date() } ?? true
                    isPro = notExpired && transaction.revocationDate == nil
                }
            }
        }
    }

    private func listenForTransactions() async {
        for await result in Transaction.updates {
            if case .verified(let transaction) = result {
                if transaction.productID == Self.monthlyProductID ||
                   transaction.productID == Self.yearlyProductID {
                    let notExpired = transaction.expirationDate.map { $0 > Date() } ?? true
                    isPro = notExpired && transaction.revocationDate == nil
                }
                await transaction.finish()
            }
        }
    }

    private func checkVerified<T>(_ result: VerificationResult<T>) throws -> T {
        switch result {
        case .unverified: throw StoreError.failedVerification
        case .verified(let value): return value
        }
    }
}

enum StoreError: LocalizedError {
    case failedVerification
    var errorDescription: String? { "Transaction verification failed." }
}
