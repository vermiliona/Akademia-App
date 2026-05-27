import SwiftUI

struct SummaryView: View {
    @State private var selectedTab = 0
    @State private var isProfilePresented = false
    @State private var isProgressPresented = false
    @State private var calendarBadgeColorsByDay = SummaryCalendarDay.defaultBadgeColorsByDay(calendar: Calendar(identifier: .gregorian))

    private let displayDate: Date
    private let onSignOut: () -> Void
    private let tabs: [SummaryTabItem] = [
        SummaryTabItem(
            title: "Сводка",
            symbolName: "list.dash.header.rectangle",
            selectedSymbolName: "list.dash.header.rectangle.fill"
        ),
        SummaryTabItem(
            title: "Курсы",
            symbolName: "book",
            selectedSymbolName: "book.fill"
        ),
        SummaryTabItem(
            title: "Карточки",
            symbolName: "rectangle.on.rectangle.angled",
            selectedSymbolName: "rectangle.fill.on.rectangle.angled.fill"
        ),
        SummaryTabItem(
            title: "Услуги",
            symbolName: "doc.text",
            selectedSymbolName: "doc.text.fill"
        )
    ]

    init(displayDate: Date = .now, onSignOut: @escaping () -> Void = {}) {
        self.displayDate = displayDate
        self.onSignOut = onSignOut
    }

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .bottom) {
                AkademiaColor.backgroundSecondary
                    .ignoresSafeArea()

                SummaryBackground(width: geo.size.width)

                VStack(spacing: 0) {
                    tabContent
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                }

                SummaryTabBar(
                    tabs: tabs,
                    selectedTab: $selectedTab
                )
                    .frame(width: min(SummaryMetrics.tabBarWidth, max(0, geo.size.width - 38)))
                    .padding(.bottom, tabBarBottomOffset(for: geo))
            }
        }
        .sheet(isPresented: $isProfilePresented) {
            ProfileModalView(onSignOut: onSignOut)
                .presentationDetents([.large])
                .presentationDragIndicator(.visible)
                .presentationCornerRadius(38)
        }
        .sheet(isPresented: $isProgressPresented) {
            ProgressModalView()
                .presentationDetents([.large])
                .presentationDragIndicator(.visible)
                .presentationCornerRadius(38)
        }
    }

    // MARK: - Header

    @ViewBuilder
    private var tabContent: some View {
        switch selectedTab {
        case 0:
            SummaryHomeView(
                displayDate: displayDate,
                badgeColorsByDay: calendarBadgeColorsByDay,
                onProfileTap: { isProfilePresented = true },
                onProgressTap: { isProgressPresented = true }
            )
        case 1:
            CoursesTabView(onProfileTap: { isProfilePresented = true })
        case 2:
            CardsTabView(
                onProfileTap: { isProfilePresented = true },
                onSessionCompleted: { result in
                    recordCalendarActivity(for: result)
                },
                onSummaryTap: {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        selectedTab = 0
                    }
                }
            )
        default:
            ServicesTabView(onProfileTap: { isProfilePresented = true })
        }
    }

    private func placeholderContent(_ title: String, icon: String) -> some View {
        VStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 40, weight: .light))
                .foregroundStyle(Color(UIColor.tertiaryLabel))
            Text(title)
                .font(.system(size: 17, weight: .medium))
                .foregroundStyle(Color(UIColor.secondaryLabel))
        }
        .accessibilityElement(children: .combine)
    }

    // MARK: - Helpers

    private func topToolbarOffset(for geo: GeometryProxy) -> CGFloat {
        return min(SummaryMetrics.toolbarTop, geo.size.height * 0.132)
    }

    private func tabBarBottomOffset(for geo: GeometryProxy) -> CGFloat {
        geo.safeAreaInsets.bottom > 0 ? SummaryMetrics.tabBarSafeAreaGap : SummaryMetrics.tabBarBottom
    }

    private var formattedDate: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ru_RU")
        formatter.dateFormat = "EEEE · d MMMM"
        let raw = formatter.string(from: displayDate)
        return raw.prefix(1).uppercased() + raw.dropFirst()
    }

    private var selectedTabTitle: String {
        tabs[selectedTab].title
    }

    private var selectedTabSubtitle: String? {
        selectedTab == 0 ? formattedDate : nil
    }

    private func recordCalendarActivity(for result: FlashcardSessionResult) {
        guard result.completedCount > 0 else { return }
        let calendar = Calendar(identifier: .gregorian)
        let key = SummaryCalendarDay.dayID(for: .now, calendar: calendar)
        var colors = calendarBadgeColorsByDay[key, default: []]

        if colors.isEmpty {
            colors.append(AkademiaColor.accentPink)
        }
        if result.unknownCount > 0, colors.count == 1 {
            colors.append(AkademiaColor.accentBlue)
        }

        calendarBadgeColorsByDay[key] = Array(colors.prefix(2))
    }
}

