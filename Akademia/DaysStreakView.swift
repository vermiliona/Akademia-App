import SwiftUI

struct StreakSummary: Hashable {
    let currentStreak: Int
    let bestStreak: Int
    let milestoneTarget: Int
    let completedDays: [WeekdayProgress]
    let streakStartedAt: Date?
    let todayXP: Int?
}

struct WeekdayProgress: Identifiable, Hashable {
    let id: UUID
    let shortTitle: String
    let isCompleted: Bool
    let isToday: Bool

    init(id: UUID = UUID(), shortTitle: String, isCompleted: Bool, isToday: Bool) {
        self.id = id
        self.shortTitle = shortTitle
        self.isCompleted = isCompleted
        self.isToday = isToday
    }
}

struct DaysStreakView: View {
    @Environment(\.dismiss) private var dismiss

    let summary: StreakSummary

    init(summary: StreakSummary = .preview) {
        self.summary = summary
    }

    var body: some View {
        GeometryReader { proxy in
            let heroHeight = 440.0
            let contentTop = 450.0
            let buttonBottom = 60.0

            ZStack(alignment: .top) {
                AkademiaColor.backgroundSecondary
                    .ignoresSafeArea()

                RoundedRectangle(cornerRadius: 1000, style: .continuous)
                    .fill(AkademiaColor.accentBlobPink.opacity(0.25))
                    .frame(width: 600, height: 320)
                    .blur(radius: 100)
                    .opacity(0.7)
                    .position(x: proxy.size.width / 2, y: 41)
                    .allowsHitTesting(false)

                StreakHeroView(summary: summary)
                    .frame(height: heroHeight)
                    .frame(maxWidth: .infinity)

                VStack(spacing: 12) {
                    StreakChallengeView(summary: summary)
                    StreakStatsView(summary: summary)
                }
                .frame(width: 370, height: 424, alignment: .topLeading)
                .padding(.top, 20)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                .padding(.top, contentTop)

                HStack {
                    Spacer()

                    AkademiaCloseButton(accessibilityLabel: "Закрыть") {
                        dismiss()
                    }
                    .font(.system(size: 17, weight: .medium))
                    .foregroundStyle(AkademiaColor.labelPrimary)
                    .frame(width: 44, height: 44)
                    .background(Color(UIColor.secondarySystemGroupedBackground), in: Circle())
                    .shadow(color: .black.opacity(0.06), radius: 10, y: 4)
                }
                .padding(.top, 62)
                .padding(.horizontal, 16)

                StreakContinueButton {
                    dismiss()
                }
                .frame(height: 52)
                .padding(.horizontal, 34)
                .padding(.bottom, buttonBottom)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
            }
            .ignoresSafeArea()
            .tint(AkademiaColor.accentPink)
        }
    }
}

private struct StreakHeroView: View {
    let summary: StreakSummary

    var body: some View {
        VStack(spacing: 0) {
            Spacer()
                .frame(height: 88)

            ZStack(alignment: .top) {
                StreakBadgeView()
            }
            .frame(width: 200, height: 200, alignment: .top)

            Spacer()
                .frame(height: 6)

            Text("Серия этой недели")
                .font(.system(size: 28, weight: .bold))
                .tracking(0.38)
                .foregroundStyle(AkademiaColor.labelPrimary)
                .multilineTextAlignment(.center)
                .frame(width: 370, height: 34)
                .accessibilityAddTraits(.isHeader)

            Text("Продолжай в том же духе!")
                .font(.system(size: 15, weight: .semibold))
                .tracking(-0.23)
                .foregroundStyle(AkademiaColor.labelSecondary)
                .multilineTextAlignment(.center)
                .frame(height: 20)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("Серия")
                .accessibilityValue("\(summary.currentStreak) \(dayStreakTitle(for: summary.currentStreak))")

            WeekStreakView(days: summary.completedDays)
                .frame(width: 370)
                .padding(.top, 16)

            Spacer(minLength: 16)
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 16)
    }
}

