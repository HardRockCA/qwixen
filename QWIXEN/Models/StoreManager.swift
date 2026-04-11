import StoreKit
import Combine

class StoreManager: ObservableObject {
    static let shared = StoreManager()

    static let monthlyID = "com.qwixen.premium.monthly"
    static let annualID = "com.qwixen.premium.annual"

    @Published var products: [Product] = []
    @Published var isSubscribed: Bool = false
    @Published var purchaseInProgress: Bool = false
    @Published var purchaseError: Bool = false

    private var updateListenerTask: Task<Void, Error>?

    init() {
        updateListenerTask = listenForTransactions()
        Task {
            await loadProducts()
            await checkSubscriptionStatus()
        }
    }

    deinit {
        updateListenerTask?.cancel()
    }

    // MARK: - Load Products
    func loadProducts() async {
        do {
            let loaded = try await Product.products(for: [Self.monthlyID, Self.annualID])
            let sorted = loaded.sorted { $0.price < $1.price }
            await MainActor.run { products = sorted }
        } catch {
            print("StoreManager: Failed to load products: \(error)")
        }
    }

    // MARK: - Purchase
    func purchase(_ product: Product) async -> Bool {
        await MainActor.run { purchaseInProgress = true }
        defer { Task { await MainActor.run { self.purchaseInProgress = false } } }

        do {
            let result = try await product.purchase()
            switch result {
            case .success(let verification):
                let transaction = try checkVerified(verification)
                await transaction.finish()
                await checkSubscriptionStatus()
                return true
            case .userCancelled:
                return false
            case .pending:
                return false
            @unknown default:
                return false
            }
        } catch {
            print("StoreManager: Purchase failed: \(error)")
            await MainActor.run { purchaseError = true }
            return false
        }
    }

    // MARK: - Restore
    func restorePurchases() async {
        do {
            try await AppStore.sync()
        } catch {
            print("StoreManager: Restore failed: \(error)")
        }
        await checkSubscriptionStatus()
    }

    // MARK: - Check Status
    func checkSubscriptionStatus() async {
        var subscribed = false
        for await result in Transaction.currentEntitlements {
            if case .verified(let transaction) = result {
                if transaction.productID == Self.monthlyID || transaction.productID == Self.annualID {
                    if transaction.revocationDate == nil {
                        subscribed = true
                        break
                    }
                }
            }
        }
        await MainActor.run { isSubscribed = subscribed }
    }

    // MARK: - Transaction Listener
    private func listenForTransactions() -> Task<Void, Error> {
        Task.detached { [weak self] in
            for await result in Transaction.updates {
                if case .verified(let transaction) = result {
                    await transaction.finish()
                    await self?.checkSubscriptionStatus()
                }
            }
        }
    }

    private func checkVerified<T>(_ result: VerificationResult<T>) throws -> T {
        switch result {
        case .unverified:
            throw StoreError.failedVerification
        case .verified(let safe):
            return safe
        }
    }

    // MARK: - Helpers
    var monthlyProduct: Product? {
        products.first { $0.id == Self.monthlyID }
    }

    var annualProduct: Product? {
        products.first { $0.id == Self.annualID }
    }
}

enum StoreError: LocalizedError {
    case failedVerification

    var errorDescription: String? {
        switch self {
        case .failedVerification:
            return "Transaction verification failed."
        }
    }
}