private struct SummaryHomeView: View {
    let badgeColorsByDay: [String: [Color]]
    let onProfileTap: () -> Void
    let onProgressTap: () -> Void

    private let scheduleItems = SummaryScheduleItem.samples
    @State private var visibleDate: Date
    @State private var calendarState: SummaryCalendarState = .normal

    init(displayDate: Date, badgeColorsByDay: [String: [Color]], onProfileTap: @escaping () -> Void, onProgressTap: @escaping () -> Void) {
        _visibleDate = State(initialValue: displayDate)
        self.badgeColorsByDay = badgeColorsByDay
        self.onProfileTap = onProfileTap
        self.onProgressTap = onProgressTap
    }

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                AkademiaAccentBackground(
                    accentY: calendarState == .compact ? -188 : -119,
                    gradientStartY: calendarState == .compact ? 96 : 150
                )

                ScrollView {
                    VStack(alignment: .leading, spacing: 32) {
                        SummaryScheduleSection(items: scheduleItems)
                        SummaryProgressSection(onTap: onProgressTap)
                        RankingSummaryBlock()
                        SummaryActivitySection()
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, calendarState.contentTopPadding(topInset: proxy.safeAreaInsets.top))
                    .padding(.bottom, 142)
                    .animation(.easeInOut(duration: 0.22), value: calendarState)
                }
                .coordinateSpace(name: SummaryScrollOffsetReader.coordinateSpace)
                .background(AkademiaColor.backgroundSecondary.opacity(0.001))
                .onScrollGeometryChange(for: CGFloat.self) { geometry in
                    geometry.contentOffset.y
                } action: { _, offsetY in
                    if offsetY > 22, calendarState == .normal {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            calendarState = .compact
                        }
                    } else if offsetY < 8, calendarState == .compact {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            calendarState = .normal
                        }
                    }
                }
            }
            .overlay(alignment: .top) {
                SummaryCalendarToolbar(
                    visibleDate: $visibleDate,
                    badgeColorsByDay: badgeColorsByDay,
                    topInset: proxy.safeAreaInsets.top,
                    state: $calendarState,
                    onProfileTap: onProfileTap
                )
            }
        }
    }
}

private struct SummaryCalendarToolbar: View {
    @Binding var visibleDate: Date
    let badgeColorsByDay: [String: [Color]]
    let topInset: CGFloat
    @Binding var state: SummaryCalendarState
    let onProfileTap: () -> Void

    @State private var dragOffset: CGFloat = 0
    private let calendar = Calendar(identifier: .gregorian)

    private var downwardDragOffset: CGFloat {
        max(0, min(40, dragOffset))
    }

    private var monthRows: [[SummaryCalendarDay]] {
        SummaryCalendarDay.monthRows(for: visibleDate, calendar: calendar, badgeColorsByDay: badgeColorsByDay)
    }

    private var scrollDays: [SummaryCalendarDay] {
        SummaryCalendarDay.scrollDays(startingAt: visibleDate, calendar: calendar, badgeColorsByDay: badgeColorsByDay)
    }

    private var compactDay: SummaryCalendarDay {
        SummaryCalendarDay.fromToday(calendar: calendar, badgeColorsByDay: badgeColorsByDay, isCompact: true)
    }