private struct StreakBadgeView: View {
    var body: some View {
        Image("StreakBadge")
            .resizable()
            .scaledToFit()
            .frame(width: 200, height: 251)
        .accessibilityHidden(true)
    }
}

private struct StreakContinueButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text("Продолжить")
                .font(.system(size: 17, weight: .medium))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 52)
                .background {
                    ZStack {
                        Capsule()
                            .fill(Color.white.opacity(0.5))

                        Capsule()
                            .fill(.white)
                            .blendMode(.saturation)

                        Capsule()
                            .fill(Color(red: 0.6, green: 0.6, blue: 0.6))
                            .blendMode(.overlay)

                        Capsule()
                            .fill(AkademiaColor.accentPink)
                    }
                    .shadow(color: .black.opacity(0.12), radius: 8, x: 0, y: 1)
                    .shadow(color: .black.opacity(0.10), radius: 2, x: 0, y: 0)
                }
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Продолжить")
    }
}

private struct WeekStreakView: View {
    let days: [WeekdayProgress]

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 8) {
                ForEach(days) { day in
                    VStack(spacing: 8) {
                        Text(day.shortTitle)
                            .font(.system(size: 13, weight: .semibold))
                            .textCase(.uppercase)
                            .foregroundStyle(Color(UIColor.tertiaryLabel))
                            .frame(width: 36, height: 18)

                        ZStack {
                            Circle()
                                .fill(fillColor(for: day))
                                .frame(width: 36, height: 36)

                            if day.isCompleted {
                                Image(systemName: "checkmark")
                                    .font(.system(size: 20, weight: .semibold))
                                    .foregroundStyle(.white)
                            } else if day.isToday {
                                Circle()
                                    .stroke(AkademiaColor.accentPink, lineWidth: 3)
                                    .frame(width: 18, height: 18)
                            } else {
                                Circle()
                                    .stroke(Color(UIColor.secondaryLabel), style: StrokeStyle(lineWidth: 2, lineCap: .round, dash: [1, 4]))
                                    .frame(width: 22, height: 22)
                            }
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(day.shortTitle)
                    .accessibilityValue(accessibilityValue(for: day))
                }
            }
        }
    }

    private func fillColor(for day: WeekdayProgress) -> Color {
        if day.isCompleted {
            return AkademiaColor.accentPink
        }
        return day.isToday ? AkademiaColor.selectedDateFill : Color(UIColor.tertiarySystemFill)
    }

    private func accessibilityValue(for day: WeekdayProgress) -> String {
        switch (day.isCompleted, day.isToday) {
        case (true, true): return "Сегодня выполнено"
        case (true, false): return "Выполнено"
        case (false, true): return "Сегодня еще не выполнено"
        case (false, false): return "Не выполнено"
        }
    }
}

private struct StreakChallengeView: View {
    let summary: StreakSummary

    private var remainingDays: Int {
        max(summary.milestoneTarget - summary.currentStreak, 0)
    }

    var body: some View {
        ZStack(alignment: .topLeading) {
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [Color(red: 1, green: 0.176, blue: 0.333), Color(red: 0.745, green: 0, blue: 0.243)],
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

                Text("\(summary.currentStreak) из \(summary.milestoneTarget) дней")
                    .font(.system(size: 15, weight: .semibold))
                    .tracking(-0.23)
                    .foregroundStyle(Color(red: 1.0, green: 0.788, blue: 0.918))
                    .lineLimit(1)
                    .frame(height: 20)
            }
            .frame(width: 120)
            .offset(x: 0, y: -22)

            Text("Цель: серия \(summary.milestoneTarget) дней подряд")
                .font(.system(size: 17, weight: .semibold))
                .tracking(-0.43)
                .foregroundStyle(.white)
                .lineLimit(1)
                .truncationMode(.tail)
                .minimumScaleFactor(0.82)
                .frame(width: 225, height: 22, alignment: .leading)
                .position(x: 234.5, y: 29)

            StreakMilestoneProgressView(value: summary.currentStreak, total: summary.milestoneTarget)
                .frame(width: 225, height: 24)
                .position(x: 234.5, y: 62)
                .accessibilityLabel("Прогресс цели")
                .accessibilityValue("\(summary.currentStreak) из \(summary.milestoneTarget) дней")

            HStack {
                Spacer()
                Text(remainingDays == 0 ? "Цель достигнута" : "\(remainingDays) \(dayWord(for: remainingDays)) осталось")
                    .font(.system(size: 15, weight: .semibold))
                    .tracking(-0.23)
                    .foregroundStyle(Color(red: 1.0, green: 0.788, blue: 0.918))
            }
            .padding(.top, 90)
            .padding(.trailing, 18)
        }
        .frame(height: 128)
        .accessibilityElement(children: .combine)
    }
}

