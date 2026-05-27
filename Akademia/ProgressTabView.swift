import SwiftUI
import Charts

struct ProgressTabView: View {
    let onProfileTap: () -> Void

    var body: some View {
        GeometryReader { proxy in
            NavigationStack {
                ZStack(alignment: .top) {
                    ProgressDashboardView(
                        topContentMargin: proxy.safeAreaInsets.top + AkademiaTopToolbarMetrics.contentHeight + 34
                    )

                    AkademiaTopToolbar(title: "Прогресс", onProfileTap: onProfileTap)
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
    }
}

struct ProgressDashboardView: View {
    let topContentMargin: CGFloat
    var headerTopSpacing: CGFloat = 82
    var showsModalGoal = false

    @State private var selectedAchievement: LearningAchievement?
    @State private var selectedRange = ProgressRange.week

    private let dashboard = ProgressDashboard.sample

    private var visibleHistory: [XPHistoryEntry] {
        dashboard.history.suffix(selectedRange.visibleDayCount)
    }

    var body: some View {
        ZStack(alignment: .topLeading) {
            AkademiaAccentBackground(accentY: -119, gradientStartY: 150)

            ScrollView {
                VStack(alignment: .leading, spacing: 28) {
                    VStack(spacing: 14) {
                        AkademiaAchievementBadgeView(style: .shieldLevel(dashboard.summary.level), size: 164)

                        VStack(spacing: 2) {
                            Text("\(dashboard.summary.totalXP) баллов")
                                .font(.system(size: 34, weight: .bold))
                                .foregroundStyle(AkademiaColor.labelPrimary)

                            Text("\(dashboard.summary.xpToNextLevel) баллов до Уровня \(dashboard.summary.level + 1)")
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundStyle(AkademiaColor.labelSecondary)
                        }

                        AkademiaLevelProgressView(progress: dashboard.summary.levelProgress)
                            .padding(.horizontal, 16)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.top, topContentMargin + headerTopSpacing)

                    if showsModalGoal {
                        ProgressGoalCard(summary: dashboard.summary)
                    }

                    ProgressShelfSection(title: "Награды", trailing: "Все") {
                        HStack(alignment: .top, spacing: 0) {
                            ProgressBadgeTile(title: "Быстрый\nстарт", badge: .gem(multiplier: 3))
                            ProgressBadgeTile(title: "Комбо\n7 дней", badge: .burst("100"))
                            ProgressBadgeTile(title: "Получен\nУровень 4", badge: .medal(text: "4", subtitle: nil))
                        }
                    }

                    ProgressShelfSection(title: "Соревнования", trailing: "Все") {
                        HStack(alignment: .top, spacing: 0) {
                            ProgressBadgeTile(title: "Топ\nнедели", badge: .rank(1, label: "Топ"))
                            ProgressBadgeTile(title: "Лучший\nв группе", badge: .medal(text: "4", subtitle: "Топ"))
                            ProgressBadgeTile(title: "2 место\nв семестре", badge: .rank(2, label: "Место"))
                        }
                    }

                    RecentActivitySection(activities: dashboard.activities)
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 142)
            }
        }
        .sheet(item: $selectedAchievement) { achievement in
            AchievementDetailView(achievement: achievement)
                .presentationDetents([.medium])
                .presentationDragIndicator(.visible)
                .presentationCornerRadius(34)
        }
    }
}

struct ProgressModalView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ProgressDashboardView(topContentMargin: 0, headerTopSpacing: 24, showsModalGoal: true)
                .background(AkademiaColor.backgroundSecondary)
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button {
                            dismiss()
                        } label: {
                            Image(systemName: "xmark")
                        }
                        .accessibilityLabel("Закрыть прогресс")
                    }
                }
        }
        .tint(AkademiaColor.accentPink)
    }
}

private struct ProgressShelfSection<Content: View>: View {
    let title: String
    let trailing: String
    let content: Content

