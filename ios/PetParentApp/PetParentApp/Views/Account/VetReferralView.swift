import SwiftUI
import MapKit

struct VetReferralView: View {
    @State private var searchText = ""
    @State private var selectedVet: VetListing?
    @State private var showingRequestForm = false

    // Mock vet listings - in a real app, this would come from an API or database
    let mockVets = [
        VetListing(
            name: "Happy Paws Veterinary Clinic",
            address: "123 Main St, San Francisco, CA 94102",
            phone: "(555) 123-4567",
            distance: 0.5,
            rating: 4.8,
            specialties: ["General Care", "Surgery", "Emergency"]
        ),
        VetListing(
            name: "Pet Care Center",
            address: "456 Oak Ave, San Francisco, CA 94103",
            phone: "(555) 234-5678",
            distance: 1.2,
            rating: 4.6,
            specialties: ["General Care", "Dental"]
        ),
        VetListing(
            name: "Emergency Animal Hospital",
            address: "789 Pine St, San Francisco, CA 94104",
            phone: "(555) 345-6789",
            distance: 2.1,
            rating: 4.9,
            specialties: ["Emergency", "24/7 Care"]
        )
    ]

    var filteredVets: [VetListing] {
        if searchText.isEmpty {
            return mockVets
        }
        return mockVets.filter {
            $0.name.localizedCaseInsensitiveContains(searchText) ||
            $0.specialties.contains { $0.localizedCaseInsensitiveContains(searchText) }
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            // Search Bar
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.secondary)

                TextField("Search vets or specialties", text: $searchText)
            }
            .padding()
            .background(Color(UIColor.secondarySystemBackground))
            .cornerRadius(Theme.CornerRadius.medium)
            .padding()

            // Vet List
            List {
                ForEach(filteredVets) { vet in
                    VetListingRow(vet: vet)
                        .onTapGesture {
                            selectedVet = vet
                        }
                }
            }
            .listStyle(.plain)
        }
        .navigationTitle("Find a Vet")
        .sheet(item: $selectedVet) { vet in
            VetDetailView(vet: vet)
        }
    }
}

struct VetListing: Identifiable {
    let id = UUID()
    let name: String
    let address: String
    let phone: String
    let distance: Double
    let rating: Double
    let specialties: [String]
}

struct VetListingRow: View {
    let vet: VetListing

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            HStack {
                Text(vet.name)
                    .font(Theme.Typography.headline)

                Spacer()

                HStack(spacing: 4) {
                    Image(systemName: "star.fill")
                        .foregroundColor(.yellow)
                        .font(.caption)
                    Text(String(format: "%.1f", vet.rating))
                        .font(Theme.Typography.caption)
                        .foregroundColor(.secondary)
                }
            }

            Text(vet.address)
                .font(Theme.Typography.body)
                .foregroundColor(.secondary)

            HStack {
                Image(systemName: "phone.fill")
                    .font(.caption)
                Text(vet.phone)
                    .font(Theme.Typography.callout)
            }
            .foregroundColor(Theme.Colors.primary)

            HStack {
                Image(systemName: "location.fill")
                    .font(.caption)
                Text(String(format: "%.1f miles away", vet.distance))
                    .font(Theme.Typography.caption)
                    .foregroundColor(.secondary)

                Spacer()

                // Specialties
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 4) {
                        ForEach(vet.specialties, id: \.self) { specialty in
                            Text(specialty)
                                .font(Theme.Typography.caption)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(Theme.Colors.primary.opacity(0.1))
                                .foregroundColor(Theme.Colors.primary)
                                .cornerRadius(Theme.CornerRadius.small)
                        }
                    }
                }
            }
        }
        .padding(.vertical, 8)
    }
}

struct VetDetailView: View {
    @Environment(\.dismiss) private var dismiss
    let vet: VetListing

    @State private var showingRequestForm = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                    // Header
                    VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                        Text(vet.name)
                            .font(Theme.Typography.title1)
                            .fontWeight(.bold)

