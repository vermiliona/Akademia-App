import SwiftUI
import Combine

struct CardsTabView: View {
    let onProfileTap: () -> Void
    let onSessionCompleted: (FlashcardSessionResult) -> Void
    let onSummaryTap: () -> Void

    @State private var selectedDeck: FlashcardDeck?
    @State private var completedDeckProgress: [FlashcardDeck.ID: Int] = [:]

    private let groups = FlashcardDeck.sampleGroups

    var body: some View {
        GeometryReader { proxy in
            NavigationStack {
                ZStack(alignment: .top) {
                    CardsTaskListView(
                        groups: groups,
                        completedDeckProgress: completedDeckProgress,
                        topContentMargin: proxy.safeAreaInsets.top + AkademiaTopToolbarMetrics.contentHeight + 34,
                        onSelectDeck: { selectedDeck = $0 }
                    )

                    AkademiaTopToolbar(title: "Карточки", onProfileTap: onProfileTap)
                        .padding(.top, proxy.safeAreaInsets.top + 10)
                        .padding(.horizontal, 16)
                        .padding(.bottom, 8)
                        .frame(maxWidth: .infinity)
                        .background {
                            AkademiaToolbarBackground()
                                .ignoresSafeArea(edges: .top)
                        }
                }
                .toolbar(.hidden, for: .navigationBar)
            }
        }
        .tint(AkademiaColor.accentPink)
        .background(AkademiaColor.backgroundSecondary)
        .fullScreenCover(item: $selectedDeck) { deck in
            FlashcardSessionView(deck: deck) { result in
                if result != nil {
                    completedDeckProgress[deck.id] = deck.cardCount
                }
                if let result {
                    onSessionCompleted(result)
                }
                selectedDeck = nil
                if result != nil {
                    onSummaryTap()
                }
            }
            .interactiveDismissDisabled(true)
        }
    }
}

private struct CardsTaskListView: View {
    let groups: [FlashcardDeckGroup]
    let completedDeckProgress: [FlashcardDeck.ID: Int]
    let topContentMargin: CGFloat
    let onSelectDeck: (FlashcardDeck) -> Void

    var body: some View {
        ScrollView {
            LazyVStack(spacing: 32) {
                ForEach(groups) { group in
                    VStack(alignment: .leading, spacing: 12) {
                        Text(group.title)
                            .font(AkademiaTypography.title1Emphasized)
                            .tracking(0.38)
                            .foregroundStyle(AkademiaColor.labelPrimary)
                            .padding(.horizontal, 16)

                        VStack(spacing: 0) {
                            ForEach(group.decks) { deck in
                                Button {
                                    onSelectDeck(deck)
                                } label: {
                                    CardsDeckRow(
                                        deck: deck,
                                        completedCount: completedDeckProgress[deck.id, default: 0]
                                    )
                                }
                                .buttonStyle(.plain)
                                .accessibilityHint("Начать повторение")

                                if deck.id != group.decks.last?.id {
                                    Divider()
                                        .padding(.leading, 16)
                                }
                            }
                        }
                        .background(Color(UIColor.secondarySystemGroupedBackground))
                        .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, topContentMargin)
            .padding(.bottom, 142)
        }
        .background(AkademiaColor.backgroundSecondary)
    }
}

private struct CardsDeckRow: View {
    let deck: FlashcardDeck
    let completedCount: Int

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(deck.title)
                    .font(.body)
                    .foregroundStyle(.primary)
                    .lineLimit(2)

                if let subtitle = deck.subtitle {
                    Text(subtitle)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }

            Spacer(minLength: 8)

            Text("\(completedCount)/\(deck.cardCount)")
                .font(.body)
                .foregroundStyle(.secondary)
                .monospacedDigit()

            Image(systemName: "chevron.right")
                .font(.body.weight(.semibold))
                .foregroundStyle(Color(UIColor.tertiaryLabel))
                .accessibilityHidden(true)
        }
        .padding(.horizontal, 16)
        .frame(minHeight: 68, alignment: .center)
        .contentShape(Rectangle())
    }
}