    init(title: String, trailing: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.trailing = trailing
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .center, spacing: 10) {
                Text(title)
                    .font(AkademiaTypography.title1Emphasized)
                    .tracking(0.38)
                    .foregroundStyle(AkademiaColor.labelPrimary)
                    .lineLimit(1)

                Spacer(minLength: 10)

                Text(trailing)
                    .font(.system(size: 15, weight: .regular))
                    .tracking(-0.23)
                    .foregroundStyle(AkademiaColor.accentPink)
                    .lineLimit(1)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 7)
            }
            .padding(.horizontal, 16)

            content
                .frame(maxWidth: .infinity)
                .padding(.vertical, 22)
                .padding(.horizontal, 8)
                .background(Color(UIColor.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        }
    }
}

private struct ProgressBadgeTile: View {
    let title: String
    let badge: AkademiaAchievementBadgeStyle

    var body: some View {
        VStack(spacing: 8) {
            AkademiaAchievementBadgeView(style: badge, size: 104)

            Text(title)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(AkademiaColor.labelSecondary)
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .frame(height: 40)
        }
        .frame(maxWidth: .infinity)
    }
}

private struct ProgressGoalCard: View {
    let summary: XPProgressSummary

    private let milestoneTarget = 7

    private var currentStreak: Int {
        min(max(summary.currentStreakDays, 0), milestoneTarget)
    }

    private var remainingDays: Int {
        max(milestoneTarget - currentStreak, 0)
    }

    var body: some View {
        GeometryReader { proxy in
            let cardWidth = proxy.size.width
            let contentLeading = min(122, cardWidth * 0.33)
            let contentWidth = max(0, cardWidth - contentLeading - 23)

            ZStack(alignment: .topLeading) {
                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [
                                Color(red: 1, green: 0.176, blue: 0.333),
                                Color(red: 0.745, green: 0, blue: 0.243)
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )

                VStack(spacing: -8) {
                    ZStack(alignment: .top) {
                        Image("StreakGoalBadge")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 120, height: 140)
                            .accessibilityHidden(true)
                    }
                    .frame(width: 120, height: 120, alignment: .top)

                    Text("\(currentStreak) из \(milestoneTarget) дней")
                        .font(.system(size: 15, weight: .semibold))
                        .tracking(-0.23)
                        .foregroundStyle(Color(red: 1.0, green: 0.788, blue: 0.918))
                        .lineLimit(1)
                        .frame(height: 20)
                }
                .frame(width: 120)
                .offset(x: 0, y: -22)

                Text("Цель: серия \(milestoneTarget) дней подряд")
                    .font(.system(size: 17, weight: .semibold))
                    .tracking(-0.43)
                    .foregroundStyle(.white)
                    .lineLimit(1)
                    .truncationMode(.tail)
                    .minimumScaleFactor(0.82)
                    .frame(width: contentWidth, height: 22, alignment: .leading)
                    .position(x: contentLeading + contentWidth / 2, y: 29)

                ProgressGoalTracker()
                    .frame(width: contentWidth, height: 24)
                    .position(x: contentLeading + contentWidth / 2, y: 62)
                    .accessibilityLabel("Прогресс цели")
                    .accessibilityValue("\(currentStreak) из \(milestoneTarget) дней")

                HStack {
                    Spacer()
                    Text(remainingDays == 0 ? "Цель достигнута" : "\(remainingDays) \(progressDayWord(for: remainingDays)) осталось")
                        .font(.system(size: 15, weight: .semibold))
                        .tracking(-0.23)
                        .foregroundStyle(Color(red: 1.0, green: 0.788, blue: 0.918))
                        .lineLimit(1)
                }
                .padding(.top, 90)
                .padding(.trailing, 18)
            }
        }
        .frame(height: 128)
        .accessibilityElement(children: .combine)
    }
}

private struct ProgressGoalTracker: View {
    var body: some View {
        GeometryReader { proxy in
            let progress = 0.264
            let trackWidth = proxy.size.width

            ZStack(alignment: .topLeading) {
                Capsule()
                    .fill(Color(red: 0.251, green: 0.251, blue: 0.251))
                    .frame(height: 6)
                    .blendMode(.plusLighter)
                    .offset(y: 9)

                Capsule()
                    .fill(.white)
                    .frame(width: max(6, trackWidth * progress), height: 6)
                    .offset(y: 9)

                HStack {
                    ForEach(0..<5, id: \.self) { index in
                        Circle()
                            .fill(Color(red: 0.149, green: 0.149, blue: 0.149))
                            .blendMode(.plusLighter)
                            .frame(width: 4, height: 4)

                        if index < 4 {
                            Spacer()
                        }
                    }
                }
                .padding(.horizontal, 16)
                .offset(y: 19)
            }
        }
        .frame(height: 24)
    }
}

