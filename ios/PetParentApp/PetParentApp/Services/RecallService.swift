import Foundation

class RecallService {
    static let shared = RecallService()

    private let baseURL = "https://api.fda.gov/animal/event.json"
    private let session: URLSession

    private init() {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 30
        config.timeoutIntervalForResource = 60
        self.session = URLSession(configuration: config)
    }

    // MARK: - Fetch Recalls
    func fetchRecalls(limit: Int = 100) async throws -> [RecallItem] {
        // Build URL with query parameters
        var components = URLComponents(string: baseURL)!
        components.queryItems = [
            URLQueryItem(name: "search", value: "serious_ae_count:[1 TO *]"), // Only serious events
            URLQueryItem(name: "limit", value: "\(limit)"),
            URLQueryItem(name: "sort", value: "receivedate:desc") // Most recent first
        ]

        guard let url = components.url else {
            throw RecallError.invalidURL
        }

        let (data, response) = try await session.data(from: url)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw RecallError.invalidResponse
        }

        guard httpResponse.statusCode == 200 else {
            throw RecallError.httpError(httpResponse.statusCode)
        }

        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .formatted(dateFormatter)

        let apiResponse = try decoder.decode(FDAResponse.self, from: data)

        return apiResponse.results.compactMap { event in
            parseRecallItem(from: event)
        }
    }

    // MARK: - Parse Recall Item
    private func parseRecallItem(from event: FDAEvent) -> RecallItem? {
        // Extract relevant information
        let productDescription = event.drugInfo?.first?.brandName ?? "Unknown Product"
        let brandName = event.drugInfo?.first?.manufacturer?.name ?? "Unknown Brand"
        let recallNumber = event.safetyReportId ?? UUID().uuidString

        let reason = event.reactionInfo?.first?.reactionDescription ?? "Safety concern"

        // Parse date
        let recallDate: Date
        if let receiveDateString = event.receiveDate {
            recallDate = parseDate(receiveDateString) ?? Date()
        } else {
            recallDate = Date()
        }

        return RecallItem(
            recallNumber: recallNumber,
            productDescription: productDescription,
            brandName: brandName,
            productType: "Pet Food",
            reason: reason,
            recallDate: recallDate,
            firmName: event.drugInfo?.first?.manufacturer?.name,
            status: "Active",
            rawJSON: try? JSONEncoder().encode(event).base64EncodedString()
        )
    }

    private func parseDate(_ dateString: String) -> Date? {
        // FDA dates are typically in YYYYMMDD format
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyyMMdd"
        return formatter.date(from: dateString)
    }

    private var dateFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyyMMdd"
        return formatter
    }
}

// MARK: - FDA API Models
struct FDAResponse: Codable {
    let meta: Meta
    let results: [FDAEvent]

    struct Meta: Codable {
        let disclaimer: String?
        let terms: String?
        let license: String?
        let lastUpdated: String?

        enum CodingKeys: String, CodingKey {
            case disclaimer
            case terms
            case license
            case lastUpdated = "last_updated"
        }
    }
}

struct FDAEvent: Codable {
    let safetyReportId: String?
    let receiveDate: String?
    let drugInfo: [DrugInfo]?
    let reactionInfo: [ReactionInfo]?
    let animalInfo: AnimalInfo?

    enum CodingKeys: String, CodingKey {
        case safetyReportId = "safetyreportid"
        case receiveDate = "receivedate"
        case drugInfo = "drug"
        case reactionInfo = "reaction"
        case animalInfo = "animal"
    }

    struct DrugInfo: Codable {
        let brandName: String?
        let manufacturer: Manufacturer?
        let productNdc: String?

        enum CodingKeys: String, CodingKey {
            case brandName = "brand_name"
            case manufacturer
            case productNdc = "product_ndc"
        }

        struct Manufacturer: Codable {
            let name: String?
        }
    }

    struct ReactionInfo: Codable {
        let reactionDescription: String?

        enum CodingKeys: String, CodingKey {
            case reactionDescription = "veddra_term_name"
        }
    }

    struct AnimalInfo: Codable {
        let species: String?
        let breed: [Breed]?

        struct Breed: Codable {
            let breedComponent: String?

            enum CodingKeys: String, CodingKey {
                case breedComponent = "breed_component"
            }
        }
    }
}

// MARK: - Errors
enum RecallError: LocalizedError {
    case invalidURL
    case invalidResponse
    case httpError(Int)
    case decodingError(Error)
    case networkError(Error)

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid API URL"
        case .invalidResponse:
            return "Invalid server response"
        case .httpError(let code):
            return "HTTP error: \(code)"
        case .decodingError(let error):
            return "Failed to decode response: \(error.localizedDescription)"
        case .networkError(let error):
            return "Network error: \(error.localizedDescription)"
        }
    }
}