private struct FlashcardSessionView: View {
    @StateObject private var viewModel: FlashcardSessionViewModel
    @State private var showInterruptConfirmation = false

    let onClose: (FlashcardSessionResult?) -> Void

    init(deck: FlashcardDeck, onClose: @escaping (FlashcardSessionResult?) -> Void) {
        _viewModel = StateObject(wrappedValue: FlashcardSessionViewModel(deck: deck))
        self.onClose = onClose
    }

    var body: some View {
        NavigationStack {
            Group {
                switch viewModel.phase {
                case .reviewing:
                    reviewingBody
                case .success:
                    FlashcardResultView(
                        result: viewModel.sessionResult,
                        onSummary: { onClose(viewModel.sessionResult) },
                        onRepeatUnknown: { viewModel.repeatUnknownCards() }
                    )
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar(.hidden, for: .navigationBar)
            .safeAreaInset(edge: .top, spacing: 0) {
                if viewModel.phase == .reviewing {
                    FlashcardPracticeToolbar(
                        completedCount: viewModel.completedCount,
                        totalCount: viewModel.totalCount,
                        progress: viewModel.progress,
                        onClose: attemptClose
                    )
                }
            }
            .overlay {
                if showInterruptConfirmation {
                    FlashcardInterruptConfirmationView(
                        onExit: { onClose(nil) },
                        onContinue: { showInterruptConfirmation = false }
                    )
                    .transition(.opacity.combined(with: .scale(scale: 0.96)))
                }
            }
        }
        .animation(.easeInOut(duration: 0.18), value: showInterruptConfirmation)
        .tint(AkademiaColor.accentPink)
    }

    private var reviewingBody: some View {
        GeometryReader { proxy in
            ZStack {
                AkademiaAccentBackground(accentY: -104, gradientStartY: 132)

                VStack(spacing: 0) {
                    VStack(spacing: 2) {
                        Text(viewModel.deckTitle)
                            .font(.headline)
                            .foregroundStyle(.primary)
                            .lineLimit(1)

                        Text("Повторение")
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(.secondary)
                    }
                    .padding(.top, 10)
                    .padding(.horizontal, 24)

                    Spacer(minLength: 16)

                    if let item = viewModel.currentItem {
                        FlashcardInteractiveCard(
                            item: item,
                            cardHeight: cardHeight(for: proxy.size.height),
                            isShowingAnswer: $viewModel.isShowingAnswer,
                            onKnow: { viewModel.markKnown() },
                            onUnknown: { viewModel.markUnknown() },
                            onSkipNext: { viewModel.skipNext() },
                            onSkipPrevious: { viewModel.skipPrevious() }
                        )
                        .id(item.id)
                        .layoutPriority(1)
                    }

                    Spacer(minLength: 18)

                    HStack(spacing: 16) {
                        Button {
                            viewModel.markUnknown()
                        } label: {
                            Label("Не знаю", systemImage: "xmark.circle")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.bordered)
                        .controlSize(.large)
                        .tint(.red)

                        Button {
                            viewModel.markKnown()
                        } label: {
                            Label("Знаю", systemImage: "checkmark.circle")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.bordered)
                        .controlSize(.large)
                        .tint(AkademiaColor.accentBlue)
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, max(22, proxy.safeAreaInsets.bottom + 12))
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }

    private func cardHeight(for availableHeight: CGFloat) -> CGFloat {
        min(460, max(300, availableHeight - 238))
    }

    private func attemptClose() {
        if viewModel.hasUnfinishedCards {
            showInterruptConfirmation = true
        } else {
            onClose(viewModel.sessionResult)
        }
    }
}

private struct FlashcardInteractiveCard: View {
    let item: FlashcardSessionItem
    let cardHeight: CGFloat
    @Binding var isShowingAnswer: Bool
    let onKnow: () -> Void
    let onUnknown: () -> Void
    let onSkipNext: () -> Void
    let onSkipPrevious: () -> Void

    @State private var dragOffset: CGSize = .zero

    private let horizontalThreshold: CGFloat = 100
    private let verticalThreshold: CGFloat = 90

    var body: some View {
        FlashcardSurface(card: item.card, isShowingAnswer: isShowingAnswer, height: cardHeight)
            .contentShape(RoundedRectangle(cornerRadius: 38, style: .continuous))
            .offset(dragOffset)
            .rotationEffect(.degrees(Double(dragOffset.width / 22)))
            .animation(.spring(response: 0.32, dampingFraction: 0.82), value: dragOffset)
            .onTapGesture {
                withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) {
                    isShowingAnswer.toggle()
                }
            }
            .highPriorityGesture(cardDragGesture)
            .accessibilityLabel(isShowingAnswer ? "Карточка с ответом" : "Карточка с вопросом")
            .accessibilityHint(isShowingAnswer ? "Коснитесь, чтобы скрыть ответ" : "Коснитесь, чтобы показать ответ")
    }

    private var cardDragGesture: some Gesture {
        DragGesture(minimumDistance: 16, coordinateSpace: .local)
            .onChanged { value in
                dragOffset = value.translation
            }
            .onEnded { value in
                handleDragEnd(translation: value.translation, predictedTranslation: value.predictedEndTranslation)
            }
    }

    private func handleDragEnd(translation: CGSize, predictedTranslation: CGSize) {
        let effectiveTranslation = abs(predictedTranslation.height) > abs(translation.height)
            ? predictedTranslation
            : translation

        defer {
            withAnimation(.spring(response: 0.28, dampingFraction: 0.86)) {
                dragOffset = .zero
            }
        }

        if abs(effectiveTranslation.width) > abs(effectiveTranslation.height) {
            if effectiveTranslation.width > horizontalThreshold {
                onKnow()
            } else if effectiveTranslation.width < -horizontalThreshold {
                onUnknown()
            }
        } else {
            if effectiveTranslation.height < -verticalThreshold {
                onSkipNext()
            } else if effectiveTranslation.height > verticalThreshold {
                onSkipPrevious()
            }
        }
    }
}

private struct FlashcardInterruptConfirmationView: View {
    let onExit: () -> Void
    let onContinue: () -> Void

    var body: some View {
        ZStack {
            Color.black.opacity(0.23)
                .ignoresSafeArea()

            VStack(spacing: 10) {
                VStack(spacing: 10) {
                    Text("Задание не завершено")
                        .font(.body.weight(.semibold))

                    Text("Вы действительно хотите завершить задание и потерять прогресс?")
                        .font(.body)
                        .multilineTextAlignment(.center)
                }
                .foregroundStyle(.primary)
                .tracking(-0.43)
                .padding(.horizontal, 8)
                .padding(.top, 8)
                .padding(.bottom, 24)

                HStack(spacing: 16) {
                    Button(role: .destructive, action: onExit) {
                        Text("Выйти")
                            .font(.body.weight(.medium))
                            .frame(maxWidth: .infinity, minHeight: 48)
                    }
                    .buttonStyle(.plain)
                    .foregroundStyle(.red)
                    .background(Color(UIColor.tertiarySystemFill), in: Capsule())
                    .accessibilityHint("Завершить задание без сохранения прогресса")

                    Button(action: onContinue) {
                        Text("Продолжить")
                            .font(.body.weight(.medium))
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity, minHeight: 48)
                    }
                    .buttonStyle(.plain)
                    .background(AkademiaColor.accentPink, in: Capsule())
                    .accessibilityHint("Вернуться к заданию")
                }
            }
            .padding(14)
            .frame(width: 300)
            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 34, style: .continuous))
            .shadow(color: .black.opacity(0.16), radius: 20, y: 10)
            .accessibilityElement(children: .contain)
            .accessibilityAddTraits(.isModal)
        }
    }
}

private struct FlashcardPracticeToolbar: View {
    let completedCount: Int
    let totalCount: Int
    let progress: Double
    let onClose: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            Button(action: onClose) {
                Image(systemName: "xmark")
                    .font(.system(size: 23, weight: .regular))
                    .foregroundStyle(AkademiaColor.labelPrimary)
                    .frame(width: 36, height: 36)
                    .contentShape(Circle())
            }
            .buttonStyle(.plain)
            .frame(height: 44)
            .padding(.horizontal, 4)
            .glassEffect(.regular.interactive(), in: Capsule())
            .accessibilityLabel("Закрыть")

