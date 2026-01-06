import SwiftUI
import PhotosUI
import MapKit
import SwiftData

struct CreateLostPostView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var subscriptionManager: SubscriptionManager

    @Query(sort: \Pet.name) private var pets: [Pet]

    @State private var selectedPet: Pet?
    @State private var customPetName = ""
    @State private var customSpecies = ""
    @State private var description = ""
    @State private var lastSeenDate = Date()
    @State private var selectedLocation: CLLocationCoordinate2D?
    @State private var locationName = ""
    @State private var alertRadius: Double = 5.0
    @State private var contactPhone = ""
    @State private var contactEmail = ""
    @State private var selectedPhoto: PhotosPickerItem?
    @State private var photoData: Data?
    @State private var reward = ""
    @State private var showingPaywall = false

    var body: some View {
        NavigationStack {
            Form {
                Section("Pet Information") {
                    if !pets.isEmpty {
                        Picker("Select Pet", selection: $selectedPet) {
                            Text("Custom Pet").tag(nil as Pet?)
                            ForEach(pets) { pet in
                                Text(pet.name).tag(pet as Pet?)
                            }
                        }
                    }

                    if selectedPet == nil {
                        TextField("Pet Name", text: $customPetName)
                        TextField("Species", text: $customSpecies)
                    }

                    TextField("Description", text: $description, axis: .vertical)
                        .lineLimit(3...6)
                }

                Section("Last Seen") {
                    DatePicker("Date & Time", selection: $lastSeenDate, in: ...Date())

                    TextField("Location Name", text: $locationName)
                        .textContentType(.location)

                    // In a real app, add map picker here
                    Button {
                        // Show map picker
                    } label: {
                        HStack {
                            Image(systemName: "map")
                            Text("Pick Location on Map")
                        }
                    }
                }

                Section("Alert Settings") {
                    VStack(alignment: .leading) {
                        Text("Alert Radius: \(Int(alertRadius)) miles")
                            .font(Theme.Typography.callout)

                        Slider(value: $alertRadius,
                               in: 1...Double(subscriptionManager.maxAlertRadius),
                               step: 1)

                        if alertRadius > 5 && subscriptionManager.subscriptionStatus == .free {
                            HStack {
                                Image(systemName: "crown.fill")
                                    .foregroundColor(.yellow)
                                Text("Larger radius requires Family Plan")
                                    .font(Theme.Typography.caption)
                                    .foregroundColor(.secondary)

                                Spacer()

                                Button("Upgrade") {
                                    showingPaywall = true
                                }
                                .font(Theme.Typography.caption)
                            }
                        }
                    }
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

                Section("Contact Information") {
                    TextField("Phone Number", text: $contactPhone)
                        .textContentType(.telephoneNumber)
                        .keyboardType(.phonePad)

                    TextField("Email", text: $contactEmail)
                        .textContentType(.emailAddress)
                        .keyboardType(.emailAddress)
                        .autocapitalization(.none)
                }

                Section("Reward (Optional)") {
                    TextField("Reward Amount", text: $reward)
                        .keyboardType(.decimalPad)
                }
            }
            .navigationTitle("Report Lost Pet")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Post") {
                        createPost()
                    }
                    .disabled(!isValid)
                }
            }
            .onChange(of: selectedPhoto) { _, newValue in
                Task {
                    if let data = try? await newValue?.loadTransferable(type: Data.self) {
                        photoData = data
                    }
                }
            }
            .sheet(isPresented: $showingPaywall) {
                PaywallView()
            }
        }
    }

    private var isValid: Bool {
        let petName = selectedPet?.name ?? customPetName
        return !petName.isEmpty && !description.isEmpty && !locationName.isEmpty
    }

    private func createPost() {
        let petName = selectedPet?.name ?? customPetName
        let species = selectedPet?.species.rawValue ?? customSpecies

        // In a real app, get actual coordinates from map picker
        let location = Location(
            latitude: 37.7749,
            longitude: -122.4194,
            address: locationName
        )

        let post = LostPost(
            petName: petName,
            species: species,
            breed: selectedPet?.breed,
            color: selectedPet?.color,
            description: description,
            lastSeenLocation: location,
            lastSeenDate: lastSeenDate,
            contactPhone: contactPhone.isEmpty ? nil : contactPhone,
            contactEmail: contactEmail.isEmpty ? nil : contactEmail,
            photoData: photoData ?? selectedPet?.photoData,
            alertRadius: min(alertRadius, Double(subscriptionManager.maxAlertRadius)),
            userId: "current-user-id", // Replace with actual user ID
            microchipNumber: selectedPet?.microchipNumber,
            reward: Double(reward)
        )

        modelContext.insert(post)

        // Upload to backend
        Task {
            let backend = FirebaseService.shared
            try? await backend.createLostPost(post)
        }

        dismiss()
    }
}

#Preview {
    CreateLostPostView()
        .environmentObject(SubscriptionManager())
        .modelContainer(for: [Pet.self, LostPost.self])
}
