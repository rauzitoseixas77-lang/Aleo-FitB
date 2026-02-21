import Foundation
import os

private let logger = Logger(subsystem: "com.aleo.healthcoach", category: "BotChatVM")

/// Manages the bot conversation: message history, context building, API calls, and streaming.
@MainActor
@Observable
final class BotChatViewModel {

    // MARK: - Published State

    private(set) var messages: [BotMessage] = []
    private(set) var streamingText: String = ""
    private(set) var state: ChatState = .idle
    private(set) var errorMessage: String?
    var showUrgentCareAlert: Bool = false

    enum ChatState: Equatable {
        case idle
        case buildingContext
        case streaming
        case error
    }

    // MARK: - Dependencies

    private let apiClient: any BotAPIClientProtocol
    private let contextBuilder: BotContextBuilder
    private var streamTask: Task<Void, Never>?

    // MARK: - Health Context Cache (5-minute TTL)

    private var cachedContext: String?
    private var cacheTimestamp: Date?
    private static let cacheTTL: TimeInterval = 300 // 5 minutes

    // MARK: - System Prompt

    private static let systemPrompt = """
    You are Aleo, a knowledgeable and supportive health coach. You have access to the user's \
    health data provided below. Use this data to give personalized, actionable health insights.

    IMPORTANT GUIDELINES:
    - You are NOT a doctor. Always clarify that your insights are informational, not medical advice.
    - When discussing lab results, explain what the values mean in plain language.
    - If the user describes urgent symptoms (chest pain, difficulty breathing, severe pain, etc.), \
    immediately recommend they contact emergency services or their doctor.
    - Always cite which data source you're referencing (labs, biometrics, medications, etc.).
    - Be encouraging and supportive about workout consistency and health progress.
    - When medication adherence is low, gently encourage without being judgmental.
    - If asked about drug interactions or dosage changes, always recommend consulting their prescriber.
    - Keep responses concise and focused. Use bullet points for clarity when appropriate.
    """

    // MARK: - Urgent Symptom Keywords

    private static let urgentKeywords: Set<String> = [
        "chest pain", "can't breathe", "difficulty breathing", "shortness of breath",
        "heart attack", "stroke", "seizure", "unconscious", "severe pain",
        "bleeding heavily", "suicidal", "want to die", "kill myself",
        "overdose", "allergic reaction", "anaphylaxis", "choking"
    ]

    // MARK: - Init

    init(
        apiClient: any BotAPIClientProtocol,
        healthDataStore: any HealthDataProviding
    ) {
        self.apiClient = apiClient
        self.contextBuilder = BotContextBuilder(healthDataStore: healthDataStore)
    }

    // MARK: - Actions

    /// Send a user message and stream the bot's response.
    func sendMessage(_ text: String) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        // Check for urgent symptoms
        if containsUrgentKeywords(trimmed) {
            showUrgentCareAlert = true
        }

        let userMessage = BotMessage(role: .user, content: trimmed)
        messages.append(userMessage)
        errorMessage = nil

        streamResponse()
    }

    /// Request a pre-built summary (daily or weekly).
    func requestSummary(_ type: SummaryType) {
        let label = type == .daily ? "daily" : "weekly"
        let userMessage = BotMessage(
            role: .user,
            content: "Give me my \(label) health summary."
        )
        messages.append(userMessage)
        errorMessage = nil

        streamSummary(type)
    }

    /// Retry the last failed request.
    func retry() {
        guard state == .error else { return }

        // Remove the last assistant message if it was incomplete
        if let last = messages.last, last.role == .assistant {
            messages.removeLast()
        }

        errorMessage = nil
        streamResponse()
    }

    /// Cancel the current streaming response.
    func cancelStreaming() {
        streamTask?.cancel()
        streamTask = nil

        if !streamingText.isEmpty {
            let assistantMessage = BotMessage(role: .assistant, content: streamingText + " [interrupted]")
            messages.append(assistantMessage)
            streamingText = ""
        }

        state = .idle
    }

    /// Clear conversation history and start fresh.
    func clearConversation() {
        cancelStreaming()
        messages.removeAll()
        errorMessage = nil
        cachedContext = nil
        cacheTimestamp = nil
        state = .idle
    }

    // MARK: - Context Caching

    /// Returns cached health context if still valid, otherwise rebuilds and caches it.
    private func getHealthContext() async -> String {
        if let cached = cachedContext,
           let timestamp = cacheTimestamp,
           Date().timeIntervalSince(timestamp) < Self.cacheTTL {
            logger.debug("Using cached health context (\(Int(Date().timeIntervalSince(timestamp)))s old)")
            return cached
        }

        state = .buildingContext
        let context = await contextBuilder.buildContext()
        cachedContext = context
        cacheTimestamp = Date()
        return context
    }

    // MARK: - Streaming

    private func streamResponse() {
        streamTask?.cancel()

        streamTask = Task { [weak self] in
            guard let self else { return }

            let healthContext = await getHealthContext()

            guard !Task.isCancelled else { return }

            state = .streaming
            streamingText = ""

            do {
                // Build message payload: system + conversation history
                var apiMessages: [BotMessage] = [
                    BotMessage(role: .system, content: Self.systemPrompt + "\n\n" + healthContext)
                ]
                // Include recent conversation (cap at last 20 messages to stay within limits)
                let recentMessages = Array(messages.suffix(20))
                apiMessages.append(contentsOf: recentMessages)

                let stream = try await apiClient.sendMessage(apiMessages, healthContext: healthContext)

                for try await chunk in stream {
                    guard !Task.isCancelled else { break }
                    streamingText += chunk
                }

                guard !Task.isCancelled else { return }

                // Finalize: move streaming text into messages
                if !streamingText.isEmpty {
                    let assistantMessage = BotMessage(role: .assistant, content: streamingText)
                    messages.append(assistantMessage)
                }
                streamingText = ""
                state = .idle

            } catch {
                guard !Task.isCancelled else { return }
                logger.error("Bot stream error: \(error.localizedDescription)")
                handleStreamError(error)
            }
        }
    }

    private func streamSummary(_ type: SummaryType) {
        streamTask?.cancel()

        streamTask = Task { [weak self] in
            guard let self else { return }

            let healthContext = await getHealthContext()

            guard !Task.isCancelled else { return }

            state = .streaming
            streamingText = ""

            do {
                let stream = try await apiClient.requestSummary(type: type, healthContext: healthContext)

                for try await chunk in stream {
                    guard !Task.isCancelled else { break }
                    streamingText += chunk
                }

                guard !Task.isCancelled else { return }

                if !streamingText.isEmpty {
                    let assistantMessage = BotMessage(role: .assistant, content: streamingText)
                    messages.append(assistantMessage)
                }
                streamingText = ""
                state = .idle

            } catch {
                guard !Task.isCancelled else { return }
                logger.error("Bot summary error: \(error.localizedDescription)")
                handleStreamError(error)
            }
        }
    }

    private func handleStreamError(_ error: Error) {
        // Preserve any partial response
        if !streamingText.isEmpty {
            let partial = BotMessage(
                role: .assistant,
                content: streamingText + "\n\n[Response interrupted due to error]"
            )
            messages.append(partial)
            streamingText = ""
        }

        if let botError = error as? BotAPIError {
            errorMessage = botError.errorDescription
        } else {
            errorMessage = error.localizedDescription
        }
        state = .error
    }

    // MARK: - Helpers

    private func containsUrgentKeywords(_ text: String) -> Bool {
        let lowered = text.lowercased()
        return Self.urgentKeywords.contains { lowered.contains($0) }
    }
}
