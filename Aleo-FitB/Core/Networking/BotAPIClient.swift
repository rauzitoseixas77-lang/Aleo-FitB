import Foundation
import os

private let logger = Logger(subsystem: "com.aleo.healthcoach", category: "BotAPI")

// MARK: - Protocol

/// Abstraction for the health coach chat API. The live implementation talks to a
/// server-side proxy that forwards to Claude — no API keys live on the device.
protocol BotAPIClientProtocol: Sendable {
    /// Send a chat message and stream back response chunks.
    func sendMessage(
        _ messages: [BotMessage],
        healthContext: String
    ) async throws -> AsyncThrowingStream<String, Error>

    /// Request a pre-built summary (daily or weekly).
    func requestSummary(
        type: SummaryType,
        healthContext: String
    ) async throws -> AsyncThrowingStream<String, Error>
}

// MARK: - Data Types

struct BotMessage: Codable, Sendable, Identifiable, Equatable {
    let id: String
    let role: BotRole
    let content: String
    let timestamp: Date

    init(id: String = UUID().uuidString, role: BotRole, content: String, timestamp: Date = Date()) {
        self.id = id
        self.role = role
        self.content = content
        self.timestamp = timestamp
    }
}

enum BotRole: String, Codable, Sendable {
    case user
    case assistant
    case system
}

enum SummaryType: String, Codable, Sendable {
    case daily
    case weekly
}

enum BotAPIError: LocalizedError, Sendable {
    case invalidURL
    case serverError(statusCode: Int, message: String)
    case networkError(underlying: String)
    case rateLimited(retryAfterSeconds: Int?)
    case timeout
    case noData

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid server URL."
        case .serverError(let code, let message):
            return "Server error (\(code)): \(message)"
        case .networkError(let underlying):
            return "Network error: \(underlying)"
        case .rateLimited(let retryAfter):
            if let seconds = retryAfter {
                return "Rate limited. Try again in \(seconds) seconds."
            }
            return "Rate limited. Please try again later."
        case .timeout:
            return "Request timed out. Please try again."
        case .noData:
            return "No response received."
        }
    }
}

// MARK: - Request/Response DTOs

private struct ChatRequest: Encodable {
    let messages: [MessageDTO]
    let healthContext: String

    struct MessageDTO: Encodable {
        let role: String
        let content: String
    }
}

private struct SummaryRequest: Encodable {
    let type: String
    let healthContext: String
}

// MARK: - Live Client

struct LiveBotAPIClient: BotAPIClientProtocol {
    private let baseURL: URL
    private let deviceId: String
    private let session: URLSession

    init(
        baseURL: URL? = nil,
        deviceId: String = Self.getOrCreateDeviceId()
    ) {
        // Use environment-specific URL or a configurable default
        if let baseURL {
            self.baseURL = baseURL
        } else {
            let urlString = Bundle.main.infoDictionary?["BOT_API_BASE_URL"] as? String
                ?? "https://api.aleo.health"
            // swiftlint:disable:next force_unwrapping
            self.baseURL = URL(string: urlString)!
        }
        self.deviceId = deviceId

        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 60 // Longer timeout for streaming responses
        config.timeoutIntervalForResource = 120
        self.session = URLSession(configuration: config)
    }

    func sendMessage(
        _ messages: [BotMessage],
        healthContext: String
    ) async throws -> AsyncThrowingStream<String, Error> {
        let request = ChatRequest(
            messages: messages.map { .init(role: $0.role.rawValue, content: $0.content) },
            healthContext: healthContext
        )
        let body = try JSONEncoder().encode(request)
        return try makeStreamingRequest(path: "/api/v1/chat", body: body)
    }

    func requestSummary(
        type: SummaryType,
        healthContext: String
    ) async throws -> AsyncThrowingStream<String, Error> {
        let request = SummaryRequest(type: type.rawValue, healthContext: healthContext)
        let body = try JSONEncoder().encode(request)
        return try makeStreamingRequest(path: "/api/v1/summary", body: body)
    }

    // MARK: - Streaming

