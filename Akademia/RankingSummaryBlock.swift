import SwiftUI

enum RankingScope: String, CaseIterable, Identifiable {
    case group
    case cohort

    var id: String { rawValue }

    var title: String {
        switch self {
        case .group:
            return "Группа"
        case .cohort:
            return "Поток"
        }
    }

    var prepositionalTitle: String {
        switch self {
        case .group:
            return "в группе"
        case .cohort:
            return "в потоке"
        }
    }
}

struct RankingSummaryBlock: View {
    @AppStorage("showsNameInGroupRating") private var showsNameInGroupRating = true
    @AppStorage("showsNameInStreamRating") private var showsNameInStreamRating = true

    @State private var selectedScope: RankingScope = .group
    @State private var selectedUser: RankingUser?
    @State private var isFullRankingPresented = false

    private var users: [RankingUser] {
        RankingSampleData.users(
            for: selectedScope,
            isCurrentUserNameHidden: isCurrentUserNameHidden
        )
    }

    private var visibleUsers: [RankingUser] {
        RankingSampleData.summaryUsers(
            for: selectedScope,
            isCurrentUserNameHidden: isCurrentUserNameHidden
        )
        .filter { !$0.isCurrentUser }
    }

    private var currentUser: RankingUser? {
        users.first(where: \.isCurrentUser)
    }

    private var isCurrentUserNameHidden: Bool {
        switch selectedScope {
        case .group:
            return !showsNameInGroupRating
        case .cohort:
            return !showsNameInStreamRating
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            header

            VStack(spacing: 0) {
                Picker("Рейтинг", selection: $selectedScope) {
                    ForEach(RankingScope.allCases) { scope in
                        Text(scope.title).tag(scope)
                    }
                }
                .pickerStyle(.segmented)
                .padding([.horizontal, .top], 14)
                .padding(.bottom, 8)
                .accessibilityLabel("Тип рейтинга")
                .accessibilityValue(selectedScope.title)

                if let currentUser {
                    RankingCurrentUserRow(user: currentUser, scope: selectedScope)
                    Divider().padding(.leading, 16)
                }

                ForEach(visibleUsers) { user in
                    Button {
                        selectedUser = user
                    } label: {
                        RankingRow(user: user, showsCurrentUserCaption: true)
                    }
                    .buttonStyle(.plain)
                    .accessibilityHint("Открыть достижения пользователя")

                    if user.id != visibleUsers.last?.id {
                        Divider().padding(.leading, 66)
                    }
                }
            }
            .background(Color(UIColor.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 26, style: .continuous))
        }
        .sheet(item: $selectedUser) { user in
            RankingUserDetailView(user: user, scope: selectedScope)
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
                .presentationCornerRadius(38)
        }
        .sheet(isPresented: $isFullRankingPresented) {
            RankingLeaderboardView(
                initialScope: selectedScope,
                groupUsers: RankingSampleData.users(for: .group, isCurrentUserNameHidden: !showsNameInGroupRating),
                cohortUsers: RankingSampleData.users(for: .cohort, isCurrentUserNameHidden: !showsNameInStreamRating)
            )
            .presentationDetents([.large])
            .presentationDragIndicator(.visible)
            .presentationCornerRadius(38)
        }
    }

    private var header: some View {
        HStack(alignment: .firstTextBaseline) {
            Text("Рейтинг")
                .font(AkademiaTypography.title1Emphasized)
                .tracking(0.38)
                .foregroundStyle(AkademiaColor.labelPrimary)
                .accessibilityAddTraits(.isHeader)

            Spacer(minLength: 12)

            Button("Все") {
                isFullRankingPresented = true
            }
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(AkademiaColor.accentPink)
            .accessibilityLabel("Открыть полный рейтинг")
        }
        .padding(.horizontal, 16)
    }
}

struct RankingUser: Identifiable, Hashable {
    let id: UUID
    let realName: String
    let anonymousAlias: String?
    let avatarSystemImage: String?
    let xp: Int
    let rank: Int
    let previousRank: Int?
    let achievements: [AchievementSummary]
    let isCurrentUser: Bool
    let isNameHidden: Bool

    var rankDelta: Int? {
        guard let previousRank else { return nil }
        return previousRank - rank
    }