    private var monthTitle: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ru_RU")
        formatter.calendar = calendar
        formatter.dateFormat = "LLLL, yyyy"
        let raw = formatter.string(from: visibleDate)
        return raw.prefix(1).uppercased() + raw.dropFirst()
    }

    var body: some View {
        ZStack(alignment: .top) {
            toolbarGlass

            VStack(spacing: state == .expanded ? 12 : 4) {
                switch state {
                case .normal:
                    normalHeader
                    scrollCalendar
                case .expanded:
                    expandedHeader
                    monthCalendar
                case .compact:
                    compactHeader
                }
            }
            .padding(.top, 0)
            .padding(.horizontal, 16)
            .padding(.bottom, 29)
            .offset(y: downwardDragOffset)

            grabberDivider
                .frame(maxHeight: .infinity, alignment: .bottom)
                .padding(.bottom, 16)
                .offset(y: downwardDragOffset)

            grabberHandle
                .frame(maxHeight: .infinity, alignment: .bottom)
                .offset(y: downwardDragOffset)
        }
        .frame(height: state.toolbarHeight(topInset: topInset) + downwardDragOffset, alignment: .top)
        .frame(maxWidth: .infinity)
        .animation(.easeInOut(duration: 0.22), value: state)
        .accessibilityElement(children: .contain)
    }

    private var toolbarGlass: some View {
        UnevenRoundedRectangle(
            cornerRadii: RectangleCornerRadii(
                topLeading: 0,
                bottomLeading: 24,
                bottomTrailing: 24,
                topTrailing: 0
            ),
            style: .continuous
        )
            .fill(.ultraThinMaterial)
            .overlay(Color.white.opacity(0.07).blendMode(.screen))
            .shadow(color: .black.opacity(0.08), radius: 20, y: 5)
            .ignoresSafeArea(edges: .top)
    }

    private var normalHeader: some View {
        HStack(spacing: 5) {
            Text("Сводка")
                .font(AkademiaTypography.largeTitleEmphasized)
                .tracking(0.4)
                .frame(height: SummaryMetrics.titleLineHeight, alignment: .leading)
                .foregroundStyle(AkademiaColor.labelPrimary)
                .accessibilityAddTraits(.isHeader)

            Spacer(minLength: 12)

            AkademiaAvatarButton(action: onProfileTap)
        }
        .padding(.top, 8)
        .padding(.bottom, 10)
    }

    private var compactHeader: some View {
        ZStack {
            HStack {
                SummaryCalendarDayView(day: compactDay, showsBadges: true)
                    .frame(width: 44, height: 44)

                Spacer()

                AkademiaAvatarButton(action: onProfileTap)
            }

            Text("Сводка")
                .font(.system(size: 22, weight: .bold))
                .foregroundStyle(AkademiaColor.labelPrimary)
                .accessibilityAddTraits(.isHeader)
        }
        .frame(height: 54)
        .padding(.top, 8)
    }

    private var expandedHeader: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 0) {
                Text("Сводка")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(AkademiaColor.labelPrimary)

                Text(monthTitle)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(AkademiaColor.labelSecondary)
            }

            Spacer(minLength: 12)

            monthSwitcher

            AkademiaAvatarButton(action: onProfileTap)
        }
        .padding(.top, 8)
        .padding(.bottom, 0)
    }

    private var monthSwitcher: some View {
        HStack(spacing: 0) {
            Button {
                shiftMonth(by: -1)
            } label: {
                Image(systemName: "chevron.left")
                    .frame(width: 36, height: 36)
                    .contentShape(Rectangle())
            }
            .accessibilityLabel("Предыдущий месяц")

            Button {
                shiftMonth(by: 1)
            } label: {
                Image(systemName: "chevron.right")
                    .frame(width: 36, height: 36)
                    .contentShape(Rectangle())
            }
            .accessibilityLabel("Следующий месяц")
        }
        .buttonStyle(.plain)
        .font(.system(size: 16, weight: .semibold))
        .foregroundStyle(AkademiaColor.labelPrimary)
        .frame(height: 44)
        .padding(.horizontal, 4)
        .glassEffect(.regular.interactive(), in: Capsule())
    }

    private var scrollCalendar: some View {
        ScrollView(.horizontal) {
            LazyHStack(alignment: .top, spacing: 10) {
                ForEach(scrollDays) { day in
                    Button {
                        select(day)
                    } label: {
                        VStack(spacing: 4) {
                            Text(day.weekdayTitle)
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundStyle(Color(UIColor.tertiaryLabel))
                                .textCase(.uppercase)
                                .frame(width: 44, height: 20)

                            SummaryCalendarDayView(day: day, showsBadges: true)
                        }
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(day.accessibilityLabel)
                }
            }
            .scrollTargetLayout()
        }
        .scrollIndicators(.hidden)
        .scrollTargetBehavior(.viewAligned)
        .contentMargins(.horizontal, 0, for: .scrollContent)
        .frame(height: 68)
    }

    private var monthCalendar: some View {
        VStack(spacing: 4) {
            calendarHeader
            ForEach(monthRows.indices, id: \.self) { index in
                calendarRow(days: monthRows[index]) { day in
                    SummaryCalendarDayView(day: day, showsBadges: !day.badgeColors.isEmpty)
                }
                .frame(height: 44)
            }
        }
    }

    private var calendarHeader: some View {
        HStack {
            ForEach(SummaryCalendarDay.weekdayTitles, id: \.self) { weekday in
                Text(weekday)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Color(UIColor.tertiaryLabel))
                    .textCase(.uppercase)
                    .frame(width: 44, height: 20)

                if weekday != SummaryCalendarDay.weekdayTitles.last {
                    Spacer(minLength: 0)
                }
            }
        }
    }

    private var grabber: some View {
        Capsule()
            .fill(Color(UIColor.systemFill))
            .frame(width: 36, height: 5)
    }

    private var grabberDivider: some View {
        Rectangle()
            .fill(Color(UIColor.separator).opacity(0.28))
            .frame(height: 0.5)
            .padding(.horizontal, 16)
    }

    private var grabberHandle: some View {
        VStack(spacing: 0) {
            grabber
                .padding(.top, 5)
            Spacer(minLength: 0)
        }
        .frame(width: 72, height: 16)
        .contentShape(Rectangle())
        .onTapGesture {
            withAnimation(.easeInOut(duration: 0.22)) {
                state = state == .expanded ? .normal : .expanded
            }
        }
        .gesture(
            DragGesture(minimumDistance: 8)
                .onChanged { value in
                    dragOffset = value.translation.height
                }
                .onEnded { value in
                    defer { dragOffset = 0 }
                    if value.translation.height > 28 {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            state = state == .compact ? .normal : .expanded
                        }
                    } else if value.translation.height < -18 {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            state = state == .expanded ? .normal : state
                        }
                    }
                }
        )
        .accessibilityLabel("Развернуть календарь")
    }

    private func calendarRow<Content: View>(days: [SummaryCalendarDay], @ViewBuilder content: @escaping (SummaryCalendarDay) -> Content) -> some View {
        HStack {
            ForEach(days) { day in
                content(day)
                if day.id != days.last?.id {
                    Spacer(minLength: 0)
                }
            }
        }
    }

    private func shiftMonth(by value: Int) {
        withAnimation(.easeInOut(duration: 0.22)) {
            visibleDate = calendar.date(byAdding: .month, value: value, to: visibleDate) ?? visibleDate
        }
    }

    private func select(_ day: SummaryCalendarDay) {
        guard let date = day.date else { return }
        withAnimation(.easeInOut(duration: 0.18)) {
            visibleDate = date
        }
    }
}