            ProgressView(value: progress)
                .progressViewStyle(.linear)
                .tint(AkademiaColor.accentPink)
                .padding(.horizontal, 16)
                .frame(maxWidth: .infinity)
                .frame(height: 44)
                .glassEffect(.regular, in: Capsule())
                .accessibilityLabel("Прогресс")
                .accessibilityValue("\(completedCount) из \(totalCount)")

            Text("\(completedCount)/\(totalCount)")
                .font(.system(size: 12, weight: .semibold))
                .monospacedDigit()
                .foregroundStyle(AkademiaColor.labelPrimary)
                .frame(minWidth: 36, minHeight: 36)
                .padding(.horizontal, 4)
                .frame(height: 44)
                .glassEffect(.regular, in: Capsule())
                .accessibilityLabel("Счетчик карточек")
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 10)
        .background {
            Color.clear
        }
    }
}

private struct FlashcardSurface: View {
    let card: Flashcard
    let isShowingAnswer: Bool
    let height: CGFloat

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 38, style: .continuous)
                .fill(isShowingAnswer ? AkademiaColor.accentBlobPink.opacity(0.9) : Color(UIColor.systemBackground))
                .shadow(color: .black.opacity(0.18), radius: 37.5, y: 15)

            VStack(spacing: 16) {
                HStack {
                    Text(isShowingAnswer ? "Ответ" : "Вопрос")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(isShowingAnswer ? .white.opacity(0.82) : .secondary)
                    Spacer()
                }

                Spacer()

                Text(isShowingAnswer ? card.answer : card.question)
                    .font(.system(size: 20, weight: .semibold))
                    .tracking(-0.45)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(isShowingAnswer ? .white : .primary)
                    .fixedSize(horizontal: false, vertical: true)

                Spacer()

                Text(isShowingAnswer ? "Нажми, чтобы скрыть ответ" : "Нажми, чтобы показать ответ")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(isShowingAnswer ? .white.opacity(0.86) : .secondary)
                    .multilineTextAlignment(.center)
            }
            .padding(28)
        }
        .frame(maxWidth: .infinity)
        .frame(height: height)
        .padding(.horizontal, 16)
        .rotation3DEffect(
            .degrees(isShowingAnswer ? 180 : 0),
            axis: (x: 0, y: 1, z: 0)
        )
        .scaleEffect(x: isShowingAnswer ? -1 : 1, y: 1)
    }
}