    var primaryDisplayName: String {
        if isNameHidden {
            return anonymousAlias ?? AnonymousAliasProvider.alias(for: id)
        }

        return isCurrentUser ? "Вы" : realName
    }

    var secondaryDisplayLabel: String? {
        guard isCurrentUser, isNameHidden else { return nil }
        return "Вы"
    }

    var xpText: String {
        "\(xp.formatted(.number.grouping(.automatic))) XP"
    }
}

struct AchievementSummary: Identifiable, Hashable {
    let id: UUID
    let title: String
    let description: String?
    let imageName: String?
    let systemImage: String?
    let unlockedDate: Date?
}

private struct RankingCurrentUserRow: View {
    let user: RankingUser
    let scope: RankingScope

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Ваше место")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)

                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text("#\(user.rank)")
                        .font(.title3.weight(.bold))
                        .monospacedDigit()

                    VStack(alignment: .leading, spacing: 1) {
                        Text(user.primaryDisplayName)
                            .font(.body.weight(.semibold))
                            .lineLimit(1)

                        if let secondaryDisplayLabel = user.secondaryDisplayLabel {
                            Text(secondaryDisplayLabel)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }

            Spacer(minLength: 10)

            VStack(alignment: .trailing, spacing: 5) {
                Text(user.xpText)
                    .font(.subheadline.weight(.semibold))
                    .monospacedDigit()

                RankMovementView(delta: user.rankDelta)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Ваше место в рейтинге")
        .accessibilityValue("\(user.rank) место \(scope.prepositionalTitle), \(user.xpText), \(RankMovementText.accessibilityValue(for: user.rankDelta))")
    }
}

private struct RankingRow: View {
    let user: RankingUser
    var showsCurrentUserCaption = false

    var body: some View {
        HStack(spacing: 12) {
            Text("#\(user.rank)")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.secondary)
                .monospacedDigit()
                .frame(width: 38, alignment: .leading)

            RankingAvatarView(user: user)

            VStack(alignment: .leading, spacing: 2) {
                Text(user.primaryDisplayName)
                    .font(.body)
                    .foregroundStyle(.primary)
                    .lineLimit(1)

                if showsCurrentUserCaption, let secondaryDisplayLabel = user.secondaryDisplayLabel {
                    Text(secondaryDisplayLabel)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }

            Spacer(minLength: 8)

            VStack(alignment: .trailing, spacing: 4) {
                Text(user.xpText)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.primary)
                    .monospacedDigit()

                RankMovementView(delta: user.rankDelta)
            }
        }
        .padding(.horizontal, 14)
        .frame(minHeight: 62)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityLabel)
        .accessibilityValue("\(user.xpText), \(RankMovementText.accessibilityValue(for: user.rankDelta))")
    }

    private var accessibilityLabel: String {
        if user.isNameHidden {
            return "Анонимный пользователь, \(user.rank) место"
        }

        return "\(user.primaryDisplayName), \(user.rank) место"
    }
}

private struct RankingAvatarView: View {
    let user: RankingUser

    var body: some View {
        ZStack {
            Circle()
                .fill(Color(UIColor.tertiarySystemGroupedBackground))
                .frame(width: 32, height: 32)

            Image(systemName: user.avatarSystemImage ?? (user.isNameHidden ? "person.fill.questionmark" : "person.crop.circle.fill"))
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(AkademiaColor.accentPink)
        }
        .accessibilityHidden(true)
    }
}

private struct RankMovementView: View {
    let delta: Int?

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: symbolName)
                .font(.caption2.weight(.bold))

            Text(value)
                .font(.caption.weight(.semibold))
                .monospacedDigit()
        }
        .foregroundStyle(tint)
        .accessibilityLabel(RankMovementText.accessibilityValue(for: delta))
    }

    private var value: String {
        guard let delta, delta != 0 else { return "—" }
        return "\(abs(delta))"
    }

    private var symbolName: String {
        guard let delta, delta != 0 else { return "minus" }
        return delta > 0 ? "arrow.up" : "arrow.down"
    }

    private var tint: Color {
        guard let delta, delta != 0 else { return .secondary }
        return delta > 0 ? AkademiaColor.accentBlue : AkademiaColor.accentPink
    }
}

