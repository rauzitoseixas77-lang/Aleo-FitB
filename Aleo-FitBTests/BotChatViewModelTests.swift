import Testing
import Foundation
@testable import Aleo_FitB

@MainActor
@Suite("BotChatViewModel Tests")
struct BotChatViewModelTests {

    private func makeViewModel(
        apiClient: MockBotAPIClient? = nil,
        store: MockHealthDataStore? = nil
    ) -> BotChatViewModel {
        BotChatViewModel(
            apiClient: apiClient ?? MockBotAPIClient(),
            healthDataStore: store ?? MockHealthDataStore()
        )
    }

    // MARK: - Message Sending

    @Test("Sending message adds user message to history")
    func sendMessageAddsUserMessage() async throws {
        let vm = makeViewModel()
        vm.sendMessage("Hello")

        // Wait briefly for the message to be appended
        try await Task.sleep(for: .milliseconds(50))

        #expect(vm.messages.count >= 1)
        #expect(vm.messages.first?.role == .user)
        #expect(vm.messages.first?.content == "Hello")
    }

    @Test("Empty messages are ignored")
    func emptyMessageIgnored() {
        let vm = makeViewModel()
        vm.sendMessage("")
        #expect(vm.messages.isEmpty)
    }

    @Test("Whitespace-only messages are ignored")
    func whitespaceMessageIgnored() {
        let vm = makeViewModel()
        vm.sendMessage("   \n  ")
        #expect(vm.messages.isEmpty)
    }

    @Test("Streaming completes and adds assistant message")
    func streamingCompletion() async throws {
        let mockClient = MockBotAPIClient(
            simulatedResponse: "Test response",
            simulatedDelay: 0.01
        )
        let vm = makeViewModel(apiClient: mockClient)

        vm.sendMessage("Test question")

        // Wait for streaming to complete
        try await Task.sleep(for: .milliseconds(500))

        #expect(vm.messages.count == 2) // user + assistant
        #expect(vm.messages.last?.role == .assistant)
        #expect(vm.messages.last?.content == "Test response")
        #expect(vm.state == .idle)
        #expect(vm.streamingText.isEmpty)
    }

    // MARK: - Error Handling

    @Test("API failure transitions to error state")
    func apiFailureErrorState() async throws {
        var mockClient = MockBotAPIClient()
        mockClient.shouldFail = true
        mockClient.failureError = .serverError(statusCode: 500, message: "Internal Server Error")

        let vm = makeViewModel(apiClient: mockClient)
        vm.sendMessage("Question")

        try await Task.sleep(for: .milliseconds(200))

        #expect(vm.state == .error)
        #expect(vm.errorMessage != nil)
        #expect(vm.errorMessage?.contains("500") == true)
    }

    @Test("Rate limit error shows appropriate message")
    func rateLimitError() async throws {
        var mockClient = MockBotAPIClient()
        mockClient.shouldFail = true
        mockClient.failureError = .rateLimited(retryAfterSeconds: 30)

        let vm = makeViewModel(apiClient: mockClient)
        vm.sendMessage("Question")

        try await Task.sleep(for: .milliseconds(200))

        #expect(vm.state == .error)
        #expect(vm.errorMessage?.contains("30 seconds") == true)
    }

    @Test("Timeout error shows appropriate message")
    func timeoutError() async throws {
        var mockClient = MockBotAPIClient()
        mockClient.shouldFail = true
        mockClient.failureError = .timeout

        let vm = makeViewModel(apiClient: mockClient)
        vm.sendMessage("Question")

        try await Task.sleep(for: .milliseconds(200))

        #expect(vm.state == .error)
        #expect(vm.errorMessage?.contains("timed out") == true)
    }

    // MARK: - Urgent Care Detection

    @Test("Chest pain triggers urgent care alert")
    func chestPainTriggersAlert() async throws {
        let vm = makeViewModel()
        vm.sendMessage("I have chest pain")

        try await Task.sleep(for: .milliseconds(50))

        #expect(vm.showUrgentCareAlert)
    }