private struct FlashcardResultView: View {
    let result: FlashcardSessionResult
    let onSummary: () -> Void
    let onRepeatUnknown: () -> Void

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                AkademiaColor.backgroundSecondary
                    .ignoresSafeArea()

                RoundedRectangle(cornerRadius: 1000)
                    .fill(AkademiaColor.accentBlobPink.opacity(0.2))
                    .frame(width: 600, height: 260)
                    .blur(radius: 100)
                    .opacity(0.7)
                    .position(x: proxy.size.width / 2, y: proxy.size.height + 20)
                    .allowsHitTesting(false)

                VStack(spacing: 0) {
                    Spacer(minLength: max(52, proxy.safeAreaInsets.top + 40))

                    VStack(spacing: 16) {
                        AkademiaAchievementBadgeView(style: .rank(1, label: "Топ"), size: 200)

                        AkademiaLevelProgressView(progress: result.masteryProgress)
                            .padding(.horizontal, 8)

                        Text("+50 баллов за задание!")
                            .font(.system(size: 22, weight: .semibold))
                            .foregroundStyle(AkademiaColor.accentPink)
                            .multilineTextAlignment(.center)

                        VStack(spacing: 0) {
                            ResultAchievementRow(title: "Отличник", subtitle: "Выполнить все задания без ошибок", points: 12)
                            Divider().padding(.leading, 16)
                            ResultAchievementRow(title: "Идеальная неделя", subtitle: "Выполнить серию из 7 уроков", points: 20)
                            Divider().padding(.leading, 16)
                            ResultAchievementRow(title: "Знаток", subtitle: "Пройти карточки, которые не знал", points: 18)
                        }
                        .background(Color(UIColor.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 26, style: .continuous))
                        .accessibilityElement(children: .contain)
                    }
                    .padding(.horizontal, 30)

                    Spacer(minLength: 34)

                    VStack(spacing: 10) {
                        Button(action: onSummary) {
                            Text("К сводке")
                                .font(.body.weight(.medium))
                                .foregroundStyle(.white)
                                .frame(maxWidth: .infinity, minHeight: 52)
                        }
                        .buttonStyle(.plain)
                        .background(AkademiaColor.accentPink, in: Capsule())
                        .shadow(color: .black.opacity(0.12), radius: 8, y: 1)

                        if result.unknownCount > 0 {
                            Button(action: onRepeatUnknown) {
                                Text("Повторить сложные")
                                    .font(.body.weight(.medium))
                                    .foregroundStyle(AkademiaColor.labelPrimary)
                                    .frame(maxWidth: .infinity, minHeight: 52)
                            }
                            .buttonStyle(.plain)
                            .background(.ultraThinMaterial, in: Capsule())
                            .overlay(Capsule().fill(Color.white.opacity(0.58)))
                            .accessibilityHint("Повторить вопросы, которые были отмечены как неизвестные")
                        }
                    }
                    .padding(.horizontal, 34)
                    .padding(.bottom, max(36, proxy.safeAreaInsets.bottom + 18))
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}

private struct ResultAchievementRow: View {
    let title: String
    let subtitle: String
    let points: Int

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.body)
                    .foregroundStyle(.primary)