private enum RankMovementText {
    static func accessibilityValue(for delta: Int?) -> String {
        guard let delta, delta != 0 else { return "без изменений" }
        return delta > 0 ? "поднялись на \(delta) позиции" : "опустились на \(abs(delta)) позиции"
    }
}

private struct RankingLeaderboardView: View {
    @Environment(\.dismiss) private var dismiss

    @State private var selectedScope: RankingScope
    @State private var selectedUser: RankingUser?

    let groupUsers: [RankingUser]
    let cohortUsers: [RankingUser]

    init(initialScope: RankingScope, groupUsers: [RankingUser], cohortUsers: [RankingUser]) {
        _selectedScope = State(initialValue: initialScope)
        self.groupUsers = groupUsers
        self.cohortUsers = cohortUsers
    }

    private var users: [RankingUser] {
        selectedScope == .group ? groupUsers : cohortUsers
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Picker("Рейтинг", selection: $selectedScope) {
                        ForEach(RankingScope.allCases) { scope in
                            Text(scope.title).tag(scope)
                        }
                    }
                    .pickerStyle(.segmented)
                    .accessibilityLabel("Тип рейтинга")
                }

                Section(selectedScope.title) {
                    ForEach(users) { user in
                        Button {
                            selectedUser = user
                        } label: {
                            RankingRow(user: user)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle("Рейтинг")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Готово") {
                        dismiss()
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .background(AkademiaColor.backgroundSecondary)
            .sheet(item: $selectedUser) { user in
                RankingUserDetailView(user: user, scope: selectedScope)
                    .presentationDetents([.medium, .large])
                    .presentationDragIndicator(.visible)
                    .presentationCornerRadius(38)
            }
        }
        .tint(AkademiaColor.accentPink)
    }
}

private struct RankingUserDetailView: View {
    let user: RankingUser
    let scope: RankingScope

    var body: some View {
        NavigationStack {
            List {
                Section {
                    VStack(spacing: 12) {
                        RankingAvatarView(user: user)
                            .scaleEffect(1.9)
                            .frame(width: 72, height: 72)

                        VStack(spacing: 4) {
                            Text(user.primaryDisplayName)
                                .font(.title2.weight(.bold))
                                .multilineTextAlignment(.center)

                            if let secondaryDisplayLabel = user.secondaryDisplayLabel {
                                Text(secondaryDisplayLabel)
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                            }
                        }

                        HStack(spacing: 8) {
                            Text("#\(user.rank) \(scope.prepositionalTitle)")
                            Text("·")
                                .foregroundStyle(.secondary)
                            Text(user.xpText)
                            Text("·")
                                .foregroundStyle(.secondary)
                            RankMovementView(delta: user.rankDelta)
                        }
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.secondary)
                        .accessibilityElement(children: .combine)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                }

                Section("Достижения") {
                    LabeledContent("Награды", value: "\(user.achievements.count)")

                    ForEach(user.achievements) { achievement in
                        AchievementSummaryRow(achievement: achievement)
                    }
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle("Профиль")
            .navigationBarTitleDisplayMode(.inline)
            .scrollContentBackground(.hidden)
            .background {
                AkademiaAccentBackground(accentY: -96, gradientStartY: 130)
            }
        }
        .accessibilityElement(children: .contain)
    }
}

private struct AchievementSummaryRow: View {
    let achievement: AchievementSummary

    var body: some View {
        Label {
            VStack(alignment: .leading, spacing: 2) {
                Text(achievement.title)
                    .font(.body)

                if let description = achievement.description {
                    Text(description)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                }
            }
        } icon: {
            if let imageName = achievement.imageName {
                Image(imageName)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 28, height: 28)
            } else {
                Image(systemName: achievement.systemImage ?? "star.fill")
                    .foregroundStyle(AkademiaColor.accentPink)
                    .frame(width: 28, height: 28)
            }
        }
        .accessibilityElement(children: .combine)
    }
}

private enum AnonymousAliasProvider {
    private static let aliases = [
        "Анонимная Панда",
        "Анонимный Барсук",
        "Анонимная Сова",
        "Анонимный Кит",
        "Анонимная Лиса",
        "Анонимный Енот",
        "Анонимная Черепаха",
        "Анонимный Дельфин",
        "Анонимная Выдра",
        "Анонимный Ворон",
        "Анонимная Капибара",
        "Анонимный Ёж"
    ]