private enum SummaryCalendarState {
    case normal
    case expanded
    case compact

    func toolbarHeight(topInset: CGFloat) -> CGFloat {
        switch self {
        case .normal:
            return 163
        case .expanded:
            return 407
        case .compact:
            return 91
        }
    }

    func contentTopPadding(topInset: CGFloat) -> CGFloat {
        toolbarHeight(topInset: topInset) + 16
    }
}

private struct SummaryCalendarDayView: View {
    let day: SummaryCalendarDay
    let showsBadges: Bool

    var body: some View {
        ZStack(alignment: .bottom) {
            if day.isSelected {
                Circle()
                    .fill(AkademiaColor.selectedDateFill)
                    .frame(width: 44, height: 44)
            }

            if let number = day.number {
                Text("\(number)")
                    .font(.system(size: 20, weight: day.isSelected ? .medium : .regular))
                    .tracking(day.isSelected ? 0 : -0.45)
                    .foregroundStyle(day.foregroundColor)
                    .frame(width: 44, height: 44)
            }

            HStack(spacing: 4) {
                if showsBadges {
                    ForEach(0..<day.badgeColors.count, id: \.self) { index in
                        Circle()
                            .fill(day.badgeColors[index])
                            .frame(width: 4, height: 4)
                    }
                }
            }
            .frame(width: 44, height: 4)
            .padding(.bottom, 4)
        }
        .frame(width: 44, height: 44)
        .opacity(day.isInDisplayedMonth ? 1 : 0.28)
    }
}

private struct SummaryScheduleSection: View {
    let items: [SummaryScheduleItem]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            SummarySectionTitle("Расписание")