private struct XPSummarySection: View {
    let summary: XPProgressSummary

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Опыт")
                .font(AkademiaTypography.title1Emphasized)
                .foregroundStyle(AkademiaColor.labelPrimary)
                .padding(.horizontal, 16)

            VStack(alignment: .leading, spacing: 18) {
                HStack(alignment: .firstTextBaseline) {
                    VStack(alignment: .leading, spacing: 3) {
                        Text("\(summary.totalXP)")
                            .font(.system(size: 44, weight: .bold, design: .rounded))
                            .monospacedDigit()
                            .foregroundStyle(.primary)

                        Text("всего XP")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(.secondary)
                    }

                    Spacer(minLength: 16)

                    Gauge(value: summary.levelProgress) {
                        Text("Уровень")
                    } currentValueLabel: {
                        Text("\(summary.level)")
                            .font(.headline.weight(.bold))
                    }
                    .gaugeStyle(.accessoryCircularCapacity)
                    .tint(AkademiaColor.accentPink)
                    .accessibilityLabel("Уровень \(summary.level)")
                    .accessibilityValue("\(summary.levelProgressPercent) процентов до следующего уровня")
                }

                HStack(spacing: 12) {
                    ProgressMetricView(title: "Сегодня", value: "+\(summary.todayXP)", systemImage: "sun.max.fill")
                    ProgressMetricView(title: "За неделю", value: "+\(summary.weekXP)", systemImage: "calendar")
                }

                ProgressView(value: summary.levelProgress) {
                    Text("Уровень \(summary.level)")
                } currentValueLabel: {
                    Text("\(summary.xpToNextLevel) XP до следующего уровня")
                }
                .tint(AkademiaColor.accentPink)
                .accessibilityLabel("Прогресс до следующего уровня")
                .accessibilityValue("\(summary.currentLevelXP) из \(summary.nextLevelXP) XP")
            }
            .padding(18)
            .background(Color(UIColor.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 26, style: .continuous))
            .accessibilityElement(children: .contain)
        }
    }
}

private struct ProgressMetricView: View {
    let title: String
    let value: String
    let systemImage: String

    var body: some View {
        Label {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                Text(value)
                    .font(.body.weight(.semibold))
                    .monospacedDigit()
                    .foregroundStyle(.primary)
            }
        } icon: {
            Image(systemName: systemImage)
                .foregroundStyle(AkademiaColor.accentPink)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(Color(UIColor.tertiarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}

private struct XPHistorySection: View {
    let history: [XPHistoryEntry]
    @Binding var selectedRange: ProgressRange

    private var totalXP: Int {
        history.reduce(0) { $0 + $1.xp }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Активность")
                .font(AkademiaTypography.title1Emphasized)
                .foregroundStyle(AkademiaColor.labelPrimary)
                .padding(.horizontal, 16)

            Picker("Период", selection: $selectedRange) {
                ForEach(ProgressRange.allCases) { range in
                    Text(range.title).tag(range)
                }
            }
            .pickerStyle(.segmented)
            .padding(.horizontal, 16)
            .accessibilityLabel("Период активности")

            VStack(alignment: .leading, spacing: 10) {
                LabeledContent("XP за период", value: "\(totalXP)")
                    .font(.subheadline)

                Chart(history) { item in
                    BarMark(
                        x: .value("День", item.date, unit: .day),
                        y: .value("XP", item.xp)
                    )
                    .foregroundStyle(AkademiaColor.accentPink.gradient)
                    .cornerRadius(5)
                }
                .frame(height: 190)
                .chartXAxis {
                    AxisMarks(values: .stride(by: .day)) { _ in
                        AxisGridLine()
                        AxisValueLabel(format: .dateTime.weekday(.narrow), centered: true)
                    }
                }
                .chartYAxis {
                    AxisMarks(position: .leading)
                }
                .accessibilityLabel("История XP")
                .accessibilityValue("\(totalXP) XP за выбранный период")
            }
            .padding(18)
            .background(Color(UIColor.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 26, style: .continuous))
        }
    }
}

private struct AwardsSection: View {
    let achievements: [LearningAchievement]
    let onSelect: (LearningAchievement) -> Void

    private let columns = [
        GridItem(.adaptive(minimum: 102, maximum: 132), spacing: 14)
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .firstTextBaseline) {
                Text("Награды")
                    .font(AkademiaTypography.title1Emphasized)
                    .foregroundStyle(AkademiaColor.labelPrimary)

                Spacer()

                Text("\(achievements.filter(\.isUnlocked).count) из \(achievements.count)")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.secondary)
                    .monospacedDigit()
            }
            .padding(.horizontal, 16)

            LazyVGrid(columns: columns, spacing: 14) {
                ForEach(achievements) { achievement in
                    Button {
                        onSelect(achievement)
                    } label: {
                        AchievementTile(achievement: achievement)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(achievement.title)
                    .accessibilityValue(achievement.isUnlocked ? "Получена" : "Заблокирована")
                    .accessibilityHint(achievement.isUnlocked ? "Открыть сведения о награде" : "Открыть прогресс награды")
                }
            }
        }
    }
}