                Text(subtitle)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }

            Spacer(minLength: 8)

            HStack(spacing: 4) {
                Text("+ \(points)")
                    .font(.body.weight(.semibold))
                    .monospacedDigit()

                Image(systemName: "star.fill")
                    .font(.system(size: 13, weight: .semibold))
                    .frame(width: 22, height: 22)
            }
            .foregroundStyle(AkademiaColor.accentPink)
        }
        .padding(.horizontal, 16)
        .frame(height: 68)
    }
}

@MainActor
private final class FlashcardSessionViewModel: ObservableObject {
    @Published private(set) var queue: [FlashcardSessionItem]
    @Published private(set) var completedItems: [FlashcardSessionItem] = []
    @Published private(set) var phase: FlashcardSessionPhase = .reviewing
    @Published var isShowingAnswer = false

    private var previousSkippedItems: [FlashcardSessionItem] = []
    private var repeatableUnknownCards: [Flashcard] = []
    private let originalDeck: FlashcardDeck

    init(deck: FlashcardDeck) {
        self.originalDeck = deck
        self.queue = deck.cards.map { FlashcardSessionItem(card: $0) }
    }

    var deckTitle: String { originalDeck.sourceTitle ?? originalDeck.groupTitle }
    var totalCount: Int { queue.count + completedItems.count }
    var completedCount: Int { completedItems.count }
    var unknownCount: Int { completedItems.filter { $0.result == .unknown }.count }
    var knownCount: Int { completedItems.filter { $0.result == .known }.count }
    var currentItem: FlashcardSessionItem? { queue.first }
    var progress: Double { totalCount == 0 ? 1 : Double(completedCount) / Double(totalCount) }
    var hasUnfinishedCards: Bool { !queue.isEmpty }