    static func alias(for id: UUID) -> String {
        let hash = id.uuidString.unicodeScalars.reduce(0) { result, scalar in
            result + Int(scalar.value)
        }
        return aliases[abs(hash) % aliases.count]
    }
}

private enum RankingSampleData {
    static func users(for scope: RankingScope, isCurrentUserNameHidden: Bool) -> [RankingUser] {
        switch scope {
        case .group:
            return groupUsers(isCurrentUserNameHidden: isCurrentUserNameHidden)
        case .cohort:
            return cohortUsers(isCurrentUserNameHidden: isCurrentUserNameHidden)
        }
    }

    static func summaryUsers(for scope: RankingScope, isCurrentUserNameHidden: Bool) -> [RankingUser] {
        let allUsers = users(for: scope, isCurrentUserNameHidden: isCurrentUserNameHidden).sorted { $0.rank < $1.rank }
        guard let currentUser = allUsers.first(where: \.isCurrentUser) else {
            return Array(allUsers.prefix(4))
        }

        var selected = Array(allUsers.prefix(3))

        if !selected.contains(currentUser) {
            let nearby = allUsers.filter { abs($0.rank - currentUser.rank) <= 1 }
            selected.append(contentsOf: nearby)
        }

        return Array(Set(selected).sorted { $0.rank < $1.rank }.prefix(5))
    }

    private static func groupUsers(isCurrentUserNameHidden: Bool) -> [RankingUser] {
        [
            user("00000000-0000-0000-0000-000000000101", "Мария К.", xp: 1430, rank: 1, previousRank: 2, systemImage: "graduationcap.fill", achievements: [.sevenDays, .hundredXP, .perfectSession]),
            user("00000000-0000-0000-0000-000000000102", "Дмитрий Н.", xp: 1360, rank: 2, previousRank: 1, isNameHidden: true, systemImage: "person.crop.circle.fill", achievements: [.firstLesson, .hundredXP]),
            user("00000000-0000-0000-0000-000000000001", "Алексей Смирнов", xp: 1280, rank: 3, previousRank: 5, isCurrentUser: true, isNameHidden: isCurrentUserNameHidden, systemImage: "person.crop.circle.fill", achievements: [.firstLesson, .firstSession, .hundredXP]),
            user("00000000-0000-0000-0000-000000000103", "Екатерина В.", xp: 1180, rank: 4, previousRank: 3, isNameHidden: true, systemImage: "person.crop.circle.fill", achievements: [.firstSession, .perfectSession]),
            user("00000000-0000-0000-0000-000000000104", "Илья Р.", xp: 1140, rank: 5, previousRank: 5, systemImage: "book.closed.fill", achievements: [.firstLesson]),
            user("00000000-0000-0000-0000-000000000105", "София М.", xp: 1090, rank: 6, previousRank: 7, systemImage: "star.fill", achievements: [.firstSession, .hundredXP])
        ]
    }