            VStack(spacing: 0) {
                ForEach(items) { item in
                    HStack(spacing: 12) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(item.time)
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(AkademiaColor.accentPink)
                            Text(item.duration)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        .frame(width: 58, alignment: .leading)

                        VStack(alignment: .leading, spacing: 2) {
                            Text(item.title)
                                .font(.body)
                                .foregroundStyle(.primary)
                                .lineLimit(1)
                            Text(item.subtitle)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                                .lineLimit(1)
                        }

                        Spacer(minLength: 8)

                        Image(systemName: "chevron.right")
                            .font(.body.weight(.semibold))
                            .foregroundStyle(Color(UIColor.tertiaryLabel))
                    }
                    .padding(.horizontal, 16)
                    .frame(minHeight: 68)

                    if item.id != items.last?.id {
                        Divider().padding(.leading, 86)
                    }
                }
            }
            .background(Color(UIColor.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 26, style: .continuous))
        }
    }
}

private struct SummaryProgressSection: View {
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 12) {
                SummarySectionTitle("Прогресс")

                VStack(alignment: .leading, spacing: 18) {
                    HStack(alignment: .firstTextBaseline) {
                        VStack(alignment: .leading, spacing: 3) {
                            Text("1280 баллов")
                                .font(.system(size: 34, weight: .bold, design: .rounded))
                                .foregroundStyle(.primary)
                            Text("220 баллов до Уровня 5")
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(.secondary)
                        }

                        Spacer(minLength: 16)

                        Text("4")
                            .font(.title2.weight(.bold))
                            .foregroundStyle(AkademiaColor.accentPink)
                            .frame(width: 52, height: 52)
                            .background(AkademiaColor.accentPink.opacity(0.12), in: Circle())
                    }

                    ProgressView(value: 0.56)
                        .tint(AkademiaColor.accentPink)

                    HStack(spacing: 12) {
                        SummaryMetricPill(title: "Сегодня", value: "+50 XP", icon: "sun.max.fill")
                        SummaryMetricPill(title: "Серия", value: "5 дней", icon: "flame.fill")
                    }
                }
                .padding(18)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color(UIColor.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 26, style: .continuous))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityHint("Открыть подробный прогресс")
    }
}

private struct SummaryScrollOffsetReader: View {
    static let coordinateSpace = "summary-scroll"

    var body: some View {
        GeometryReader { proxy in
            Color.clear.preference(
                key: SummaryScrollOffsetKey.self,
                value: proxy.frame(in: .named(Self.coordinateSpace)).minY
            )
        }
        .frame(height: 0)
    }
}

private struct SummaryScrollOffsetKey: PreferenceKey {
    static var defaultValue: CGFloat = 0

    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = nextValue()
    }
}

private struct SummaryActivitySection: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            SummarySectionTitle("Последние действия")

            VStack(spacing: 0) {
                SummaryActivityRow(title: "Карточки: Федеральные законы", subtitle: "Повторение завершено", value: "+50 XP", icon: "rectangle.stack.fill")
                Divider().padding(.leading, 52)
                SummaryActivityRow(title: "Конституционное право", subtitle: "Права и свободы человека", value: "+35 XP", icon: "checkmark.circle.fill")
            }
            .background(Color(UIColor.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 26, style: .continuous))
        }
    }
}

private struct SummaryMetricPill: View {
    let title: String
    let value: String
    let icon: String

    var body: some View {
        Label {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                Text(value)
                    .font(.body.weight(.semibold))
                    .foregroundStyle(.primary)
            }
        } icon: {
            Image(systemName: icon)
                .foregroundStyle(AkademiaColor.accentPink)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(Color(UIColor.tertiarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}

private struct SummaryActivityRow: View {
    let title: String
    let subtitle: String
    let value: String
    let icon: String

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundStyle(AkademiaColor.accentPink)
                .frame(width: 24)

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.body)
                    .foregroundStyle(.primary)
                    .lineLimit(1)
                Text(subtitle)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }

            Spacer(minLength: 10)

            Text(value)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(AkademiaColor.accentPink)
                .monospacedDigit()
        }
        .padding(.horizontal, 16)
        .frame(minHeight: 68)
    }
}

private struct SummarySectionTitle: View {
    let title: String

    init(_ title: String) {
        self.title = title
    }