    var sessionResult: FlashcardSessionResult {
        let currentUnknownCards = completedItems.compactMap { $0.result == .unknown ? $0.card : nil }
        return FlashcardSessionResult(
            completedCount: completedCount,
            totalCount: totalCount,
            knownCount: knownCount,
            unknownCount: unknownCount,
            unknownCards: currentUnknownCards.isEmpty ? repeatableUnknownCards : currentUnknownCards
        )
    }

    func markKnown() {
        completeCurrent(with: .known)
    }

    func markUnknown() {
        completeCurrent(with: .unknown)
    }

    func skipNext() {
        guard !queue.isEmpty else { return }
        var item = queue.removeFirst()
        item.wasSkipped = true
        queue.append(item)
        previousSkippedItems.append(item)
        resetCardFace()
    }

    func skipPrevious() {
        guard let previous = previousSkippedItems.popLast(), !queue.isEmpty else {
            skipNext()
            return
        }

        var current = queue.removeFirst()
        current.wasSkipped = true
        queue.append(current)

        if let duplicateIndex = queue.firstIndex(where: { $0.id == previous.id }) {
            queue.remove(at: duplicateIndex)
        }
        queue.insert(previous, at: 0)
        resetCardFace()
    }

    func repeatUnknownCards() {
        let unknownCards = sessionResult.unknownCards
        guard !unknownCards.isEmpty else { return }

        repeatableUnknownCards = unknownCards
        queue = unknownCards.map { FlashcardSessionItem(card: $0) }
        completedItems = []
        previousSkippedItems = []
        phase = .reviewing
        resetCardFace()
    }

    private func completeCurrent(with result: FlashcardReviewResult) {
        guard !queue.isEmpty else { return }
        var item = queue.removeFirst()
        item.result = result
        completedItems.append(item)
        previousSkippedItems.removeAll { $0.id == item.id }
        resetCardFace()

        if queue.isEmpty {
            let unknownCards = completedItems.compactMap { $0.result == .unknown ? $0.card : nil }
            if !unknownCards.isEmpty {
                repeatableUnknownCards = unknownCards
            }
            phase = .success
        }
    }

    private func resetCardFace() {
        isShowingAnswer = false
    }
}

private struct FlashcardDeckGroup: Identifiable, Hashable {
    let id: String
    let title: String
    let decks: [FlashcardDeck]
}

private struct FlashcardDeck: Identifiable, Hashable {
    let id: String
    let groupTitle: String
    let title: String
    let subtitle: String?
    let sourceTitle: String?
    let cards: [Flashcard]

    var cardCount: Int { cards.count }
}

struct Flashcard: Identifiable, Hashable {
    let id: String
    let question: String
    let answer: String
    let sourceTitle: String?
}

private enum FlashcardReviewResult: Hashable {
    case known
    case unknown
}

private enum FlashcardSessionPhase {
    case reviewing
    case success
}

private struct FlashcardSessionItem: Identifiable, Hashable {
    let id: String
    let card: Flashcard
    var result: FlashcardReviewResult?
    var wasSkipped = false

    init(card: Flashcard) {
        self.id = card.id
        self.card = card
    }
}

struct FlashcardSessionResult: Hashable {
    let completedCount: Int
    let totalCount: Int
    let knownCount: Int
    let unknownCount: Int
    let unknownCards: [Flashcard]

    var masteryProgress: Double {
        totalCount == 0 ? 0 : Double(knownCount) / Double(totalCount)
    }
}

