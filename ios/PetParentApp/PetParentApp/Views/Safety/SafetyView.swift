import SwiftUI
import SwiftData

struct SafetyView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \RecallItem.recallDate, order: .reverse) private var allRecalls: [RecallItem]
    @Query(sort: \PetFood.brandName) private var petFoods: [PetFood]

    @State private var isRefreshing = false
    @State private var showingAddFood = false
    @State private var selectedRecall: RecallItem?
    @State private var showFilter = false
    @State private var filterAffectedOnly = false

    var filteredRecalls: [RecallItem] {
        if filterAffectedOnly {
            return allRecalls.filter { $0.affectsUserPets }
        }
        return allRecalls
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // My Foods Section
                if !petFoods.isEmpty {
                    myFoodsSection
                        .padding()
                }

                // Filter toggle
                Toggle("Show only affecting my pets", isOn: $filterAffectedOnly)
                    .padding(.horizontal)
                    .padding(.vertical, Theme.Spacing.sm)

                // Recalls List
                if filteredRecalls.isEmpty {
                    emptyState
                } else {
                    List {
                        ForEach(filteredRecalls) { recall in
                            RecallRowView(recall: recall)
                                .onTapGesture {
                                    selectedRecall = recall
                                }
                        }
                    }
                    .listStyle(.plain)
                    .refreshable {
                        await refreshRecalls()
                    }
                }
            }
            .navigationTitle("Pet Food Safety")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Menu {
                        Button {
                            showingAddFood = true
                        } label: {
                            Label("Add Pet Food", systemImage: "plus")
                        }

                        Button {
                            Task {
                                await refreshRecalls()
                            }
                        } label: {
                            Label("Refresh Recalls", systemImage: "arrow.clockwise")
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                    }
                }
            }
            .sheet(isPresented: $showingAddFood) {
                AddPetFoodView()
            }
            .sheet(item: $selectedRecall) { recall in
                RecallDetailView(recall: recall)
            }
        }
    }

    private var myFoodsSection: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            HStack {
                Text("My Pet Foods")
                    .font(Theme.Typography.title3)
                    .fontWeight(.semibold)

                Spacer()

                Button("Add") {
                    showingAddFood = true
                }
                .font(Theme.Typography.callout)
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: Theme.Spacing.sm) {
                    ForEach(petFoods) { food in
                        PetFoodCard(food: food)
                    }
                }
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: Theme.Spacing.lg) {
            Spacer()

            Image(systemName: "shield.checkmark.fill")
                .font(.system(size: 64))
                .foregroundColor(.green)

            Text(filterAffectedOnly ? "No recalls affecting your pets" : "No recalls found")
                .font(Theme.Typography.title2)
                .fontWeight(.semibold)

            Text("We monitor FDA recalls daily and will notify you if any match your pet's food")
                .font(Theme.Typography.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, Theme.Spacing.xl)

            if petFoods.isEmpty {
                Button {
                    showingAddFood = true
                } label: {
                    Text("Add Pet Food")
                }
                .primaryButtonStyle()
                .padding(.horizontal, Theme.Spacing.xl)
            }

            Spacer()
        }
    }

    private func refreshRecalls() async {
        isRefreshing = true
        defer { isRefreshing = false }

        do {
            let recallService = RecallService.shared
            let newRecalls = try await recallService.fetchRecalls()

            // Add new recalls to database
            for recall in newRecalls {
                // Check if already exists
                let exists = allRecalls.contains { $0.recallNumber == recall.recallNumber }
                if !exists {
                    // Check if affects user's pets
                    for food in petFoods {
                        if food.matches(recall: recall) {
                            recall.affectsUserPets = true
                            break
                        }
                    }

                    modelContext.insert(recall)

                    // Send notification if affects user's pets
                    if recall.affectsUserPets {
                        try? await NotificationManager.shared.scheduleRecallAlert(for: recall)
                    }
                }
            }
        } catch {
            print("Failed to refresh recalls: \(error)")
        }
    }
}

struct RecallRowView: View {
    let recall: RecallItem

    var body: some View {
        HStack(alignment: .top, spacing: Theme.Spacing.md) {
            // Severity indicator
            RoundedRectangle(cornerRadius: 4)
                .fill(Color(recall.severityLevel.color))
                .frame(width: 4)

            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(recall.brandName)
                        .font(Theme.Typography.headline)

                    if recall.affectsUserPets {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .foregroundColor(.orange)
                    }
                }

                Text(recall.productDescription)
                    .font(Theme.Typography.body)
                    .foregroundColor(.secondary)
                    .lineLimit(2)

                Text(recall.reason)
                    .font(Theme.Typography.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(1)

                Text(formatDate(recall.recallDate))
                    .font(Theme.Typography.caption)
                    .foregroundColor(.secondary)
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding(.vertical, 8)
    }

    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return formatter.string(from: date)
    }
}

struct PetFoodCard: View {
    let food: PetFood

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(food.productType.icon)
                    .font(.title2)
                Spacer()
            }

            Text(food.brandName)
                .font(Theme.Typography.callout)
                .fontWeight(.semibold)
                .lineLimit(1)

            Text(food.productName)
                .font(Theme.Typography.caption)
                .foregroundColor(.secondary)
                .lineLimit(2)

            if let pet = food.pet {
                Text(pet.name)
                    .font(Theme.Typography.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .frame(width: 150)
        .cardStyle()
    }
}

#Preview {
    SafetyView()
        .modelContainer(for: [RecallItem.self, PetFood.self, Pet.self])
}
