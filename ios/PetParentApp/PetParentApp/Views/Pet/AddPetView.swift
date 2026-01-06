import SwiftUI
import PhotosUI
import SwiftData

struct AddPetView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    var isOnboarding: Bool = false
    var onComplete: (() -> Void)?

    @State private var name = ""
    @State private var species: Pet.Species = .dog
    @State private var breed = ""
    @State private var color = ""
    @State private var dateOfBirth = Date()
    @State private var weight = ""
    @State private var microchipNumber = ""
    @State private var notes = ""
    @State private var selectedPhoto: PhotosPickerItem?
    @State private var photoData: Data?

    // Food information
    @State private var foodBrand = ""
    @State private var foodProduct = ""
    @State private var foodType: PetFood.FoodType = .dryFood

    var body: some View {
        NavigationStack {
            Form {
                Section("Basic Information") {
                    TextField("Name", text: $name)

                    Picker("Species", selection: $species) {
                        ForEach(Pet.Species.allCases, id: \.self) { species in
                            HStack {
                                Text(species.icon)
                                Text(species.rawValue)
                            }
                            .tag(species)
                        }
                    }

                    TextField("Breed (optional)", text: $breed)

                    TextField("Color (optional)", text: $color)

                    DatePicker("Date of Birth", selection: $dateOfBirth, displayedComponents: .date)

                    TextField("Weight in lbs (optional)", text: $weight)
                        .keyboardType(.decimalPad)
                }

                Section("Photo") {
                    PhotosPicker(selection: $selectedPhoto, matching: .images) {
                        if let photoData = photoData,
                           let uiImage = UIImage(data: photoData) {
                            Image(uiImage: uiImage)
                                .resizable()
                                .scaledToFill()
                                .frame(height: 200)
                                .clipShape(RoundedRectangle(cornerRadius: Theme.CornerRadius.medium))
                        } else {
                            HStack {
                                Image(systemName: "camera.fill")
                                Text("Add Photo")
                            }
                        }
                    }
                }

                Section("Additional Information") {
                    TextField("Microchip Number (optional)", text: $microchipNumber)

                    TextField("Notes (optional)", text: $notes, axis: .vertical)
                        .lineLimit(3...6)
                }

                Section("Food Information") {
                    Text("This helps us match food recalls to your pet")
                        .font(Theme.Typography.caption)
                        .foregroundColor(.secondary)

                    TextField("Food Brand", text: $foodBrand)

                    TextField("Product Name", text: $foodProduct)

                    Picker("Food Type", selection: $foodType) {
                        ForEach(PetFood.FoodType.allCases, id: \.self) { type in
                            HStack {
                                Text(type.icon)
                                Text(type.rawValue)
                            }
                            .tag(type)
                        }
                    }
                }
            }
            .navigationTitle(isOnboarding ? "Add Your First Pet" : "Add Pet")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    if !isOnboarding {
                        Button("Cancel") {
                            dismiss()
                        }
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        savePet()
                    }
                    .disabled(name.isEmpty)
                }
            }
            .onChange(of: selectedPhoto) { _, newValue in
                Task {
                    if let data = try? await newValue?.loadTransferable(type: Data.self) {
                        photoData = data
                    }
                }
            }
        }
    }

    private func savePet() {
        let pet = Pet(
            name: name,
            species: species,
            breed: breed.isEmpty ? nil : breed,
            color: color.isEmpty ? nil : color,
            dateOfBirth: dateOfBirth,
            weight: Double(weight),
            microchipNumber: microchipNumber.isEmpty ? nil : microchipNumber,
            photoData: photoData,
            notes: notes.isEmpty ? nil : notes
        )

        modelContext.insert(pet)

        // Add food if provided
        if !foodBrand.isEmpty || !foodProduct.isEmpty {
            let food = PetFood(
                brandName: foodBrand,
                productName: foodProduct,
                productType: foodType,
                pet: pet
            )
            modelContext.insert(food)
        }

        if isOnboarding {
            onComplete?()
        } else {
            dismiss()
        }
    }
}

#Preview {
    AddPetView()
        .modelContainer(for: [Pet.self, PetFood.self])
}
