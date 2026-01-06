import SwiftUI

struct RecallDetailView: View {
    let recall: RecallItem
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                    // Alert Banner
                    if recall.affectsUserPets {
                        HStack {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .foregroundColor(.white)

                            Text("This recall may affect your pet's food")
                                .font(Theme.Typography.callout)
                                .fontWeight(.semibold)
                                .foregroundColor(.white)
                        }
                        .padding()
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color.orange)
                        .cornerRadius(Theme.CornerRadius.medium)
                    }

                    // Severity Level
                    HStack {
                        Text("Severity:")
                            .font(Theme.Typography.headline)

                        Text(recall.severityLevel.rawValue)
                            .font(Theme.Typography.body)
                            .padding(.horizontal, Theme.Spacing.sm)
                            .padding(.vertical, Theme.Spacing.xs)
                            .background(Color(recall.severityLevel.color).opacity(0.2))
                            .foregroundColor(Color(recall.severityLevel.color))
                            .cornerRadius(Theme.CornerRadius.small)
                    }

                    Divider()

                    // Product Information
                    VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                        Text("Product Information")
                            .font(Theme.Typography.title3)
                            .fontWeight(.semibold)

                        DetailRow(label: "Brand", value: recall.brandName)
                        DetailRow(label: "Product", value: recall.productDescription)
                        DetailRow(label: "Type", value: recall.productType)

                        if let firmName = recall.firmName {
                            DetailRow(label: "Manufacturer", value: firmName)
                        }
                    }

                    Divider()

                    // Recall Information
                    VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                        Text("Recall Details")
                            .font(Theme.Typography.title3)
                            .fontWeight(.semibold)

                        DetailRow(label: "Recall Number", value: recall.recallNumber)
                        DetailRow(label: "Date", value: formatDate(recall.recallDate))
                        DetailRow(label: "Status", value: recall.status)

                        VStack(alignment: .leading, spacing: 4) {
                            Text("Reason")
                                .font(Theme.Typography.callout)
                                .fontWeight(.medium)
                                .foregroundColor(.secondary)

                            Text(recall.reason)
                                .font(Theme.Typography.body)
                        }

                        if let distribution = recall.distributionPattern {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Distribution")
                                    .font(Theme.Typography.callout)
                                    .fontWeight(.medium)
                                    .foregroundColor(.secondary)

                                Text(distribution)
                                    .font(Theme.Typography.body)
                            }
                        }
                    }

                    Divider()

                    // Recommendations
                    VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                        Text("What Should I Do?")
                            .font(Theme.Typography.title3)
                            .fontWeight(.semibold)

                        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                            RecommendationItem(text: "Stop feeding this product to your pet immediately")
                            RecommendationItem(text: "Contact your veterinarian if your pet shows any signs of illness")
                            RecommendationItem(text: "Return the product to the place of purchase for a refund")
                            RecommendationItem(text: "Report any adverse effects to the FDA")
                        }
                    }

                    // Link to Source
                    if let sourceURL = recall.sourceURL,
                       let url = URL(string: sourceURL) {
                        Link(destination: url) {
                            HStack {
                                Text("View Official FDA Report")
                                    .font(Theme.Typography.callout)

                                Image(systemName: "arrow.up.right.square")
                            }
                        }
                        .buttonStyle(.bordered)
                    }

                    // Disclaimer
                    Text("This information is provided for informational purposes only and should not be considered medical or veterinary advice. Always consult with your veterinarian regarding your pet's health.")
                        .font(Theme.Typography.caption)
                        .foregroundColor(.secondary)
                        .padding()
                        .background(Color(UIColor.secondarySystemBackground))
                        .cornerRadius(Theme.CornerRadius.small)
                }
                .padding()
            }
            .navigationTitle("Recall Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }

    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .long
        return formatter.string(from: date)
    }
}

struct DetailRow: View {
    let label: String
    let value: String

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label)
                .font(Theme.Typography.callout)
                .fontWeight(.medium)
                .foregroundColor(.secondary)

            Text(value)
                .font(Theme.Typography.body)
        }
    }
}

struct RecommendationItem: View {
    let text: String

    var body: some View {
        HStack(alignment: .top, spacing: Theme.Spacing.sm) {
            Image(systemName: "checkmark.circle.fill")
                .foregroundColor(Theme.Colors.primary)
                .font(.body)

            Text(text)
                .font(Theme.Typography.body)
        }
    }
}

#Preview {
    RecallDetailView(recall: RecallItem(
        recallNumber: "RCL-2024-001",
        productDescription: "Premium Dog Food",
        brandName: "PetCo",
        productType: "Pet Food",
        reason: "Potential contamination with Salmonella",
        recallDate: Date(),
        status: "Active"
    ))
}