    var body: some View {
        Text(title)
            .font(AkademiaTypography.title1Emphasized)
            .tracking(0.38)
            .foregroundStyle(AkademiaColor.labelPrimary)
            .padding(.horizontal, 16)
    }
}

private struct SummaryCalendarDay: Identifiable {
    let id: String
    let date: Date?
    let number: Int?
    let isSelected: Bool
    let isWeekend: Bool
    let isInDisplayedMonth: Bool
    let badgeColors: [Color]
    var isCompact = false

    init(
        id: String = UUID().uuidString,
        date: Date? = nil,
        number: Int?,
        isSelected: Bool,
        isWeekend: Bool,
        isInDisplayedMonth: Bool = true,
        badgeColors: [Color],
        isCompact: Bool = false
    ) {
        self.id = id
        self.date = date
        self.number = number
        self.isSelected = isSelected
        self.isWeekend = isWeekend
        self.isInDisplayedMonth = isInDisplayedMonth
        self.badgeColors = badgeColors
        self.isCompact = isCompact
    }

    var foregroundColor: Color {
        if isSelected { return AkademiaColor.accentPink }
        if isWeekend { return AkademiaColor.accentPink }
        return AkademiaColor.labelPrimary
    }

    var weekdayTitle: String {
        guard let date else { return "" }
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ru_RU")
        formatter.dateFormat = "EE"
        return formatter.string(from: date)
    }

    var accessibilityLabel: String {
        guard let date else { return "Пустой день" }
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ru_RU")
        formatter.dateStyle = .full
        formatter.timeStyle = .none
        return formatter.string(from: date)
    }

    static let weekdayTitles = ["Пн", "Вт", "Ср", "Чт", "Пт", "Сб", "Вс"]

    static func fromToday(calendar: Calendar, badgeColorsByDay: [String: [Color]], isCompact: Bool = false) -> SummaryCalendarDay {
        let today = calendar.startOfDay(for: .now)
        let day = calendar.component(.day, from: today)
        let weekday = calendar.component(.weekday, from: today)
        let isWeekend = weekday == 1 || weekday == 7
        let key = dayID(for: today, calendar: calendar)
        return SummaryCalendarDay(
            id: key,
            date: today,
            number: day,
            isSelected: true,
            isWeekend: isWeekend,
            isInDisplayedMonth: true,
            badgeColors: badgeColorsByDay[key] ?? [AkademiaColor.accentPink],
            isCompact: isCompact
        )
    }

    static func scrollDays(startingAt date: Date, calendar: Calendar, badgeColorsByDay: [String: [Color]]) -> [SummaryCalendarDay] {
        let selectedStart = calendar.startOfDay(for: date)
        let today = calendar.startOfDay(for: .now)

        return (0..<45).compactMap { offset in
            guard let dayDate = calendar.date(byAdding: .day, value: offset, to: selectedStart) else { return nil }
            return day(for: dayDate, today: today, calendar: calendar, badgeColorsByDay: badgeColorsByDay)
        }
    }

    static func monthRows(for date: Date, calendar: Calendar, badgeColorsByDay: [String: [Color]]) -> [[SummaryCalendarDay]] {
        guard
            let monthInterval = calendar.dateInterval(of: .month, for: date),
            let daysRange = calendar.range(of: .day, in: .month, for: date)
        else { return [] }

        let today = calendar.startOfDay(for: .now)
        let firstWeekday = calendar.component(.weekday, from: monthInterval.start)
        let leadingEmptyDays = (firstWeekday + 5) % 7
        var days: [SummaryCalendarDay] = []

        if leadingEmptyDays > 0 {
            for offset in stride(from: leadingEmptyDays, through: 1, by: -1) {
                if let dayDate = calendar.date(byAdding: .day, value: -offset, to: monthInterval.start) {
                    days.append(day(for: dayDate, today: today, calendar: calendar, badgeColorsByDay: badgeColorsByDay, isInDisplayedMonth: false))
                }
            }
        }

        for dayNumber in daysRange {
            var components = calendar.dateComponents([.year, .month], from: monthInterval.start)
            components.day = dayNumber
            if let dayDate = calendar.date(from: components) {
                days.append(day(for: dayDate, today: today, calendar: calendar, badgeColorsByDay: badgeColorsByDay, isInDisplayedMonth: true))
            }
        }

        let visibleDayCount = 42
        var trailingOffset = 0
        while days.count < visibleDayCount {
            guard let nextDate = calendar.date(byAdding: .day, value: trailingOffset, to: monthInterval.end) else { break }
            days.append(day(for: nextDate, today: today, calendar: calendar, badgeColorsByDay: badgeColorsByDay, isInDisplayedMonth: false))
            trailingOffset += 1
        }

        return stride(from: 0, to: days.count, by: 7).map { index in
            Array(days[index..<min(index + 7, days.count)])
        }
    }

