import StoreKit
import Foundation

@MainActor
final class StoreService: ObservableObject {
    static let shared = StoreService()

    // Updated product IDs per brief
    let productIDs = [
        "com.orcaai.nicofree.monthly",
        "com.orcaai.nicofree.yearly"
    ]

    @Published var products: [Product] = []
    // Persist isPro to UserDefaults so cold launch doesn't flash locked UI
    @Published var isPro: Bool = UserDefaults.standard.bool(forKey: "nicofree.isPro")

    private var updateListenerTask: Task<Void, Error>?

    init() {
        updateListenerTask = listenForTransactions()
        Task {
            await loadProducts()
            await checkEntitlements()
        }
    }

    deinit {
        updateListenerTask?.cancel()
    }

    func loadProducts() async {
        do {
            let fetched = try await Product.products(for: productIDs)
            products = fetched.sorted { $0.price < $1.price }
        } catch {
            print("StoreService: failed to load products: \(error)")
        }
    }

    func purchase(_ product: Product) async throws {
        let result = try await product.purchase()
        switch result {
        case .success(let verification):
            let transaction = try checkVerified(verification)
            await updateProductStatus(transaction: transaction)
            await transaction.finish()
        case .userCancelled:
            break
        case .pending:
            break
        @unknown default:
            break
        }
    }

    func restorePurchases() async {
        do {
            try await AppStore.sync()
            await checkEntitlements()
        } catch {
            print("StoreService: restore failed: \(error)")
        }
    }

    func checkEntitlements() async {
        var hasPro = false
        for await result in Transaction.currentEntitlements {
            if case .verified(let tx) = result,
               productIDs.contains(tx.productID),
               tx.revocationDate == nil {
                hasPro = true
            }
        }
        setProStatus(hasPro)
    }

    private func listenForTransactions() -> Task<Void, Error> {
        Task.detached {
            for await result in Transaction.updates {
                do {
                    let tx = try await self.checkVerified(result)
                    await self.updateProductStatus(transaction: tx)
                    await tx.finish()
                } catch {
                    print("StoreService: transaction verification failed: \(error)")
                }
            }
        }
    }

    private func updateProductStatus(transaction: Transaction) async {
        if productIDs.contains(transaction.productID), transaction.revocationDate == nil {
            setProStatus(true)
        } else {
            await checkEntitlements()
        }
    }

    private func setProStatus(_ value: Bool) {
        isPro = value
        UserDefaults.standard.set(value, forKey: "nicofree.isPro")
    }

    private func checkVerified<T>(_ result: VerificationResult<T>) throws -> T {
        switch result {
        case .unverified:
            throw StoreError.failedVerification
        case .verified(let safe):
            return safe
        }
    }
}

enum StoreError: Error {
    case failedVerification
}
