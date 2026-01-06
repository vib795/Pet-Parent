import SwiftUI
import StoreKit

struct PaywallView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var subscriptionManager: SubscriptionManager

    @State private var selectedProductIndex = 0
    @State private var isPurchasing = false
    @State private var showingError = false
    @State private var errorMessage = ""

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: Theme.Spacing.xl) {
                    // Header
                    VStack(spacing: Theme.Spacing.md) {
                        Image(systemName: "crown.fill")
                            .font(.system(size: 64))
                            .foregroundColor(.yellow)

                        Text("Upgrade to Family Plan")
                            .font(Theme.Typography.largeTitle)
                            .fontWeight(.bold)
                            .multilineTextAlignment(.center)

                        Text("Unlock all features and support pet parents everywhere")
                            .font(Theme.Typography.body)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.top, Theme.Spacing.xl)

                    // Features
                    VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                        ForEach(SubscriptionManager.SubscriptionStatus.familyPlan.features, id: \.self) { feature in
                            FeatureRow(text: feature)
                        }
                    }
                    .padding()
                    .cardStyle()

                    // Products
                    if subscriptionManager.products.isEmpty {
                        ProgressView()
                            .padding()
                    } else {
                        VStack(spacing: Theme.Spacing.md) {
                            ForEach(Array(subscriptionManager.products.enumerated()), id: \.element.id) { index, product in
                                ProductCard(
                                    product: product,
                                    isSelected: selectedProductIndex == index
                                ) {
                                    selectedProductIndex = index
                                }
                            }
                        }
                    }

                    // Purchase Button
                    if !subscriptionManager.products.isEmpty {
                        Button {
                            purchase()
                        } label: {
                            if isPurchasing {
                                ProgressView()
                                    .tint(.white)
                            } else {
                                Text("Subscribe for \(subscriptionManager.products[selectedProductIndex].displayPrice)/month")
                            }
                        }
                        .primaryButtonStyle()
                        .disabled(isPurchasing || subscriptionManager.products.isEmpty)
                        .padding(.horizontal)
                    }

                    // Restore Purchases
                    Button {
                        restorePurchases()
                    } label: {
                        Text("Restore Purchases")
                            .font(Theme.Typography.callout)
                            .foregroundColor(Theme.Colors.primary)
                    }
                    .disabled(isPurchasing)

                    // Legal
                    VStack(spacing: Theme.Spacing.xs) {
                        Text("Subscription automatically renews unless cancelled at least 24 hours before the end of the current period.")
                            .font(Theme.Typography.caption)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)

                        HStack {
                            Link("Privacy Policy", destination: URL(string: "https://petparent.app/privacy")!)
                            Text("•")
                            Link("Terms of Service", destination: URL(string: "https://petparent.app/terms")!)
                        }
                        .font(Theme.Typography.caption)
                        .foregroundColor(.secondary)
                    }
                    .padding()
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") {
                        dismiss()
                    }
                }
            }
            .alert("Error", isPresented: $showingError) {
                Button("OK", role: .cancel) { }
            } message: {
                Text(errorMessage)
            }
        }
    }

    private func purchase() {
        guard !subscriptionManager.products.isEmpty else { return }

        isPurchasing = true

        Task {
            do {
                try await subscriptionManager.purchase(subscriptionManager.products[selectedProductIndex])
                await MainActor.run {
                    isPurchasing = false
                    dismiss()
                }
            } catch {
                await MainActor.run {
                    isPurchasing = false
                    errorMessage = error.localizedDescription
                    showingError = true
                }
            }
        }
    }

    private func restorePurchases() {
        isPurchasing = true

        Task {
            await subscriptionManager.restorePurchases()
            await MainActor.run {
                isPurchasing = false
                if subscriptionManager.subscriptionStatus == .familyPlan {
                    dismiss()
                }
            }
        }
    }
}

struct FeatureRow: View {
    let text: String

    var body: some View {
        HStack(alignment: .top, spacing: Theme.Spacing.md) {
            Image(systemName: "checkmark.circle.fill")
                .foregroundColor(.green)
                .font(.title3)

            Text(text)
                .font(Theme.Typography.body)
        }
    }
}

struct ProductCard: View {
    let product: Product
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(product.displayName)
                        .font(Theme.Typography.headline)
                        .foregroundColor(.primary)

                    Text(product.description)
                        .font(Theme.Typography.caption)
                        .foregroundColor(.secondary)
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 4) {
                    Text(product.displayPrice)
                        .font(Theme.Typography.title3)
                        .fontWeight(.semibold)
                        .foregroundColor(.primary)

                    Text("per month")
                        .font(Theme.Typography.caption)
                        .foregroundColor(.secondary)
                }

                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(Theme.Colors.primary)
                        .font(.title2)
                }
            }
            .padding()
            .background(isSelected ? Theme.Colors.primary.opacity(0.1) : Color(UIColor.secondarySystemBackground))
            .overlay(
                RoundedRectangle(cornerRadius: Theme.CornerRadius.medium)
                    .stroke(isSelected ? Theme.Colors.primary : Color.clear, lineWidth: 2)
            )
            .cornerRadius(Theme.CornerRadius.medium)
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    PaywallView()
        .environmentObject(SubscriptionManager())
}