    private func makeStreamingRequest(
        path: String,
        body: Data
    ) throws -> AsyncThrowingStream<String, Error> {
        guard let url = URL(string: path, relativeTo: baseURL) else {
            throw BotAPIError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("text/event-stream", forHTTPHeaderField: "Accept")
        request.setValue("Bearer \(deviceId)", forHTTPHeaderField: "Authorization")
        request.setValue(deviceId, forHTTPHeaderField: "X-Device-ID")
        request.httpBody = body

        return AsyncThrowingStream { continuation in
            let task = Task {
                do {
                    let (bytes, response) = try await session.bytes(for: request)

                    guard let http = response as? HTTPURLResponse else {
                        continuation.finish(throwing: BotAPIError.networkError(underlying: "Invalid response"))
                        return
                    }

                    if http.statusCode == 429 {
                        let retryAfter = http.value(forHTTPHeaderField: "Retry-After")
                            .flatMap(Int.init)
                        continuation.finish(throwing: BotAPIError.rateLimited(retryAfterSeconds: retryAfter))
                        return
                    }

                    guard (200...299).contains(http.statusCode) else {
                        continuation.finish(throwing: BotAPIError.serverError(
                            statusCode: http.statusCode,
                            message: "Request failed"
                        ))
                        return
                    }

                    // Parse Server-Sent Events (SSE)
                    var receivedData = false
                    for try await line in bytes.lines {
                        if Task.isCancelled { break }

                        if line.hasPrefix("data: ") {
                            let data = String(line.dropFirst(6))
                            if data == "[DONE]" {
                                break
                            }
                            receivedData = true
                            continuation.yield(data)
                        }
                    }

                    if !receivedData {
                        continuation.finish(throwing: BotAPIError.noData)
                    } else {
                        continuation.finish()
                    }
                } catch is CancellationError {
                    continuation.finish()
                } catch let error as BotAPIError {
                    continuation.finish(throwing: error)
                } catch {
                    if (error as NSError).code == NSURLErrorTimedOut {
                        continuation.finish(throwing: BotAPIError.timeout)
                    } else {
                        continuation.finish(throwing: BotAPIError.networkError(
                            underlying: error.localizedDescription
                        ))
                    }
                }
            }

            continuation.onTermination = { _ in
                task.cancel()
            }
        }
    }

    // MARK: - Device ID

    /// Returns a stable device identifier stored in UserDefaults.
    /// Used as a bearer token for the server-side proxy (no sensitive keys on device).
    static func getOrCreateDeviceId() -> String {
        let key = "com.aleo.healthcoach.deviceId"
        if let existing = UserDefaults.standard.string(forKey: key) {
            return existing
        }
        let newId = UUID().uuidString
        UserDefaults.standard.set(newId, forKey: key)
        logger.info("Generated new device ID for bot API")
        return newId
    }
}

// MARK: - Mock Client (for previews and tests)

struct MockBotAPIClient: BotAPIClientProtocol {
    var simulatedResponse: String = "Based on your health data, everything looks good! Your recent lab results are within normal ranges, and your workout consistency this week is solid."
    var simulatedDelay: TimeInterval = 0.05
    var shouldFail: Bool = false
    var failureError: BotAPIError = .serverError(statusCode: 500, message: "Mock error")

    func sendMessage(
        _ messages: [BotMessage],
        healthContext: String
    ) async throws -> AsyncThrowingStream<String, Error> {
        makeSimulatedStream()
    }

    func requestSummary(
        type: SummaryType,
        healthContext: String
    ) async throws -> AsyncThrowingStream<String, Error> {
        makeSimulatedStream()
    }

    private func makeSimulatedStream() -> AsyncThrowingStream<String, Error> {
        let response = simulatedResponse
        let delay = simulatedDelay
        let shouldFail = shouldFail
        let failureError = failureError

        return AsyncThrowingStream { continuation in
            Task {
                if shouldFail {
                    continuation.finish(throwing: failureError)
                    return
                }

                // Simulate streaming by yielding word by word
                let words = response.split(separator: " ")
                for (index, word) in words.enumerated() {
                    try await Task.sleep(for: .milliseconds(Int(delay * 1000)))
                    let chunk = (index == 0 ? "" : " ") + String(word)
                    continuation.yield(chunk)
                }
                continuation.finish()
            }
        }
    }
}