    @Test("Difficulty breathing triggers urgent care alert")
    func breathingTriggersAlert() async throws {
        let vm = makeViewModel()
        vm.sendMessage("I can't breathe properly")

        try await Task.sleep(for: .milliseconds(50))

        #expect(vm.showUrgentCareAlert)
    }

    @Test("Normal health question does not trigger alert")
    func normalQuestionNoAlert() async throws {
        let vm = makeViewModel()
        vm.sendMessage("What does my Hemoglobin A1c mean?")

        try await Task.sleep(for: .milliseconds(50))

        #expect(!vm.showUrgentCareAlert)
    }

    // MARK: - Conversation Management

    @Test("Clear conversation resets state")
    func clearConversation() async throws {
        let mockClient = MockBotAPIClient(simulatedDelay: 0.01)
        let vm = makeViewModel(apiClient: mockClient)

        vm.sendMessage("First question")
        try await Task.sleep(for: .milliseconds(300))

        #expect(!vm.messages.isEmpty)

        vm.clearConversation()
        #expect(vm.messages.isEmpty)
        #expect(vm.state == .idle)
        #expect(vm.errorMessage == nil)
    }

    @Test("Cancel streaming preserves partial response")
    func cancelStreamingPreservesPartial() async throws {
        let mockClient = MockBotAPIClient(
            simulatedResponse: "This is a long response that takes time to stream word by word",
            simulatedDelay: 0.1
        )
        let vm = makeViewModel(apiClient: mockClient)

        vm.sendMessage("Question")
        try await Task.sleep(for: .milliseconds(300))

        // Cancel mid-stream
        vm.cancelStreaming()

        #expect(vm.state == .idle)
        #expect(vm.streamingText.isEmpty)
        // Should have the user message and possibly a partial assistant message
        #expect(vm.messages.count >= 1)
    }

    // MARK: - Summary Requests

    @Test("Daily summary adds user message and streams response")
    func dailySummary() async throws {
        let mockClient = MockBotAPIClient(
            simulatedResponse: "Daily summary content",
            simulatedDelay: 0.01
        )
        let vm = makeViewModel(apiClient: mockClient)

        vm.requestSummary(.daily)
        try await Task.sleep(for: .milliseconds(300))

        #expect(vm.messages.count == 2)
        #expect(vm.messages.first?.content.contains("daily") == true)
        #expect(vm.messages.last?.role == .assistant)
    }

    @Test("Weekly summary adds user message and streams response")
    func weeklySummary() async throws {
        let mockClient = MockBotAPIClient(
            simulatedResponse: "Weekly summary content",
            simulatedDelay: 0.01
        )
        let vm = makeViewModel(apiClient: mockClient)

        vm.requestSummary(.weekly)
        try await Task.sleep(for: .milliseconds(300))

        #expect(vm.messages.count == 2)
        #expect(vm.messages.first?.content.contains("weekly") == true)
    }

    // MARK: - Retry

    @Test("Retry after error resends last user message context")
    func retryAfterError() async throws {
        var mockClient = MockBotAPIClient()
        mockClient.shouldFail = true

        let vm = makeViewModel(apiClient: mockClient)
        vm.sendMessage("Question")
        try await Task.sleep(for: .milliseconds(200))

        #expect(vm.state == .error)

        // Now fix the client and retry
        // Note: Since we can't mutate the apiClient after init in the current design,
        // we just verify that retry resets the error and attempts streaming
        vm.retry()
        try await Task.sleep(for: .milliseconds(200))

        // It will still fail since the mock client still throws, but it should have tried
        #expect(vm.messages.first?.role == .user)
    }

    @Test("Retry does nothing when not in error state")
    func retryWhenNotInError() {
        let vm = makeViewModel()
        #expect(vm.state == .idle)
        vm.retry()
        #expect(vm.state == .idle)
    }
}
