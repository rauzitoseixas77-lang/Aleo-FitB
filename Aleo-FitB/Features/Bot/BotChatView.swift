import SwiftUI

struct BotChatView: View {
    @Environment(AppContainer.self) private var container
    @State private var viewModel: BotChatViewModel?
    @State private var inputText: String = ""
    @FocusState private var isInputFocused: Bool

    var body: some View {
        NavigationStack {
            ZStack {
                AleoTheme.background
                    .ignoresSafeArea()

                if let viewModel {
                    chatContent(viewModel)
                } else {
                    ProgressView()
                        .tint(AleoTheme.primaryOrange)
                }
            }
            .navigationTitle("Health Coach")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    if let viewModel, !viewModel.messages.isEmpty {
                        Button {
                            viewModel.clearConversation()
                        } label: {
                            Image(systemName: "arrow.counterclockwise")
                                .foregroundStyle(AleoTheme.textSecondary)
                        }
                    }
                }
            }
            .onAppear {
                if viewModel == nil {
                    viewModel = BotChatViewModel(
                        apiClient: container.botAPIClient,
                        healthDataStore: container.healthDataStore
                    )
                }
            }
        }
    }

    // MARK: - Main Content

    @ViewBuilder
    private func chatContent(_ vm: BotChatViewModel) -> some View {
        VStack(spacing: 0) {
            // Safety disclaimer
            safetyBanner

            // Messages
            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(spacing: AleoTheme.spacingMD) {
                        if vm.messages.isEmpty {
                            emptyState(vm)
                        } else {
                            ForEach(vm.messages) { message in
                                messageBubble(message)
                                    .id(message.id)
                            }

                            // Streaming indicator
                            if !vm.streamingText.isEmpty {
                                streamingBubble(vm.streamingText)
                                    .id("streaming")
                            }

                            // Loading indicator
                            if vm.state == .buildingContext {
                                contextLoadingView
                                    .id("loading")
                            }
                        }
                    }
                    .padding(.horizontal, AleoTheme.spacingMD)
                    .padding(.vertical, AleoTheme.spacingSM)
                }
                .onChange(of: vm.messages.count) {
                    withAnimation(.easeOut(duration: 0.2)) {
                        proxy.scrollTo(vm.messages.last?.id ?? "loading", anchor: .bottom)
                    }
                }
                .onChange(of: vm.streamingText) {
                    withAnimation(.easeOut(duration: 0.1)) {
                        proxy.scrollTo("streaming", anchor: .bottom)
                    }
                }
            }

            // Error banner
            if let error = vm.errorMessage {
                errorBanner(error, vm: vm)
            }

            // Input bar
            inputBar(vm)
        }
        .alert("Seek Medical Attention", isPresented: Binding(
            get: { vm.showUrgentCareAlert },
            set: { vm.showUrgentCareAlert = $0 }
        )) {
            Button("I Understand", role: .cancel) { }
        } message: {
            Text("Based on what you described, please consider contacting your doctor or calling emergency services (911) immediately. This app is not a substitute for professional medical care.")
        }
    }

    // MARK: - Safety Banner

    private var safetyBanner: some View {
        HStack(spacing: AleoTheme.spacingSM) {
            Image(systemName: "stethoscope")
                .foregroundStyle(AleoTheme.secondaryTeal)
                .font(.system(size: 14))
            Text("Health insights only. Not medical advice.")
                .font(AleoTheme.captionFont)
                .foregroundStyle(AleoTheme.textTertiary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, AleoTheme.spacingSM)
        .background(AleoTheme.surface)
    }

    // MARK: - Empty State

    @ViewBuilder
    private func emptyState(_ vm: BotChatViewModel) -> some View {
        VStack(spacing: AleoTheme.spacingLG) {
            Spacer()
                .frame(height: 40)

            Image(systemName: "bubble.left.and.text.bubble.right")
                .font(.system(size: 48))
                .foregroundStyle(AleoTheme.primaryOrange.opacity(0.6))

            Text("Ask me about your health")
                .font(AleoTheme.headlineFont)
                .foregroundStyle(AleoTheme.textPrimary)

            Text("I can help you understand your labs, track trends, and provide personalized health insights based on your data.")
                .font(AleoTheme.bodyFont)
                .foregroundStyle(AleoTheme.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, AleoTheme.spacingLG)

            // Quick action chips
            VStack(spacing: AleoTheme.spacingSM) {
                Text("QUICK ACTIONS")
                    .font(AleoTheme.captionFont)
                    .foregroundStyle(AleoTheme.textTertiary)

                quickActionChip(
                    icon: "sun.max",
                    label: "Daily Summary",
                    action: { vm.requestSummary(.daily) }
                )
                quickActionChip(
                    icon: "calendar",
                    label: "Weekly Report",
                    action: { vm.requestSummary(.weekly) }
                )
                quickActionChip(
                    icon: "flask",
                    label: "Explain My Labs",
                    action: { vm.sendMessage("Explain my latest lab results and highlight anything I should pay attention to.") }
                )
                quickActionChip(
                    icon: "pills",
                    label: "Medication Check",
                    action: { vm.sendMessage("How is my medication adherence? Any concerns?") }
                )
            }
            .padding(.top, AleoTheme.spacingSM)
        }
    }

    private func quickActionChip(icon: String, label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: AleoTheme.spacingSM) {
                Image(systemName: icon)
                    .foregroundStyle(AleoTheme.primaryOrange)
                    .font(.system(size: 14))
                    .frame(width: 20)
                Text(label)
                    .font(AleoTheme.subheadlineFont)
                    .foregroundStyle(AleoTheme.textPrimary)
                Spacer()
                Image(systemName: "chevron.right")
                    .foregroundStyle(AleoTheme.textTertiary)
                    .font(.system(size: 12))
            }
            .padding(.horizontal, AleoTheme.spacingMD)
            .padding(.vertical, AleoTheme.spacingSM + 2)
            .background(AleoTheme.surface)
            .clipShape(RoundedRectangle(cornerRadius: AleoTheme.cornerRadiusMD))
        }
        .padding(.horizontal, AleoTheme.spacingLG)
    }

    // MARK: - Message Bubbles

    private func messageBubble(_ message: BotMessage) -> some View {
        HStack(alignment: .top, spacing: AleoTheme.spacingSM) {
            if message.role == .user {
                Spacer(minLength: 60)
            }

            if message.role == .assistant {
                // Bot avatar
                Image(systemName: "stethoscope.circle.fill")
                    .foregroundStyle(AleoTheme.primaryOrange)
                    .font(.system(size: 28))
                    .padding(.top, 2)
            }

            VStack(alignment: message.role == .user ? .trailing : .leading, spacing: 4) {
                Text(message.content)
                    .font(AleoTheme.bodyFont)
                    .foregroundStyle(message.role == .user ? .white : AleoTheme.textPrimary)
                    .padding(.horizontal, AleoTheme.spacingMD)
                    .padding(.vertical, AleoTheme.spacingSM + 2)
                    .background(message.role == .user ? AleoTheme.primaryOrange : AleoTheme.surface)
                    .clipShape(RoundedRectangle(cornerRadius: AleoTheme.cornerRadiusLG))

                Text(message.timestamp.formatted(date: .omitted, time: .shortened))
                    .font(.system(size: 10))
                    .foregroundStyle(AleoTheme.textTertiary)
            }

            if message.role == .assistant {
                Spacer(minLength: 40)
            }
        }
    }

    private func streamingBubble(_ text: String) -> some View {
        HStack(alignment: .top, spacing: AleoTheme.spacingSM) {
            // Bot avatar
            Image(systemName: "stethoscope.circle.fill")
                .foregroundStyle(AleoTheme.primaryOrange)
                .font(.system(size: 28))
                .padding(.top, 2)

            VStack(alignment: .leading, spacing: 4) {
                HStack(alignment: .bottom, spacing: 4) {
                    Text(text)
                        .font(AleoTheme.bodyFont)
                        .foregroundStyle(AleoTheme.textPrimary)

                    // Typing cursor
                    RoundedRectangle(cornerRadius: 1)
                        .fill(AleoTheme.primaryOrange)
                        .frame(width: 2, height: 16)
                        .opacity(cursorOpacity)
                        .animation(.easeInOut(duration: 0.5).repeatForever(autoreverses: true), value: cursorOpacity)
                }
                .padding(.horizontal, AleoTheme.spacingMD)
                .padding(.vertical, AleoTheme.spacingSM + 2)
                .background(AleoTheme.surface)
                .clipShape(RoundedRectangle(cornerRadius: AleoTheme.cornerRadiusLG))
            }

            Spacer(minLength: 40)
        }
    }

    @State private var cursorOpacity: Double = 1.0

    // MARK: - Context Loading

    private var contextLoadingView: some View {
        HStack(alignment: .top, spacing: AleoTheme.spacingSM) {
            Image(systemName: "stethoscope.circle.fill")
                .foregroundStyle(AleoTheme.primaryOrange)
                .font(.system(size: 28))
                .padding(.top, 2)

            HStack(spacing: AleoTheme.spacingSM) {
                ProgressView()
                    .tint(AleoTheme.textSecondary)
                    .scaleEffect(0.8)
                Text("Reviewing your health data...")
                    .font(AleoTheme.captionFont)
                    .foregroundStyle(AleoTheme.textSecondary)
            }
            .padding(.horizontal, AleoTheme.spacingMD)
            .padding(.vertical, AleoTheme.spacingSM + 2)
            .background(AleoTheme.surface)
            .clipShape(RoundedRectangle(cornerRadius: AleoTheme.cornerRadiusLG))

            Spacer(minLength: 40)
        }
    }

    // MARK: - Error Banner

    private func errorBanner(_ message: String, vm: BotChatViewModel) -> some View {
        HStack(spacing: AleoTheme.spacingSM) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundStyle(AleoTheme.destructive)
                .font(.system(size: 14))

            Text(message)
                .font(AleoTheme.captionFont)
                .foregroundStyle(AleoTheme.textSecondary)
                .lineLimit(2)

            Spacer()

            Button {
                vm.retry()
            } label: {
                Text("Retry")
                    .font(AleoTheme.captionFont)
                    .foregroundStyle(AleoTheme.primaryOrange)
            }
        }
        .padding(.horizontal, AleoTheme.spacingMD)
        .padding(.vertical, AleoTheme.spacingSM)
        .background(AleoTheme.destructive.opacity(0.1))
    }

    // MARK: - Input Bar

    private func inputBar(_ vm: BotChatViewModel) -> some View {
        HStack(spacing: AleoTheme.spacingSM) {
            TextField("Ask about your health...", text: $inputText, axis: .vertical)
                .font(AleoTheme.bodyFont)
                .foregroundStyle(AleoTheme.textPrimary)
                .tint(AleoTheme.primaryOrange)
                .lineLimit(1...5)
                .padding(.horizontal, AleoTheme.spacingMD)
                .padding(.vertical, AleoTheme.spacingSM)
                .background(AleoTheme.surface)
                .clipShape(RoundedRectangle(cornerRadius: AleoTheme.cornerRadiusLG))
                .focused($isInputFocused)
                .onSubmit {
                    send(vm)
                }

            if vm.state == .streaming || vm.state == .buildingContext {
                // Stop button
                Button {
                    vm.cancelStreaming()
                } label: {
                    Image(systemName: "stop.circle.fill")
                        .foregroundStyle(AleoTheme.destructive)
                        .font(.system(size: 32))
                }
            } else {
                // Send button
                Button {
                    send(vm)
                } label: {
                    Image(systemName: "arrow.up.circle.fill")
                        .foregroundStyle(
                            inputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                                ? AleoTheme.textTertiary
                                : AleoTheme.primaryOrange
                        )
                        .font(.system(size: 32))
                }
                .disabled(inputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
        }
        .padding(.horizontal, AleoTheme.spacingMD)
        .padding(.vertical, AleoTheme.spacingSM)
        .background(AleoTheme.background)
    }

    private func send(_ vm: BotChatViewModel) {
        let text = inputText
        inputText = ""
        vm.sendMessage(text)
    }
}
