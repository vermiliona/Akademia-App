import SwiftUI

struct ProfileModalView: View {
    @Environment(\.dismiss) private var dismiss

    let onSignOut: () -> Void

    @State private var repeatCards = true
    @State private var dailyTask = true
    @State private var repeatSchedule: RepeatSchedule = .weekdays
    @State private var reminderTime = ProfileModalView.defaultReminderTime
    @State private var theme: AppTheme = .system
    @State private var isAppPrivacyEnabled = false
    @State private var isDevicePrivacyEnabled = false
    @State private var isMetadataPrivacyEnabled = false
    @AppStorage("showsNameInGroupRating") private var showsNameInGroupRating = true
    @AppStorage("showsNameInStreamRating") private var showsNameInStreamRating = true
    @State private var clearedDeviceData = false

    private static var defaultReminderTime: Date {
        Calendar.current.date(from: DateComponents(hour: 12, minute: 0)) ?? .now
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    ProfileHeaderView()
                        .listRowInsets(EdgeInsets())
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)
                }

                    Section {
                        Toggle("Повторение карточек", isOn: $repeatCards)
                        Toggle("Задание дня", isOn: $dailyTask)

                        Picker("Повтор", selection: $repeatSchedule) {
                            ForEach(RepeatSchedule.allCases) { schedule in
                                Text(schedule.title).tag(schedule)
                            }
                        }

                        DatePicker(
                            "Время напоминания",
                            selection: $reminderTime,
                            displayedComponents: .hourAndMinute
                        )
                    } header: {
                        ProfileSectionHeader("Напоминания")
                    }

                    Section {
                        Picker("Тема", selection: $theme) {
                            ForEach(AppTheme.allCases) { theme in
                                Text(theme.title).tag(theme)
                            }
                        }
                    } header: {
                        ProfileSectionHeader("Приложение и данные")
                    }

                    Section {
                        LabeledContent {
                            HStack(spacing: 12) {
                                Text(clearedDeviceData ? "0 Гб" : "3,1 Гб")

                                Button {
                                } label: {
                                    Image(systemName: "info.circle")
                                }
                                .accessibilityLabel("Подробнее о данных на устройстве")
                            }
                        } label: {
                            Text("Данные на устройстве")
                        }

                        Button("Очистить", role: .destructive) {
                            clearedDeviceData = true
                        }
                    }

                    Section {
                        NavigationLink {
                            PrivacyDetailView(
                                title: "Приложение",
                                isEnabled: $isAppPrivacyEnabled
                            )
                        } label: {
                            Text("Приложение")
                        }

                        NavigationLink {
                            PrivacyDetailView(
                                title: "Устройства",
                                isEnabled: $isDevicePrivacyEnabled
                            )
                        } label: {
                            Text("Устройства")
                        }

                        NavigationLink {
                            PrivacyDetailView(
                                title: "Метаданные",
                                isEnabled: $isMetadataPrivacyEnabled
                            )
                        } label: {
                            Text("Метаданные")
                        }
                    } header: {
                        ProfileSectionHeader("Конфиденциальность")
                    }

                    Section {
                        Toggle("Отображать имя в рейтинге группы", isOn: $showsNameInGroupRating)
                        Toggle("Отображать имя в рейтинге потока", isOn: $showsNameInStreamRating)
                    } footer: {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Ваши данные хранятся на устройстве в зашифрованном виде и могут быть доступны только с вашего разрешения.")

                            Button("Подробнее о разрешении на обработку персональных данных...") { }
                                .buttonStyle(.plain)
                                .foregroundStyle(AkademiaColor.accentPink)
                        }
                    }

                    Section {
                        Button("Выйти из профиля", role: .destructive) {
                            dismiss()
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
                                onSignOut()
                            }
                        }
                    }
                }
                .formStyle(.grouped)
                .scrollContentBackground(.hidden)
            .background(AkademiaColor.backgroundSecondary)
            .safeAreaInset(edge: .top, spacing: 0) {
                ProfileSheetToolbar(
                    onClose: { dismiss() },
                    onEdit: {}
                )
            }
            .toolbar(.hidden, for: .navigationBar)
        }
        .tint(AkademiaColor.accentPink)
    }
}