    private static func cohortUsers(isCurrentUserNameHidden: Bool) -> [RankingUser] {
        [
            user("00000000-0000-0000-0000-000000000201", "Анна П.", xp: 2140, rank: 1, previousRank: 1, systemImage: "star.fill", achievements: [.sevenDays, .perfectSession, .hundredXP]),
            user("00000000-0000-0000-0000-000000000202", "Кирилл С.", xp: 1980, rank: 2, previousRank: 4, isNameHidden: true, systemImage: "person.fill.questionmark", achievements: [.sevenDays, .firstSession]),
            user("00000000-0000-0000-0000-000000000203", "Ольга Т.", xp: 1910, rank: 3, previousRank: 2, systemImage: "graduationcap.fill", achievements: [.firstLesson, .hundredXP]),
            user("00000000-0000-0000-0000-000000000204", "Никита З.", xp: 1850, rank: 4, previousRank: 3, systemImage: "book.closed.fill", achievements: [.firstSession]),
            user("00000000-0000-0000-0000-000000000205", "Полина А.", xp: 1730, rank: 5, previousRank: 6, isNameHidden: true, systemImage: "person.crop.circle.fill", achievements: [.hundredXP]),
            user("00000000-0000-0000-0000-000000000206", "Георгий Л.", xp: 1610, rank: 6, previousRank: 5, systemImage: "target", achievements: [.firstLesson, .perfectSession]),
            user("00000000-0000-0000-0000-000000000207", "Вера И.", xp: 1510, rank: 7, previousRank: 8, systemImage: "checkmark.seal.fill", achievements: [.firstSession, .hundredXP]),
            user("00000000-0000-0000-0000-000000000208", "Матвей Ф.", xp: 1460, rank: 8, previousRank: 7, systemImage: "flame.fill", achievements: [.sevenDays]),
            user("00000000-0000-0000-0000-000000000209", "Алина Б.", xp: 1390, rank: 9, previousRank: 9, isNameHidden: true, systemImage: "person.fill.questionmark", achievements: [.firstLesson]),
            user("00000000-0000-0000-0000-000000000210", "Роман Д.", xp: 1330, rank: 10, previousRank: 12, systemImage: "book.closed.fill", achievements: [.firstSession]),
            user("00000000-0000-0000-0000-000000000211", "Михаил Е.", xp: 1300, rank: 11, previousRank: 10, systemImage: "star.circle.fill", achievements: [.hundredXP]),
            user("00000000-0000-0000-0000-000000000001", "Алексей Смирнов", xp: 1280, rank: 12, previousRank: 14, isCurrentUser: true, isNameHidden: isCurrentUserNameHidden, systemImage: "person.crop.circle.fill", achievements: [.firstLesson, .firstSession, .hundredXP]),
            user("00000000-0000-0000-0000-000000000212", "Лев Г.", xp: 1230, rank: 13, previousRank: 11, systemImage: "target", achievements: [.firstLesson])
        ]
    }

    private static func user(
        _ idString: String,
        _ realName: String,
        xp: Int,
        rank: Int,
        previousRank: Int?,
        isCurrentUser: Bool = false,
        isNameHidden: Bool = false,
        systemImage: String?,
        achievements: [AchievementSummary]
    ) -> RankingUser {
        RankingUser(
            id: UUID(uuidString: idString) ?? UUID(),
            realName: realName,
            anonymousAlias: nil,
            avatarSystemImage: systemImage,
            xp: xp,
            rank: rank,
            previousRank: previousRank,
            achievements: achievements,
            isCurrentUser: isCurrentUser,
            isNameHidden: isNameHidden
        )
    }
}

private extension AchievementSummary {
    static let firstLesson = AchievementSummary(
        id: UUID(uuidString: "10000000-0000-0000-0000-000000000001") ?? UUID(),
        title: "Первый урок",
        description: "Завершен первый урок",
        imageName: nil,
        systemImage: "book.closed.fill",
        unlockedDate: nil
    )

    static let firstSession = AchievementSummary(
        id: UUID(uuidString: "10000000-0000-0000-0000-000000000002") ?? UUID(),
        title: "Первая сессия",
        description: "Пройдена первая сессия карточек",
        imageName: nil,
        systemImage: "rectangle.stack.fill",
        unlockedDate: nil
    )

    static let hundredXP = AchievementSummary(
        id: UUID(uuidString: "10000000-0000-0000-0000-000000000003") ?? UUID(),
        title: "100 XP",
        description: "Набраны первые 100 XP",
        imageName: nil,
        systemImage: "star.fill",
        unlockedDate: nil
    )

    static let sevenDays = AchievementSummary(
        id: UUID(uuidString: "10000000-0000-0000-0000-000000000004") ?? UUID(),
        title: "7 дней подряд",
        description: "Серия занятий без пропусков",
        imageName: nil,
        systemImage: "flame.fill",
        unlockedDate: nil
    )

    static let perfectSession = AchievementSummary(
        id: UUID(uuidString: "10000000-0000-0000-0000-000000000005") ?? UUID(),
        title: "Без ошибок",
        description: "Сессия завершена без ошибок",
        imageName: nil,
        systemImage: "checkmark.seal.fill",
        unlockedDate: nil
    )
}

#Preview {
    ScrollView {
        RankingSummaryBlock()
            .padding()
    }
    .background(AkademiaColor.backgroundSecondary)
}
