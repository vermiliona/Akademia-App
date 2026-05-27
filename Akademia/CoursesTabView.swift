import SwiftUI

struct CoursesTabView: View {
    let onProfileTap: () -> Void

    var body: some View {
        GeometryReader { proxy in
            NavigationStack {
                ZStack(alignment: .top) {
                    CoursesListView(
                        topContentMargin: proxy.safeAreaInsets.top + AkademiaTopToolbarMetrics.contentHeight + 34
                    )

                    AkademiaTopToolbar(title: "Курсы", onProfileTap: onProfileTap)
                        .padding(.top, proxy.safeAreaInsets.top + 10)
                        .padding(.horizontal, 16)
                        .padding(.bottom, 8)
                        .frame(maxWidth: .infinity)
                        .background {
                            AkademiaToolbarBackground()
                                .ignoresSafeArea(edges: .top)
                        }
                }
                .navigationDestination(for: Lesson.self) { lesson in
                    LessonDetailView(lesson: lesson)
                }
                .toolbar(.hidden, for: .navigationBar)
            }
        }
        .tint(AkademiaColor.accentPink)
        .background(AkademiaColor.backgroundSecondary)
    }
}

private struct CoursesListView: View {
    private let semesterGroups = Course.sampleSemesterGroups
    let topContentMargin: CGFloat
    @State private var selectedCourse: Course?

    var body: some View {
        ScrollView {
            LazyVStack(spacing: 32) {
                ForEach(semesterGroups) { group in
                    CourseThemeGroup(group: group) { course in
                        Button {
                            selectedCourse = course
                        } label: {
                            CourseCard(course: course)
                        }
                        .buttonStyle(.plain)
                        .accessibilityHint("Открыть темы курса")
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, topContentMargin)
            .padding(.bottom, 142)
        }
        .background(AkademiaColor.backgroundSecondary)
        .navigationDestination(item: $selectedCourse) { course in
            CourseDetailView(course: course)
        }
    }
}

private struct CourseThemeGroup<Content: View>: View {
    let group: CourseSemesterGroup
    @ViewBuilder let content: (Course) -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(group.title)
                .font(AkademiaTypography.title1Emphasized)
                .tracking(0.38)
                .foregroundStyle(AkademiaColor.labelPrimary)
                .padding(.horizontal, 16)

            VStack(spacing: 12) {
                ForEach(group.courses) { course in
                    content(course)
                }
            }
        }
    }
}

private struct CourseCard: View {
    let course: Course

    var body: some View {
        VStack(alignment: .leading, spacing: course.status == .completed ? 26 : 13) {
            titleRow

            if course.status != .completed {
                ProgressView(value: course.progress)
                    .tint(AkademiaColor.accentPink)
                    .accessibilityLabel("Прогресс курса")
                    .accessibilityValue("\(course.progressPercent)%")
            }

            detailRow
        }
        .padding(.top, 16)
        .padding(.horizontal, 18)
        .padding(.bottom, 16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background {
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .fill(Color(UIColor.secondarySystemGroupedBackground))
        }
        .contentShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
    }

    private var titleRow: some View {
        HStack(alignment: .firstTextBaseline, spacing: 6) {
            Text(course.title)
                .font(.body.weight(.semibold))
                .foregroundStyle(.primary)
                .lineLimit(1)
                .truncationMode(.tail)

            Spacer(minLength: 8)

            if course.status == .completed {
                Image(systemName: "checkmark.circle.fill")
                    .font(.body.weight(.semibold))
                    .foregroundStyle(AkademiaColor.accentPink)
                    .accessibilityLabel("Завершено")
            } else {
                Text("\(course.progressPercent)%")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.secondary)
            }

            Image(systemName: "chevron.right")
                .font(.body.weight(.semibold))
                .foregroundStyle(Color(UIColor.tertiaryLabel))
                .accessibilityHidden(true)
        }
    }

    private var detailRow: some View {
        HStack {
            Text(course.semester.lowercased())
                .fontWeight(.semibold)
            Spacer(minLength: 8)
            Text("\(course.completedTopics) тем из \(course.totalTopics)")
        }
        .font(.subheadline)
        .foregroundStyle(.secondary)
    }
}

private struct CourseSemesterGroup: Identifiable, Hashable {
    let id: String
    let title: String
    let courses: [Course]
}

private struct CourseDetailView: View {
    let course: Course

    private var currentLesson: Lesson? {
        course.modules.flatMap(\.lessons).first { $0.status == .current }
    }