private struct ProfileSheetToolbar: View {
    let onClose: () -> Void
    let onEdit: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            Color.clear
                .frame(width: 36, height: 16)

            HStack {
                ProfileToolbarButton(
                    systemName: "xmark",
                    foregroundColor: AkademiaColor.labelSecondary,
                    backgroundColor: Color(red: 0.863, green: 0.863, blue: 0.886),
                    accessibilityLabel: "Закрыть профиль",
                    action: onClose
                )

                Spacer(minLength: 8)

                ProfileToolbarButton(
                    systemName: "square.and.pencil",
                    foregroundColor: .white,
                    backgroundColor: AkademiaColor.accentPink,
                    accessibilityLabel: "Редактировать профиль",
                    action: onEdit
                )
            }
            .frame(height: 44)
            .padding(.horizontal, 16)

            Color.clear
                .frame(height: 10)
        }
        .background(AkademiaColor.backgroundSecondary)
    }
}

private struct ProfileToolbarButton: View {
    let systemName: String
    let foregroundColor: Color
    let backgroundColor: Color
    let accessibilityLabel: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                Circle()
                    .fill(backgroundColor)
                    .frame(width: 44, height: 44)

                Image(systemName: systemName)
                    .font(.system(size: 17, weight: .medium))
                    .foregroundStyle(foregroundColor)
                    .frame(width: 36, height: 44)
            }
            .frame(width: 44, height: 44)
        }
        .buttonStyle(.plain)
        .frame(width: 44, height: 44)
        .contentShape(Circle())
        .accessibilityLabel(accessibilityLabel)
    }
}

private struct ProfileHeaderView: View {
    var body: some View {
        VStack(spacing: 16) {
            Image("SummaryAvatar")
                .resizable()
                .scaledToFill()
                .frame(width: 76, height: 76)
                .clipShape(Circle())
                .overlay(Circle().stroke(.white.opacity(0.9), lineWidth: 2))
                .shadow(color: .black.opacity(0.16), radius: 16, x: 0, y: 8)
                .accessibilityHidden(true)

            VStack(spacing: 4) {
                Text("Мария Соколова")
                    .font(AkademiaTypography.largeTitleEmphasized)
                    .tracking(0.4)
                    .foregroundStyle(AkademiaColor.labelPrimary)
                    .multilineTextAlignment(.center)
                    .accessibilityAddTraits(.isHeader)

                Text("ОБ-20-06")
                    .font(AkademiaTypography.subheadlineEmphasized)
                    .tracking(-0.23)
                    .foregroundStyle(AkademiaColor.labelSecondary)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 28)
        .padding(.horizontal, 16)
        .padding(.bottom, 16)
    }
}

private struct ProfileSectionHeader: View {
    private let title: String

    init(_ title: String) {
        self.title = title
    }

    var body: some View {
        Text(title)
            .font(.system(size: 28, weight: .bold))
            .tracking(0.38)
            .textCase(nil)
            .foregroundStyle(AkademiaColor.labelPrimary)
            .padding(.top, 8)
    }
}

private struct PrivacyDetailView: View {
    let title: String
    @Binding var isEnabled: Bool

    var body: some View {
        Form {
            Section {
                Toggle("Разрешить доступ", isOn: $isEnabled)
            }
        }
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
    }
}

private enum RepeatSchedule: String, CaseIterable, Identifiable {
    case everyDay
    case weekdays
    case weekends

    var id: Self { self }

    var title: String {
        switch self {
        case .everyDay: return "Каждый день"
        case .weekdays: return "Будние дни"
        case .weekends: return "Выходные"
        }
    }
}

private enum AppTheme: String, CaseIterable, Identifiable {
    case system
    case light
    case dark

    var id: Self { self }

    var title: String {
        switch self {
        case .system: return "Как в системе"
        case .light: return "Светлая"
        case .dark: return "Темная"
        }
    }
}

#Preview {
    ProfileModalView(onSignOut: {})
}