                        HStack {
                            ForEach(0..<5) { index in
                                Image(systemName: index < Int(vet.rating) ? "star.fill" : "star")
                                    .foregroundColor(.yellow)
                            }
                            Text(String(format: "%.1f", vet.rating))
                                .font(Theme.Typography.body)
                                .foregroundColor(.secondary)
                        }
                    }

                    Divider()

                    // Contact Info
                    VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                        HStack {
                            Image(systemName: "location.fill")
                                .foregroundColor(Theme.Colors.primary)
                            Text(vet.address)
                        }

                        HStack {
                            Image(systemName: "phone.fill")
                                .foregroundColor(Theme.Colors.primary)
                            Text(vet.phone)
                        }

                        HStack {
                            Image(systemName: "location.circle.fill")
                                .foregroundColor(Theme.Colors.primary)
                            Text(String(format: "%.1f miles away", vet.distance))
                        }
                    }

                    Divider()

                    // Specialties
                    VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                        Text("Specialties")
                            .font(Theme.Typography.headline)

                        FlowLayout(spacing: 8) {
                            ForEach(vet.specialties, id: \.self) { specialty in
                                Text(specialty)
                                    .font(Theme.Typography.callout)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 6)
                                    .background(Theme.Colors.primary.opacity(0.1))
                                    .foregroundColor(Theme.Colors.primary)
                                    .cornerRadius(Theme.CornerRadius.small)
                            }
                        }
                    }

                    Divider()

                    // Actions
                    VStack(spacing: Theme.Spacing.md) {
                        Button {
                            if let url = URL(string: "tel://\(vet.phone.replacingOccurrences(of: " ", with: "").replacingOccurrences(of: "(", with: "").replacingOccurrences(of: ")", with: "").replacingOccurrences(of: "-", with: ""))") {
                                UIApplication.shared.open(url)
                            }
                        } label: {
                            HStack {
                                Image(systemName: "phone.fill")
                                Text("Call")
                            }
                        }
                        .primaryButtonStyle()

                        Button {
                            // Open Maps
                            let address = vet.address.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
                            if let url = URL(string: "http://maps.apple.com/?q=\(address)") {
                                UIApplication.shared.open(url)
                            }
                        } label: {
                            HStack {
                                Image(systemName: "map.fill")
                                Text("Directions")
                            }
                        }
                        .secondaryButtonStyle()

                        Button {
                            showingRequestForm = true
                        } label: {
                            HStack {
                                Image(systemName: "calendar.badge.plus")
                                Text("Request Appointment")
                            }
                        }
                        .secondaryButtonStyle()
                    }
                }
                .padding()
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
            .sheet(isPresented: $showingRequestForm) {
                AppointmentRequestForm(vet: vet)
            }
        }
    }
}

struct AppointmentRequestForm: View {
    @Environment(\.dismiss) private var dismiss
    let vet: VetListing

    @State private var name = ""
    @State private var email = ""
    @State private var phone = ""
    @State private var petName = ""
    @State private var preferredDate = Date()
    @State private var notes = ""
    @State private var isSubmitting = false

    var body: some View {
        NavigationStack {
            Form {
                Section("Your Information") {
                    TextField("Name", text: $name)
                    TextField("Email", text: $email)
                        .textContentType(.emailAddress)
                        .keyboardType(.emailAddress)
                        .autocapitalization(.none)
                    TextField("Phone", text: $phone)
                        .textContentType(.telephoneNumber)
                        .keyboardType(.phonePad)
                }

                Section("Appointment Details") {
                    TextField("Pet Name", text: $petName)
                    DatePicker("Preferred Date", selection: $preferredDate, in: Date()...)
                    TextField("Reason for Visit", text: $notes, axis: .vertical)
                        .lineLimit(3...6)
                }

                Section {
                    Text("This is a request only. The vet clinic will contact you to confirm your appointment.")
                        .font(Theme.Typography.caption)
                        .foregroundColor(.secondary)
                }
            }
            .navigationTitle("Request Appointment")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Submit") {
                        submitRequest()
                    }
                    .disabled(isSubmitting || name.isEmpty || email.isEmpty)
                }
            }
        }
    }

    private func submitRequest() {
        isSubmitting = true

        // In a real app, submit to backend
        Task {
            try? await Task.sleep(for: .seconds(1))
            await MainActor.run {
                isSubmitting = false
                dismiss()
            }
        }
    }
}

// Simple flow layout for tags
struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = FlowResult(in: proposal.replacingUnspecifiedDimensions().width, subviews: subviews, spacing: spacing)
        return result.size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = FlowResult(in: bounds.width, subviews: subviews, spacing: spacing)
        for (index, subview) in subviews.enumerated() {
            subview.place(at: CGPoint(x: bounds.minX + result.frames[index].minX, y: bounds.minY + result.frames[index].minY), proposal: .unspecified)
        }
    }

    struct FlowResult {
        var frames: [CGRect] = []
        var size: CGSize = .zero

        init(in maxWidth: CGFloat, subviews: Subviews, spacing: CGFloat) {
            var currentX: CGFloat = 0
            var currentY: CGFloat = 0
            var lineHeight: CGFloat = 0

            for subview in subviews {
                let size = subview.sizeThatFits(.unspecified)
                if currentX + size.width > maxWidth && currentX > 0 {
                    currentX = 0
                    currentY += lineHeight + spacing
                    lineHeight = 0
                }

                frames.append(CGRect(origin: CGPoint(x: currentX, y: currentY), size: size))
                currentX += size.width + spacing
                lineHeight = max(lineHeight, size.height)
            }

            self.size = CGSize(width: maxWidth, height: currentY + lineHeight)
        }
    }
}

#Preview {
    VetReferralView()
}
