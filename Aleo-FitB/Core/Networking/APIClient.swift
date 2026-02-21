import Foundation

protocol APIClientProtocol: Sendable {
    func createShareLink(workout: ShareLinkPayload) async throws -> ShareLinkResponse
    func resolveShareLink(id: String) async throws -> ShareLinkResponse

    // NOTE: Report generation (POST /api/v1/reports/generate) is not yet implemented on the
    // backend -- the endpoint is stubbed and just returns { status: 'queued' } without actually
    // generating or emailing anything. The report-preferences endpoints below save/read preferences
    // but have no downstream effect until report generation is built out with a job queue and
    // email service. Do not add UI that calls these methods until the backend is functional.
    func setReportPreferences(email: String, frequency: String) async throws
    func getReportPreferences() async throws -> ReportPreferencesResponse
}

// MARK: - DTOs

struct ShareLinkPayload: Codable, Sendable {
    let workout: WorkoutPayload
    let expiresInDays: Int?

    struct WorkoutPayload: Codable, Sendable {
        let name: String
        let exercises: [ExercisePayload]
        let targetMuscles: [String]
        let estimatedDuration: Int
        let difficulty: String
        let goal: String
    }

    struct ExercisePayload: Codable, Sendable {
        let name: String
        let muscleGroups: [String]
        let sets: [SetPayload]
    }

    struct SetPayload: Codable, Sendable {
        let type: String
        let reps: Int?
        let weight: Double?
        let weightUnit: String
        let duration: Int?
        let restSeconds: Int?
    }
}

struct ShareLinkResponse: Codable, Sendable {
    let id: String
    let url: String?
    let expiresAt: String?
    let workout: ShareLinkPayload.WorkoutPayload?
}

struct ReportPreferencesResponse: Codable, Sendable {
    let email: String
    let frequency: String
}

struct APIError: Error, Sendable {
    let code: String
    let message: String
}

// MARK: - Configuration

enum APIEnvironment {
    case development
    case production

    // swiftlint:disable:next force_unwrapping
    private static let devURL = URL(string: "https://ironforge-api.repl.co")!
    // swiftlint:disable:next force_unwrapping
    private static let prodURL = URL(string: "https://api.ironforge.app")!

    var baseURL: URL {
        switch self {
        case .development:
            return Self.devURL
        case .production:
            if let urlString = Bundle.main.infoDictionary?["API_BASE_URL"] as? String,
               let url = URL(string: urlString) {
                return url
            }
            return Self.prodURL
        }
    }

    static var current: APIEnvironment {
        #if DEBUG
        return .development
        #else
        return .production
        #endif
    }
}

// MARK: - Live Client

struct LiveAPIClient: APIClientProtocol {
    let baseURL: URL
    let bearerToken: String
    let deviceId: String

    private let session: URLSession

    init(
        baseURL: URL = APIEnvironment.current.baseURL,
        bearerToken: String,
        deviceId: String
    ) {
        self.baseURL = baseURL
        self.bearerToken = bearerToken
        self.deviceId = deviceId

        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 15
        config.timeoutIntervalForResource = 30
        self.session = URLSession(configuration: config)
    }

    func createShareLink(workout: ShareLinkPayload) async throws -> ShareLinkResponse {
        var request = makeRequest(path: "/api/v1/share-links", method: "POST")
        request.httpBody = try JSONEncoder().encode(workout)
        return try await perform(request)
    }

    func resolveShareLink(id: String) async throws -> ShareLinkResponse {
        let request = makeRequest(path: "/api/v1/share-links/\(id)", method: "GET")
        return try await perform(request)
    }

    // NOTE: Report generation backend is not yet implemented. These preference methods
    // are currently unused by any UI. See protocol definition for details.
    func setReportPreferences(email: String, frequency: String) async throws {
        var request = makeRequest(path: "/api/v1/report-preferences", method: "POST")
        let body = ["email": email, "frequency": frequency]
        request.httpBody = try JSONEncoder().encode(body)
        let _: ReportPreferencesResponse = try await perform(request)
    }

    func getReportPreferences() async throws -> ReportPreferencesResponse {
        let request = makeRequest(path: "/api/v1/report-preferences", method: "GET")
        return try await perform(request)
    }

    private func makeRequest(path: String, method: String) -> URLRequest {
        var request = URLRequest(url: baseURL.appendingPathComponent(path))
        request.httpMethod = method
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(bearerToken)", forHTTPHeaderField: "Authorization")
        request.setValue(deviceId, forHTTPHeaderField: "X-Device-ID")
        return request
    }

    private func perform<T: Decodable>(_ request: URLRequest, retryCount: Int = 0) async throws -> T {
        let (data, response) = try await session.data(for: request)
        guard let http = response as? HTTPURLResponse else {
            throw APIError(code: "NETWORK", message: "Invalid response")
        }
        // Retry on 5xx server errors up to 2 times with exponential backoff
        if (500...599).contains(http.statusCode), retryCount < 2 {
            let delay = UInt64(pow(2.0, Double(retryCount))) * 1_000_000_000
            try await Task.sleep(nanoseconds: delay)
            return try await perform(request, retryCount: retryCount + 1)
        }
        guard (200...299).contains(http.statusCode) else {
            if let error = try? JSONDecoder().decode(APIErrorResponse.self, from: data) {
                throw APIError(code: error.error.code, message: error.error.message)
            }
            throw APIError(code: "HTTP_\(http.statusCode)", message: "Request failed")
        }
        return try JSONDecoder().decode(T.self, from: data)
    }
}

private struct APIErrorResponse: Decodable {
    let error: APIErrorBody
    struct APIErrorBody: Decodable {
        let code: String
        let message: String
    }
}

// MARK: - Mock Client

struct MockAPIClient: APIClientProtocol {
    func createShareLink(workout: ShareLinkPayload) async throws -> ShareLinkResponse {
        ShareLinkResponse(id: "mock123", url: "https://ironforge.app/s/mock123", expiresAt: nil, workout: nil)
    }

    func resolveShareLink(id: String) async throws -> ShareLinkResponse {
        ShareLinkResponse(id: id, url: nil, expiresAt: nil, workout: nil)
    }

    // NOTE: Report generation backend is not yet implemented. See protocol definition for details.
    func setReportPreferences(email: String, frequency: String) async throws {}

    func getReportPreferences() async throws -> ReportPreferencesResponse {
        ReportPreferencesResponse(email: "test@example.com", frequency: "weekly")
    }
}