private extension FlashcardDeck {
    static let sampleGroups: [FlashcardDeckGroup] = [
        FlashcardDeckGroup(
            id: "constitutional-law",
            title: "Конституционное право",
            decks: [
                sampleDeck(
                    id: "federal-laws",
                    groupTitle: "Конституционное право",
                    title: "Федеральные законы",
                    subtitle: "Повторение",
                    count: 12,
                    seeds: [
                        ("Какова процедура принятия федерального закона после его принятия Государственной Думой?", "Двухэтапная процедура: одобрение Советом Федерации в течение 14 дней, затем подписание Президентом."),
                        ("Кто обладает правом законодательной инициативы?", "Президент, Правительство, депутаты, сенаторы и другие субъекты, прямо указанные Конституцией."),
                        ("Когда федеральный закон вступает в силу?", "После официального опубликования, если самим законом не установлен иной срок.")
                    ]
                ),
                sampleDeck(
                    id: "presidential-powers",
                    groupTitle: "Конституционное право",
                    title: "Полномочия Президента",
                    subtitle: "Повторение",
                    count: 20,
                    seeds: [
                        ("Какие полномочия Президента относятся к исполнительной власти?", "Президент определяет основные направления внутренней и внешней политики и обеспечивает согласованное функционирование органов власти."),
                        ("Кого Президент назначает с согласия Государственной Думы?", "Председателя Правительства."),
                        ("Что означает право вето Президента?", "Президент может отклонить федеральный закон, после чего парламент вправе преодолеть вето квалифицированным большинством.")
                    ]
                ),
                sampleDeck(
                    id: "court-system",
                    groupTitle: "Конституционное право",
                    title: "Структура судебной системы",
                    subtitle: "Повторение",
                    count: 15,
                    seeds: [
                        ("Какие суды входят в судебную систему?", "Конституционные, гражданские, административные, арбитражные и уголовные суды в установленной законом системе."),
                        ("Что обеспечивает независимость судей?", "Конституционные гарантии несменяемости, неприкосновенности и подчинения только закону."),
                        ("Какова роль Конституционного Суда?", "Он проверяет нормативные акты на соответствие Конституции и разрешает конституционно-правовые споры.")
                    ]
                )
            ]
        ),
        FlashcardDeckGroup(
            id: "civil-procedure",
            title: "Гражданский процесс",
            decks: [
                sampleDeck(id: "claims", groupTitle: "Гражданский процесс", title: "Виды исков", subtitle: nil, count: 12),
                sampleDeck(id: "civil-stages", groupTitle: "Гражданский процесс", title: "Стадии гражданского процесса", subtitle: nil, count: 15),
                sampleDeck(id: "jurisdiction", groupTitle: "Гражданский процесс", title: "Подведомственность и подсудность", subtitle: nil, count: 12)
            ]
        ),
        FlashcardDeckGroup(
            id: "budget-law",
            title: "Бюджетное право",
            decks: [
                sampleDeck(id: "budget-process", groupTitle: "Бюджетное право", title: "Стадии бюджетного процесса", subtitle: nil, count: 12),
                sampleDeck(id: "budget-principles", groupTitle: "Бюджетное право", title: "Принципы бюджетной системы", subtitle: nil, count: 15),
                sampleDeck(id: "budget-participants", groupTitle: "Бюджетное право", title: "Участники бюджетного процесса", subtitle: nil, count: 15)
            ]
        )
    ]

    static func sampleDeck(
        id: String,
        groupTitle: String,
        title: String,
        subtitle: String?,
        count: Int,
        seeds: [(String, String)] = []
    ) -> FlashcardDeck {
        let baseSeeds = seeds.isEmpty ? [
            ("Что важно повторить по теме «\(title)»?", "Ключевые понятия темы, порядок действий и юридические последствия."),
            ("Как определить главный признак темы «\(title)»?", "Нужно выделить субъектов, основания применения и результат правового регулирования."),
            ("Какая ошибка чаще всего встречается в этой теме?", "Смешение похожих институтов без проверки условий их применения.")
        ] : seeds

        let cards = (0..<count).map { index in
            let seed = baseSeeds[index % baseSeeds.count]
            return Flashcard(
                id: "\(id)-card-\(index + 1)",
                question: seed.0,
                answer: seed.1,
                sourceTitle: groupTitle
            )
        }

        return FlashcardDeck(
            id: id,
            groupTitle: groupTitle,
            title: title,
            subtitle: subtitle,
            sourceTitle: groupTitle,
            cards: cards
        )
    }
}

#Preview {
    CardsTabView(onProfileTap: {}, onSessionCompleted: { _ in }, onSummaryTap: {})
}
