import Foundation
import StoreKit
import SwiftUI

@MainActor
final class StoreKitService: ObservableObject {
    static let shared = StoreKitService()

    private let yearlyID  = "com.orcaai.habitstack.yearly"
    private let monthlyID = "com.orcaai.habitstack.monthly"

    @Published var yearlyProduct:  Product?
    @Published var monthlyProduct: Product?
    @Published var isPro:          Bool     = false
    @Published var isLoading:      Bool     = false

    private var updates: Task<Void, Never>?

    private init() {
        updates = Task { await listenForTransactions() }
        Task { await loadProducts() }
        Task { await refreshPurchaseStatus() }
    }

    deinit { updates?.cancel() }

    // MARK: - Products
    func loadProducts() async {
        do {
            let products = try await Product.products(for: [yearlyID, monthlyID])
            yearlyProduct  = products.first { $0.id == yearlyID }
            monthlyProduct = products.first { $0.id == monthlyID }
        } catch {
            print("[StoreKit] loadProducts error: \(error)")
        }
    }

    // MARK: - Purchase
    func purchase(_ product: Product) async throws {
        isLoading = true
        defer { isLoading = false }
        let result = try await product.purchase()
        switch result {
        case .success(let verification):
            switch verification {
            case .verified(let transaction):
                await transaction.finish()
                await refreshPurchaseStatus()
            case .unverified:
                break
            }
        case .userCancelled, .pending:
            break
        @unknown default:
            break
        }
    }

    // MARK: - Restore
    func restore() async {
        isLoading = true
        defer { isLoading = false }
        do {
            try await AppStore.sync()
            await refreshPurchaseStatus()
        } catch {
            print("[StoreKit] restore error: \(error)")
        }
    }

    // MARK: - Status
    func refreshPurchaseStatus() async {
        for await result in Transaction.currentEntitlements {
            if case .verified(let transaction) = result {
                if [yearlyID, monthlyID].contains(transaction.productID)
                    && transaction.revocationDate == nil
                {
                    isPro = true
                    return
                }
            }
        }
        isPro = false
    }

    // MARK: - Limits
    var freeHabitLimit: Int  { 5 }
    var freeChainLimit: Int  { 1 }

    func canAddHabit(currentCount: Int) -> Bool {
        isPro || currentCount < freeHabitLimit
    }
    func canAddChain(currentCount: Int) -> Bool {
        isPro || currentCount < freeChainLimit
    }

    // MARK: - Transaction listener
    private func listenForTransactions() async {
        for await result in Transaction.updates {
            if case .verified(let transaction) = result {
                await transaction.finish()
                await refreshPurchaseStatus()
            }
        }
    }

    // MARK: - Price Strings
    var yearlyPriceString:  String { yearlyProduct?.displayPrice  ?? "$24.99/yr" }
    var monthlyPriceString: String { monthlyProduct?.displayPrice ?? "$3.99/mo"  }
}