private struct AchievementTile: View {
    let achievement: LearningAchievement

    var body: some View {
        VStack(spacing: 10) {
            ZStack {
                Circle()
                    .fill(achievement.isUnlocked ? AkademiaColor.accentPink.opacity(0.14) : Color(UIColor.tertiarySystemFill))
                    .frame(width: 62, height: 62)

                Image(systemName: achievement.isUnlocked ? achievement.systemImage : "lock.fill")
                    .font(.system(size: 27, weight: .semibold))
                    .foregroundStyle(achievement.isUnlocked ? AkademiaColor.accentPink : .secondary)
                    .accessibilityHidden(true)
            }

            VStack(spacing: 3) {
                Text(achievement.title)
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.primary)
                    .lineLimit(2)
                    .multilineTextAlignment(.center)
                    .frame(minHeight: 34)

                if achievement.isUnlocked, let unlockedDate = achievement.unlockedDate {
                    Text(unlockedDate, format: .dateTime.day().month(.abbreviated))
                        .font(.caption2.weight(.medium))
                        .foregroundStyle(.secondary)
                } else if let progress = achievement.progress {
                    ProgressView(value: progress)
                        .tint(AkademiaColor.accentPink)
                        .accessibilityLabel("Прогресс награды")
                        .accessibilityValue("\(Int((progress * 100).rounded())) процентов")
                }
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity)
        .frame(height: 150)
        .background(Color(UIColor.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 22, style: .continuous))
    }
}

private struct ConsistencySection: View {
    let summary: XPProgressSummary

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Серия")
                .font(AkademiaTypography.title1Emphasized)
                .foregroundStyle(AkademiaColor.labelPrimary)
                .padding(.horizontal, 16)

            VStack(spacing: 0) {
                LabeledContent {
                    Text("\(summary.currentStreakDays) дней")
                        .font(.body.weight(.semibold))
                        .monospacedDigit()
                } label: {
                    Label("Текущая серия", systemImage: "flame.fill")
                }
                .padding(.vertical, 12)

                Divider()

                LabeledContent {
                    Text("\(summary.bestStreakDays) дней")
                        .font(.body.weight(.semibold))
                        .monospacedDigit()
                } label: {
                    Label("Лучший результат", systemImage: "rosette")
                }
                .padding(.vertical, 12)
            }
            .padding(.horizontal, 18)
            .background(Color(UIColor.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 26, style: .continuous))
            .accessibilityElement(children: .contain)
        }
    }
}

private struct RecentActivitySection: View {
    let activities: [RecentLearningActivity]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Последние действия")
                .font(AkademiaTypography.title1Emphasized)
                .foregroundStyle(AkademiaColor.labelPrimary)
                .padding(.horizontal, 16)

