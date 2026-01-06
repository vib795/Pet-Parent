import SwiftUI
import PhotosUI
import SwiftData

struct CreateFoundPostView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var petDescription = ""
    @State private var species = ""
    @State private var breed = ""
    @State private var color = ""
    @State private var foundDate = Date()
    @State private var locationName = ""
    @State private var currentLocation = ""
    @State private var contactPhone = ""
    @State private var contactEmail = ""
    @State private var selectedPhoto: PhotosPickerItem?
    @State private var photoData: Data?
    @State private var microchipNumber = ""
    @State private var notes = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Pet Description") {
                    TextField("General Description", text: $petDescription, axis: .vertical)
                        .lineLimit(2...4)

                    TextField("Species (e.g., Dog, Cat)", text: $species)

                    TextField("Breed (if known)", text: $breed)

                    TextField("Color/Markings", text: $color)

                    if !microchipNumber.isEmpty || true {
                        TextField("Microchip Number (if scanned)", text: $microchipNumber)
                    }
                }

                Section("Found Details") {
                    DatePicker("Date & Time Found", selection: $foundDate, in: ...Date())

                    TextField("Found Location", text: $locationName)
                        .textContentType(.location)

                    TextField("Current Location", text: $currentLocation)
                        .textContentType(.location)

                    Text("Where is the pet being kept safe?")
                        .font(Theme.Typography.caption)
                        .foregroundColor(.secondary)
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

                Section("Additional Notes") {
                    TextField("Notes", text: $notes, axis: .vertical)
                        .lineLimit(2...4)
                }
            }
            .navigationTitle("Report Found Pet")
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
        }
    }

    private var isValid: Bool {
        !petDescription.isEmpty && !species.isEmpty && !locationName.isEmpty && !currentLocation.isEmpty
    }

    private func createPost() {
        let location = Location(
            latitude: 37.7749,
            longitude: -122.4194,
            address: locationName
        )

        let post = FoundPost(
            petDescription: petDescription,
            species: species,
            breed: breed.isEmpty ? nil : breed,
            color: color.isEmpty ? nil : color,
            foundLocation: location,
            foundDate: foundDate,
            currentLocation: currentLocation,
            contactPhone: contactPhone.isEmpty ? nil : contactPhone,
            contactEmail: contactEmail.isEmpty ? nil : contactEmail,
            photoData: photoData,
            userId: "current-user-id",
            microchipNumber: microchipNumber.isEmpty ? nil : microchipNumber,
            notes: notes.isEmpty ? nil : notes
        )

        modelContext.insert(post)

        // Upload to backend
        Task {
            let backend = FirebaseService.shared
            try? await backend.createFoundPost(post)
        }

        dismiss()
    }
}

#Preview {
    CreateFoundPostView()
        .modelContainer(for: [FoundPost.self])
}