    var body: some View {
        List {
            Section {
                VStack(alignment: .leading, spacing: 12) {
                    Text(course.semester)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)

                    Text(course.summary)
                        .font(.body)
                        .foregroundStyle(.primary)

                    ProgressView(value: course.progress) {
                        Text("\(course.progressPercent)% завершено")
                    } currentValueLabel: {
                        Text("\(course.completedTopics) тем из \(course.totalTopics)")
                    }
                    .tint(AkademiaColor.accentPink)
                    .accessibilityLabel("Прогресс курса")
                    .accessibilityValue("\(course.progressPercent)%")
                }
                .padding(.vertical, 4)
            }

            if let currentLesson {
                Section("Продолжить обучение") {
                    NavigationLink(value: currentLesson) {
                        Label(currentLesson.title, systemImage: "play.circle.fill")
                    }
                }
            }

            ForEach(course.modules) { module in
                Section(module.title) {
                    ForEach(module.lessons) { lesson in
                        LessonNavigationRow(lesson: lesson)
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
        .listSectionSpacing(.compact)
        .navigationTitle(course.title)
        .navigationBarTitleDisplayMode(.large)
        .background(AkademiaColor.backgroundSecondary)
    }
}

private struct LessonNavigationRow: View {
    let lesson: Lesson

    var body: some View {
        if lesson.status == .locked {
            LessonRow(lesson: lesson)
                .accessibilityHint("Тема пока заблокирована")
        } else {
            NavigationLink(value: lesson) {
                LessonRow(lesson: lesson)
            }
            .accessibilityHint(lesson.status == .current ? "Продолжить тему" : "Открыть тему")
        }
    }
}

private struct LessonRow: View {
    let lesson: Lesson

    var body: some View {
        Label {
            VStack(alignment: .leading, spacing: 3) {
                Text(lesson.title)
                    .foregroundStyle(lesson.status == .locked ? .secondary : .primary)

                if let subtitle = lesson.subtitle {
                    Text(subtitle)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                if let duration = lesson.estimatedDurationMinutes {
                    Text("\(duration) мин")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        } icon: {
            Image(systemName: lesson.status.systemImage)
                .foregroundStyle(lesson.status.tint)
                .accessibilityHidden(true)
        }
    }
}

private struct LessonDetailView: View {
    let lesson: Lesson

    var body: some View {
        List {
            Section {
                Label(lesson.status.title, systemImage: lesson.status.systemImage)
                    .foregroundStyle(lesson.status.tint)

                if let subtitle = lesson.subtitle {
                    Text(subtitle)
                }

                if let duration = lesson.estimatedDurationMinutes {
                    LabeledContent("Время", value: "\(duration) мин")
                }
            }

            Section {
                if lesson.status == .locked {
                    ContentUnavailableView(
                        "Тема заблокирована",
                        systemImage: "lock.fill",
                        description: Text("Завершите предыдущие темы, чтобы открыть этот материал.")
                    )
                } else {
                    Button(lesson.status == .current ? "Продолжить" : "Начать") {
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
        .listSectionSpacing(.compact)
        .navigationTitle(lesson.title)
        .navigationBarTitleDisplayMode(.large)
    }
}

private struct Course: Identifiable, Hashable {
    let id: String
    let semester: String
    let title: String
    let summary: String
    let progress: Double
    let completedTopics: Int
    let totalTopics: Int
    let status: CourseStatus
    let modules: [CourseModule]

    var progressPercent: Int {
        Int((progress * 100).rounded())
    }
}

private struct CourseModule: Identifiable, Hashable {
    let id: String
    let title: String
    let lessons: [Lesson]
}

private struct Lesson: Identifiable, Hashable {
    let id: String
    let title: String
    let subtitle: String?
    let status: LessonStatus
    let estimatedDurationMinutes: Int?
}

private enum CourseStatus: Hashable {
    case inProgress
    case completed
}

private enum LessonStatus: Hashable {
    case available
    case current
    case completed
    case locked

    var title: String {
        switch self {
        case .available:
            return "Доступно"
        case .current:
            return "Текущая тема"
        case .completed:
            return "Завершено"
        case .locked:
            return "Заблокировано"
        }
    }

    var systemImage: String {
        switch self {
        case .available:
            return "circle"
        case .current:
            return "play.circle.fill"
        case .completed:
            return "checkmark.circle.fill"
        case .locked:
            return "lock.fill"
        }
    }

    var tint: Color {
        switch self {
        case .available:
            return .secondary
        case .current:
            return AkademiaColor.accentPink
        case .completed:
            return AkademiaColor.accentBlue
        case .locked:
            return .secondary
        }
    }
}

private extension Course {
    static let sampleSemesterGroups: [CourseSemesterGroup] = [
        CourseSemesterGroup(id: "semester-4", title: "4-й Семестр", courses: semesterFourCourses),
        CourseSemesterGroup(id: "semester-3", title: "3-й Семестр", courses: semesterThreeCourses)
    ]

    static let semesterFourCourses: [Course] = [
        Course(
            id: "constitutional-law-4",
            semester: "4-й семестр",
            title: "Конституционное право",
            summary: "Темы о конституционном строе, правах человека и системе публичной власти.",
            progress: 0.8,
            completedTopics: 48,
            totalTopics: 60,
            status: .inProgress,
            modules: [
                CourseModule(
                    id: "constitutional-law-4-foundations",
                    title: "Основы курса",
                    lessons: [
                        Lesson(id: "constitutional-law-4-1", title: "Предмет конституционного права", subtitle: "Понятие, метод и источники", status: .completed, estimatedDurationMinutes: 12),
                        Lesson(id: "constitutional-law-4-2", title: "Конституционный строй", subtitle: "Принципы и гарантии", status: .completed, estimatedDurationMinutes: 14),
                        Lesson(id: "constitutional-law-4-3", title: "Права и свободы человека", subtitle: "Личный, политический и социальный блок", status: .current, estimatedDurationMinutes: 18)
                    ]
                ),
                CourseModule(
                    id: "constitutional-law-4-power",
                    title: "Публичная власть",
                    lessons: [
                        Lesson(id: "constitutional-law-4-4", title: "Президент и парламент", subtitle: "Полномочия и взаимодействие", status: .available, estimatedDurationMinutes: 16),
                        Lesson(id: "constitutional-law-4-5", title: "Правительство", subtitle: "Компетенция и ответственность", status: .locked, estimatedDurationMinutes: 15)
                    ]
                )
            ]
        ),
        Course(
            id: "civil-procedure-4",
            semester: "4-й семестр",
            title: "Гражданский процесс",
            summary: "Пошаговое изучение стадий гражданского судопроизводства и процессуальных документов.",
            progress: 0.5,
            completedTopics: 35,
            totalTopics: 70,
            status: .inProgress,
            modules: [
                CourseModule(
                    id: "civil-procedure-4-court",
                    title: "Суд и участники",
                    lessons: [
                        Lesson(id: "civil-procedure-4-1", title: "Принципы процесса", subtitle: "Состязательность, диспозитивность, равенство", status: .completed, estimatedDurationMinutes: 13),
                        Lesson(id: "civil-procedure-4-2", title: "Подведомственность и подсудность", subtitle: "Как определить компетентный суд", status: .current, estimatedDurationMinutes: 17),
                        Lesson(id: "civil-procedure-4-3", title: "Лица, участвующие в деле", subtitle: "Права и обязанности участников", status: .locked, estimatedDurationMinutes: 12)
                    ]
                )
            ]
        ),
        Course(
            id: "budget-law-4",
            semester: "4-й семестр",
            title: "Бюджетное право",
            summary: "Структура бюджетной системы, бюджетный процесс и финансовый контроль.",
            progress: 0.9,
            completedTopics: 70,
            totalTopics: 78,
            status: .inProgress,
            modules: [
                CourseModule(
                    id: "budget-law-4-process",
                    title: "Бюджетный процесс",
                    lessons: [
                        Lesson(id: "budget-law-4-1", title: "Бюджетная система", subtitle: "Уровни и принципы", status: .completed, estimatedDurationMinutes: 11),
                        Lesson(id: "budget-law-4-2", title: "Доходы и расходы бюджета", subtitle: "Классификация и полномочия", status: .completed, estimatedDurationMinutes: 15),
                        Lesson(id: "budget-law-4-3", title: "Исполнение бюджета", subtitle: "Казначейское сопровождение", status: .current, estimatedDurationMinutes: 16)
                    ]
                )
            ]
        )
    ]

    static let semesterThreeCourses: [Course] = [
        Course(
            id: "constitutional-law-3",
            semester: "3-й семестр",
            title: "Конституционное право",
            summary: "Завершенный курс по базовым институтам конституционного права.",
            progress: 1.0,
            completedTopics: 31,
            totalTopics: 31,
            status: .completed,
            modules: [
                CourseModule(
                    id: "constitutional-law-3-review",
                    title: "Повторение",
                    lessons: [
                        Lesson(id: "constitutional-law-3-1", title: "Итоговое повторение", subtitle: "Ключевые понятия курса", status: .completed, estimatedDurationMinutes: 20)
                    ]
                )
            ]
        ),
        Course(
            id: "civil-procedure-3",
            semester: "3-й семестр",
            title: "Гражданский процесс",
            summary: "Завершенный курс по базовым правилам гражданского судопроизводства.",
            progress: 1.0,
            completedTopics: 50,
            totalTopics: 50,
            status: .completed,
            modules: [
                CourseModule(
                    id: "civil-procedure-3-review",
                    title: "Повторение",
                    lessons: [
                        Lesson(id: "civil-procedure-3-1", title: "Итоговое повторение", subtitle: "Стадии процесса и участники", status: .completed, estimatedDurationMinutes: 18)
                    ]
                )
            ]
        ),
        Course(
            id: "budget-law-3",
            semester: "3-й семестр",
            title: "Бюджетное право",
            summary: "Завершенный курс по устройству бюджетной системы.",
            progress: 1.0,
            completedTopics: 40,
            totalTopics: 40,
            status: .completed,
            modules: [
                CourseModule(
                    id: "budget-law-3-review",
                    title: "Повторение",
                    lessons: [
                        Lesson(id: "budget-law-3-1", title: "Итоговое повторение", subtitle: "Доходы, расходы и контроль", status: .completed, estimatedDurationMinutes: 16)
                    ]
                )
            ]
        )
    ]
}

#Preview {
    CoursesTabView(onProfileTap: {})
}
