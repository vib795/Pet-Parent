import StoreKit
import SwiftUI

@MainActor
class SubscriptionManager: ObservableObject {
    @Published var subscriptionStatus: SubscriptionStatus = .free
    @Published var products: [Product] = []
    @Published var isLoading = false
    @Published var error: SubscriptionError?

    private var updateListenerTask: Task<Void, Error>?
    private let productIds = ["com.petparent.family.monthly"]

    enum SubscriptionStatus {
        case free
        case familyPlan

        var displayName: String {
            switch self {
            case .free: return "Free"
            case .familyPlan: return "Family Plan"
            }
        }

        var features: [String] {
            switch self {
            case .free:
                return [
                    "Up to 10 reminders",
                    "5-mile alert radius",
                    "Basic poster templates",
                    "Single pet"
                ]
            case .familyPlan:
                return [
                    "Unlimited reminders",
                    "50-mile alert radius",
                    "Premium poster templates",
                    "Multiple pets",
                    "Household member sharing",
                    "Priority support"
                ]
            }
        }
    }

    init() {
        updateListenerTask = listenForTransactions()
        Task {
            await loadProducts()
            await updateSubscriptionStatus()
        }
    }

    deinit {
        updateListenerTask?.cancel()
    }

    // MARK: - Product Loading
    func loadProducts() async {
        isLoading = true
        defer { isLoading = false }

        do {
            let products = try await Product.products(for: productIds)
            self.products = products.sorted { $0.price < $1.price }
        } catch {
            self.error = .productLoadFailed(error)
            print("Failed to load products: \(error)")
        }
    }

    // MARK: - Purchase
    func purchase(_ product: Product) async throws {
        isLoading = true
        defer { isLoading = false }

        let result = try await product.purchase()

        switch result {
        case .success(let verification):
            let transaction = try checkVerified(verification)
            await updateSubscriptionStatus()
            await transaction.finish()

        case .userCancelled:
            throw SubscriptionError.userCancelled

        case .pending:
            throw SubscriptionError.purchasePending

        @unknown default:
            throw SubscriptionError.unknown
        }
    }

    // MARK: - Restore Purchases
    func restorePurchases() async {
        isLoading = true
        defer { isLoading = false }

        do {
            try await AppStore.sync()
            await updateSubscriptionStatus()
        } catch {
            self.error = .restoreFailed(error)
        }
    }

    // MARK: - Subscription Status
    func updateSubscriptionStatus() async {
        var hasFamilyPlan = false

        for await result in Transaction.currentEntitlements {
            do {
                let transaction = try checkVerified(result)

                if transaction.productID == "com.petparent.family.monthly" {
                    hasFamilyPlan = true
                    break
                }
            } catch {
                print("Transaction verification failed: \(error)")
            }
        }

        subscriptionStatus = hasFamilyPlan ? .familyPlan : .free
    }

    // MARK: - Transaction Listener
    private func listenForTransactions() -> Task<Void, Error> {
        Task.detached {
            for await result in Transaction.updates {
                do {
                    let transaction = try self.checkVerified(result)
                    await self.updateSubscriptionStatus()
                    await transaction.finish()
                } catch {
                    print("Transaction verification failed: \(error)")
                }
            }
        }
    }

    // MARK: - Verification
    private func checkVerified<T>(_ result: VerificationResult<T>) throws -> T {
        switch result {
        case .unverified:
            throw SubscriptionError.verificationFailed
        case .verified(let safe):
            return safe
        }
    }

    // MARK: - Entitlements
    var hasUnlimitedReminders: Bool {
        subscriptionStatus == .familyPlan
    }

    var maxAlertRadius: Double {
        subscriptionStatus == .familyPlan ? 50.0 : 5.0
    }

    var maxReminders: Int {
        subscriptionStatus == .familyPlan ? Int.max : 10
    }

    var hasPremiumTemplates: Bool {
        subscriptionStatus == .familyPlan
    }

    func canAddReminder(currentCount: Int) -> Bool {
        hasUnlimitedReminders || currentCount < maxReminders
    }

    // MARK: - Start Monitoring
    func startMonitoring() async {
        await loadProducts()
        await updateSubscriptionStatus()
    }
}

// MARK: - Errors
enum SubscriptionError: LocalizedError, Identifiable {
    case productLoadFailed(Error)
    case purchaseFailed(Error)
    case userCancelled
    case purchasePending
    case verificationFailed
    case restoreFailed(Error)
    case unknown

    var id: String {
        errorDescription ?? "unknown"
    }

    var errorDescription: String? {
        switch self {
        case .productLoadFailed(let error):
            return "Failed to load products: \(error.localizedDescription)"
        case .purchaseFailed(let error):
            return "Purchase failed: \(error.localizedDescription)"
        case .userCancelled:
            return "Purchase was cancelled"
        case .purchasePending:
            return "Purchase is pending approval"
        case .verificationFailed:
            return "Transaction verification failed"
        case .restoreFailed(let error):
            return "Failed to restore purchases: \(error.localizedDescription)"
        case .unknown:
            return "An unknown error occurred"
        }
    }
}
