import SwiftUI
import SwiftData

struct AddPetFoodView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @Query(sort: \Pet.name) private var pets: [Pet]

    @State private var brandName = ""
    @State private var productName = ""
    @State private var productType: PetFood.FoodType = .dryFood
    @State private var notes = ""
    @State private var selectedPet: Pet?

    var body: some View {
        NavigationStack {
            Form {
                Section("Food Information") {
                    TextField("Brand Name", text: $brandName)

                    TextField("Product Name", text: $productName)

                    Picker("Type", selection: $productType) {
                        ForEach(PetFood.FoodType.allCases, id: \.self) { type in
                            HStack {
                                Text(type.icon)
                                Text(type.rawValue)
                            }
                            .tag(type)
                        }
                    }
                }

                if !pets.isEmpty {
                    Section("Pet") {
                        Picker("Pet", selection: $selectedPet) {
                            Text("No Pet").tag(nil as Pet?)
                            ForEach(pets) { pet in
                                Text(pet.name).tag(pet as Pet?)
                            }
                        }
                    }
                }

                Section("Notes") {
                    TextField("Notes (optional)", text: $notes, axis: .vertical)
                        .lineLimit(2...4)
                }

                Section {
                    Text("We'll check this food brand against FDA recall databases and notify you of any matches.")
                        .font(Theme.Typography.caption)
                        .foregroundColor(.secondary)
                }
            }
            .navigationTitle("Add Pet Food")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveFood()
                    }
                    .disabled(brandName.isEmpty)
                }
            }
        }
    }

    private func saveFood() {
        let food = PetFood(
            brandName: brandName,
            productName: productName,
            productType: productType,
            notes: notes.isEmpty ? nil : notes,
            pet: selectedPet
        )

        modelContext.insert(food)

        dismiss()
    }
}

#Preview {
    AddPetFoodView()
        .modelContainer(for: [PetFood.self, Pet.self])
}