private struct StreakMilestoneProgressView: View {
    let value: Int
    let total: Int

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

private struct StreakStatsView: View {
    let summary: StreakSummary

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                StreakStatTile(
                    title: "Начало серии",
                    value: summary.streakStartedAt.map(formattedDate) ?? "Сегодня",
                    symbolName: "flag.fill",
                    width: 131
                )

                StreakStatTile(
                    title: "Лучшая серия",
                    value: "\(summary.bestStreak) \(dayWord(for: summary.bestStreak))",
                    symbolName: "calendar.badge.clock",
                    width: 133
                )

                if let todayXP = summary.todayXP {
                    StreakStatTile(
                        title: "Получено вчера",
                        value: "\(todayXP) очков",
                        symbolName: "star.fill",
                        width: 147
                    )
                }
            }
        }
        .frame(width: 370, height: 136, alignment: .topLeading)
        .scrollClipDisabled()
    }
}

private struct StreakStatTile: View {
    let title: String
    let value: String
    let symbolName: String
    let width: CGFloat

    var body: some View {
        ZStack(alignment: .topLeading) {
            RoundedRectangle(cornerRadius: 30, style: .continuous)
                .fill(Color(UIColor.secondarySystemGroupedBackground))
                .frame(width: width, height: 136)

            ZStack {
                Circle()
                    .fill(AkademiaColor.accentPink)

                Image(systemName: symbolName)
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(.white)
            }
            .frame(width: 40, height: 40)
            .offset(x: 14, y: 14)
            .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 0) {
                Text(title)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(AkademiaColor.labelPrimary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.82)
                    .frame(height: 17, alignment: .leading)

                Text(value)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(AkademiaColor.labelSecondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.82)
                    .frame(height: 18, alignment: .leading)
            }
            .frame(width: width - 32, height: 35, alignment: .leading)
            .offset(x: 16, y: 84)
        }
        .frame(width: width, height: 136, alignment: .topLeading)
        .accessibilityElement(children: .combine)
    }
}

private func dayStreakTitle(for count: Int) -> String {
    "\(dayWord(for: count)) подряд"
}

private func dayWord(for count: Int) -> String {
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

private func formattedDate(_ date: Date) -> String {
    let formatter = DateFormatter()
    formatter.locale = Locale(identifier: "ru_RU")
    formatter.dateFormat = "d MMM"
    return formatter.string(from: date)
}

extension StreakSummary {
    static var preview: StreakSummary {
        let calendar = Calendar(identifier: .gregorian)
        return StreakSummary(
            currentStreak: 3,
            bestStreak: 12,
            milestoneTarget: 7,
            completedDays: [
                WeekdayProgress(shortTitle: "Пн", isCompleted: true, isToday: false),
                WeekdayProgress(shortTitle: "Вт", isCompleted: true, isToday: false),
                WeekdayProgress(shortTitle: "Ср", isCompleted: true, isToday: false),
                WeekdayProgress(shortTitle: "Чт", isCompleted: false, isToday: true),
                WeekdayProgress(shortTitle: "Пт", isCompleted: false, isToday: false),
                WeekdayProgress(shortTitle: "Сб", isCompleted: false, isToday: false),
                WeekdayProgress(shortTitle: "Вс", isCompleted: false, isToday: false)
            ],
            streakStartedAt: calendar.date(byAdding: .day, value: -2, to: .now),
            todayXP: 40
        )
    }
}

#Preview {
    DaysStreakView()
}