    private static func day(
        for date: Date,
        today: Date,
        calendar: Calendar,
        badgeColorsByDay: [String: [Color]],
        isInDisplayedMonth: Bool = true
    ) -> SummaryCalendarDay {
        let day = calendar.component(.day, from: date)
        let weekday = calendar.component(.weekday, from: date)
        let isToday = isInDisplayedMonth && calendar.isDate(date, inSameDayAs: today)
        let key = dayID(for: date, calendar: calendar)
        return SummaryCalendarDay(
            id: key,
            date: calendar.startOfDay(for: date),
            number: day,
            isSelected: isToday,
            isWeekend: weekday == 1 || weekday == 7,
            isInDisplayedMonth: isInDisplayedMonth,
            badgeColors: isInDisplayedMonth ? badgeColorsByDay[key, default: []] : []
        )
    }

    static func defaultBadgeColorsByDay(calendar: Calendar) -> [String: [Color]] {
        let today = calendar.startOfDay(for: .now)
        let sampleOffsets: [(Int, [Color])] = [
            (0, [AkademiaColor.accentPink]),
            (1, [AkademiaColor.accentPink, AkademiaColor.accentBlue]),
            (2, [AkademiaColor.accentPink]),
            (3, [AkademiaColor.accentPink]),
            (6, [AkademiaColor.accentPink])
        ]

        return sampleOffsets.reduce(into: [:]) { result, item in
            if let date = calendar.date(byAdding: .day, value: item.0, to: today) {
                result[dayID(for: date, calendar: calendar)] = item.1
            }
        }
    }

    static func dayID(for date: Date, calendar: Calendar) -> String {
        let components = calendar.dateComponents([.year, .month, .day], from: date)
        return "\(components.year ?? 0)-\(components.month ?? 0)-\(components.day ?? 0)"
    }
}

private struct SummaryScheduleItem: Identifiable {
    let id = UUID()
    let time: String
    let duration: String
    let title: String
    let subtitle: String

    static let samples: [SummaryScheduleItem] = [
        SummaryScheduleItem(time: "10:00", duration: "90 мин", title: "Конституционное право", subtitle: "Федеральные законы"),
        SummaryScheduleItem(time: "13:30", duration: "45 мин", title: "Гражданский процесс", subtitle: "Повторение карточек"),
        SummaryScheduleItem(time: "18:00", duration: "30 мин", title: "Бюджетное право", subtitle: "Стадии бюджетного процесса")
    ]
}

private struct ToolbaredPlaceholderTabView: View {
    let title: String
    let icon: String
    let onProfileTap: () -> Void