            VStack(spacing: 0) {
                ForEach(activities) { activity in
                    HStack(alignment: .center, spacing: 12) {
                        Image(systemName: activity.systemImage)
                            .foregroundStyle(AkademiaColor.accentPink)
                            .frame(width: 24, alignment: .center)
                            .accessibilityHidden(true)

                        VStack(alignment: .leading, spacing: 2) {
                            Text(activity.title)
                                .font(.body)
                                .foregroundStyle(.primary)
                                .lineLimit(2)

                            Text(activity.subtitle)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                                .lineLimit(1)
                        }

                        Spacer(minLength: 10)

                        Text("+\(activity.xp) XP")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(AkademiaColor.accentPink)
                            .monospacedDigit()
                            .lineLimit(1)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .frame(minHeight: 68)
                    .accessibilityElement(children: .combine)

                    if activity.id != activities.last?.id {
                        Divider()
                            .padding(.leading, 52)
                    }
                }
            }
            .background(Color(UIColor.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 26, style: .continuous))
            .accessibilityElement(children: .contain)
        }
    }
}

private struct AchievementDetailView: View {
    let achievement: LearningAchievement

    var body: some View {
        NavigationStack {
            List {
                Section {
                    VStack(spacing: 14) {
                        ZStack {
                            Circle()
                                .fill(achievement.isUnlocked ? AkademiaColor.accentPink.opacity(0.14) : Color(UIColor.tertiarySystemFill))
                                .frame(width: 86, height: 86)

                            Image(systemName: achievement.isUnlocked ? achievement.systemImage : "lock.fill")
                                .font(.system(size: 38, weight: .semibold))
                                .foregroundStyle(achievement.isUnlocked ? AkademiaColor.accentPink : .secondary)
                        }

                        Text(achievement.title)
                            .font(.title2.weight(.bold))
                            .multilineTextAlignment(.center)

                        Text(achievement.description)
                            .font(.body)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                }

                Section("Статус") {
                    if achievement.isUnlocked {
                        Label("Получена", systemImage: "checkmark.seal.fill")
                            .foregroundStyle(AkademiaColor.accentPink)

                        if let unlockedDate = achievement.unlockedDate {
                            LabeledContent("Дата", value: unlockedDate.formatted(date: .abbreviated, time: .omitted))
                        }
                    } else {
                        Label("Заблокирована", systemImage: "lock.fill")
                            .foregroundStyle(.secondary)

                        if let progress = achievement.progress {
                            ProgressView(value: progress) {
                                Text("Прогресс")
                            } currentValueLabel: {
                                Text("\(Int((progress * 100).rounded()))%")
                            }
                            .tint(AkademiaColor.accentPink)
                        }
                    }
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle("Награда")
            .navigationBarTitleDisplayMode(.inline)
            .scrollContentBackground(.hidden)
            .background {
                AkademiaAccentBackground(accentY: -96, gradientStartY: 130)
            }
        }
    }
}

private enum ProgressRange: String, CaseIterable, Identifiable {
    case day
    case week
    case month
    case sixMonths
    case year

    var id: String { rawValue }

    var title: String {
        switch self {
        case .day:
            return "Дн"
        case .week:
            return "Нед"
        case .month:
            return "Мес"
        case .sixMonths:
            return "6 мес"
        case .year:
            return "Год"
        }
    }

    var visibleDayCount: Int {
        switch self {
        case .day:
            return 1
        case .week:
            return 7
        case .month:
            return 30
        case .sixMonths:
            return 180
        case .year:
            return 365
        }
    }
}

private struct ProgressDashboard: Hashable {
    let summary: XPProgressSummary
    let history: [XPHistoryEntry]
    let achievements: [LearningAchievement]
    let activities: [RecentLearningActivity]
}

private struct XPProgressSummary: Hashable {
    let totalXP: Int
    let todayXP: Int
    let weekXP: Int
    let level: Int
    let currentLevelXP: Int
    let nextLevelXP: Int
    let currentStreakDays: Int
    let bestStreakDays: Int

    var levelProgress: Double {
        guard nextLevelXP > 0 else { return 1 }
        return min(max(Double(currentLevelXP) / Double(nextLevelXP), 0), 1)
    }

    var levelProgressPercent: Int {
        Int((levelProgress * 100).rounded())
    }

    var xpToNextLevel: Int {
        max(nextLevelXP - currentLevelXP, 0)
    }
}

private struct XPHistoryEntry: Identifiable, Hashable {
    let id = UUID()
    let date: Date
    let xp: Int
}

private struct LearningAchievement: Identifiable, Hashable {
    let id: String
    let title: String
    let description: String
    let systemImage: String
    let isUnlocked: Bool
    let unlockedDate: Date?
    let progress: Double?
}

private struct RecentLearningActivity: Identifiable, Hashable {
    let id = UUID()
    let title: String
    let subtitle: String
    let systemImage: String
    let xp: Int
}

private extension ProgressDashboard {
    static var sample: ProgressDashboard {
        ProgressDashboard(
            summary: XPProgressSummary(
                totalXP: 1280,
                todayXP: 50,
                weekXP: 260,
                level: 4,
                currentLevelXP: 280,
                nextLevelXP: 500,
                currentStreakDays: 3,
                bestStreakDays: 11
            ),
            history: sampleHistory(),
            achievements: [
                LearningAchievement(
                    id: "first-lesson",
                    title: "Первый урок",
                    description: "Завершите первый урок в любом курсе.",
                    systemImage: "book.closed.fill",
                    isUnlocked: true,
                    unlockedDate: dayOffset(-18),
                    progress: nil
                ),
                LearningAchievement(
                    id: "first-session",
                    title: "Первая сессия",
                    description: "Пройдите первую сессию с карточками.",
                    systemImage: "rectangle.stack.fill",
                    isUnlocked: true,
                    unlockedDate: dayOffset(-12),
                    progress: nil
                ),
                LearningAchievement(
                    id: "hundred-xp",
                    title: "100 XP",
                    description: "Наберите первые 100 XP за обучение.",
                    systemImage: "star.circle.fill",
                    isUnlocked: true,
                    unlockedDate: dayOffset(-10),
                    progress: nil
                ),
                LearningAchievement(
                    id: "perfect-session",
                    title: "Без ошибок",
                    description: "Завершите сессию карточек, отметив все ответы как известные.",
                    systemImage: "checkmark.seal.fill",
                    isUnlocked: false,
                    unlockedDate: nil,
                    progress: 0.72
                ),
                LearningAchievement(
                    id: "seven-day-streak",
                    title: "7 дней подряд",
                    description: "Занимайтесь семь дней подряд без пропусков.",
                    systemImage: "flame.fill",
                    isUnlocked: false,
                    unlockedDate: nil,
                    progress: 3.0 / 7.0
                ),
                LearningAchievement(
                    id: "five-hundred-xp",
                    title: "500 XP",
                    description: "Наберите 500 XP за уроки и карточки.",
                    systemImage: "medal.fill",
                    isUnlocked: false,
                    unlockedDate: nil,
                    progress: 0.56
                )
            ],
            activities: [
                RecentLearningActivity(title: "Карточки: Федеральные законы", subtitle: "Повторение завершено", systemImage: "rectangle.stack.fill", xp: 50),
                RecentLearningActivity(title: "Конституционное право", subtitle: "Тема «Права и свободы человека»", systemImage: "checkmark.circle.fill", xp: 35),
                RecentLearningActivity(title: "Гражданский процесс", subtitle: "Повторение сложных карточек", systemImage: "arrow.trianglehead.clockwise", xp: 20)
            ]
        )
    }

    static func sampleHistory() -> [XPHistoryEntry] {
        let values = [20, 0, 45, 30, 60, 25, 50, 15, 35, 0, 40, 55, 20, 65, 25, 30, 45, 50, 0, 35, 60, 20, 40, 75, 30, 25, 55, 45, 15, 50]
        return values.enumerated().map { index, xp in
            XPHistoryEntry(date: dayOffset(index - values.count + 1), xp: xp)
        }
    }

    static func dayOffset(_ offset: Int) -> Date {
        Calendar.current.date(byAdding: .day, value: offset, to: .now) ?? .now
    }
}

private func progressDayWord(for count: Int) -> String {
    let mod10 = count % 10
    let mod100 = count % 100

    if mod10 == 1 && mod100 != 11 {
        return "день"
    }

    if (2...4).contains(mod10) && !(12...14).contains(mod100) {
        return "дня"
    }

    return "дней"
}

#Preview {
    ProgressTabView(onProfileTap: {})
}
