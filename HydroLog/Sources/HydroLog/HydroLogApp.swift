import SwiftUI
import SwiftData
import StoreKit

@main
struct HydroLogApp: App {
    let modelContainer: ModelContainer
    let usedFallbackContainer: Bool

    init() {
        do {
            modelContainer = try ModelContainer(for: WaterEntry.self, UserProfile.self)
            usedFallbackContainer = false
        } catch {
            // Graceful recovery: in-memory fallback so the app stays usable
            do {
                let config = ModelConfiguration(isStoredInMemoryOnly: true)
                modelContainer = try ModelContainer(
                    for: WaterEntry.self, UserProfile.self,
                    configurations: config
                )
                usedFallbackContainer = true
            } catch {
                fatalError("HydroLog: Failed to create even an in-memory model container: \(error)")
            }
        }
    }

    var body: some Scene {
        WindowGroup {
            ContentView(storageWarning: usedFallbackContainer)
                .preferredColorScheme(.dark)
                .task { await syncProStatus() }
        }
        .modelContainer(modelContainer)
    }

    @MainActor
    private func syncProStatus() async {
        var isActivePro = false
        for await result in Transaction.currentEntitlements {
            if case .verified(let transaction) = result {
                if transaction.productID == StoreService.monthlyProductID ||
                   transaction.productID == StoreService.yearlyProductID {
                    let notExpired = transaction.expirationDate.map { $0 > Date() } ?? true
                    if notExpired && transaction.revocationDate == nil {
                        isActivePro = true
                    }
                }
            }
        }

        let context = modelContainer.mainContext
        let descriptor = FetchDescriptor<UserProfile>()
        if let profile = try? context.fetch(descriptor).first {
            if profile.isPro != isActivePro {
                profile.isPro = isActivePro
                try? context.save()
            }
        }
    }
}