    var body: some View {
        GeometryReader { proxy in
            NavigationStack {
                ZStack(alignment: .top) {
                    List {
                        Section {
                            ContentUnavailableView(title, systemImage: icon)
                                .frame(maxWidth: .infinity)
                                .listRowInsets(EdgeInsets(top: 28, leading: 16, bottom: 28, trailing: 16))
                        }
                    }
                    .listStyle(.insetGrouped)
                    .listSectionSpacing(.compact)
                    .contentMargins(
                        .top,
                        proxy.safeAreaInsets.top + AkademiaTopToolbarMetrics.contentHeight + 34,
                        for: .scrollContent
                    )
                    .scrollContentBackground(.hidden)
                    .background(AkademiaColor.backgroundSecondary)
                    .safeAreaInset(edge: .bottom) {
                        Color.clear.frame(height: 92)
                    }

                    AkademiaTopToolbar(title: title, onProfileTap: onProfileTap)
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

typealias MainSummaryView = SummaryView

private struct SummaryTabItem: Identifiable {
    let id = UUID()
    let title: String
    let symbolName: String
    let selectedSymbolName: String
}

private enum SummaryMetrics {
    static let toolbarTop: CGFloat = 116
    static let titleLineHeight: CGFloat = 41
    static let tabBarBottom: CGFloat = 22.5
    static let tabBarSafeAreaGap: CGFloat = 10
    static let tabBarWidth: CGFloat = 402
    static let tabBarChromeHeight: CGFloat = 61
    static let tabBarContentInset: CGFloat = 6
}

private struct SummaryBackground: View {
    let width: CGFloat

    var body: some View {
        ZStack(alignment: .top) {
            RoundedRectangle(cornerRadius: 1000)
                .fill(AkademiaColor.accentBlobPink.opacity(0.5))
                .frame(width: 600, height: 320)
                .blur(radius: 100)
                .opacity(0.7)
                .position(x: width / 2, y: -10)

            LinearGradient(
                colors: [
                    Color.white.opacity(0.0),
                    AkademiaColor.backgroundSecondary.opacity(0.82),
                    AkademiaColor.backgroundSecondary
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .frame(height: 360)
            .padding(.top, 118)
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
    }
}

private struct SummaryHeaderView: View {
    let title: String
    let subtitle: String?
    let onProfileTap: () -> Void

    var body: some View {
        HStack(alignment: .center, spacing: 5) {
            VStack(alignment: .leading, spacing: 0) {
                Text(title)
                    .font(AkademiaTypography.largeTitleEmphasized)
                    .tracking(0.4)
                    .lineSpacing(0)
                    .frame(height: SummaryMetrics.titleLineHeight, alignment: .leading)
                    .foregroundStyle(AkademiaColor.labelPrimary)
                    .accessibilityAddTraits(.isHeader)

                Text(subtitle ?? "")
                    .font(AkademiaTypography.subheadlineEmphasized)
                    .tracking(-0.23)
                    .frame(height: 20, alignment: .leading)
                    .foregroundStyle(AkademiaColor.labelSecondary)
                    .accessibilityHidden(subtitle == nil)
            }

            Spacer(minLength: 12)

            AkademiaAvatarButton(action: onProfileTap)
        }
    }
}

private struct SummaryTabBar: View {
    let tabs: [SummaryTabItem]
    @Binding var selectedTab: Int

    var body: some View {
        ZStack {
            tabBarBackground

            HStack(spacing: -8) {
                ForEach(Array(tabs.enumerated()), id: \.element.id) { index, tab in
                    tabButton(index: index, tab: tab)
                }
            }
            .padding(.horizontal, SummaryMetrics.tabBarContentInset)
        }
        .frame(height: SummaryMetrics.tabBarChromeHeight)
    }

    private var tabBarBackground: some View {
        Capsule()
            .fill(AkademiaColor.controlChrome)
            .overlay(Capsule().fill(Color.white.opacity(0.65)))
            .shadow(color: .black.opacity(0.12), radius: 20, x: 0, y: 8)
    }

    @ViewBuilder
    private func tabButton(index: Int, tab: SummaryTabItem) -> some View {
        let isSelected = selectedTab == index

        Button {
            withAnimation(.easeInOut(duration: 0.2)) {
                selectedTab = index
            }
        } label: {
            VStack(spacing: isSelected ? 1 : 0.5) {
                tabIcon(symbol: isSelected ? tab.selectedSymbolName : tab.symbolName, isSelected: isSelected)
                    .frame(height: 28)

                Text(tab.title)
                    .font(AkademiaTypography.tabLabel)
                    .tracking(-0.1)
                    .foregroundStyle(isSelected ? AkademiaColor.accentPink : AkademiaColor.labelPrimary)
                    .frame(height: 12)
            }
            .frame(maxWidth: .infinity)
            .padding(.horizontal, 8)
            .padding(.top, 6)
            .padding(.bottom, 7)
            .background {
                if isSelected {
                    Capsule()
                        .fill(AkademiaColor.controlFillTertiary)
                        .padding(.horizontal, -2)
                }
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(tab.title)
        .accessibilityAddTraits(isSelected ? [.isSelected] : [])
    }

    @ViewBuilder
    private func tabIcon(symbol: String, isSelected: Bool) -> some View {
        let color = isSelected ? AkademiaColor.accentPink : AkademiaColor.labelPrimary

        Image(systemName: symbol)
            .font(.system(size: 20, weight: .semibold))
            .foregroundStyle(color)
    }
}

#Preview {
    SummaryView(displayDate: Calendar(identifier: .gregorian).date(from: DateComponents(year: 2026, month: 5, day: 11)) ?? .now)
}
