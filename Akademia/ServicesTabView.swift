import SwiftUI

struct ServicesTabView: View {
    let onProfileTap: () -> Void
    private let serviceTypes = ServiceType.samples

    var body: some View {
        GeometryReader { proxy in
            NavigationStack {
                ZStack(alignment: .top) {
                    ServicesListView(
                        topContentMargin: proxy.safeAreaInsets.top + AkademiaTopToolbarMetrics.contentHeight + 34
                    )

                    AkademiaTopToolbar(title: "Услуги", onProfileTap: onProfileTap)
                        .padding(.top, proxy.safeAreaInsets.top + 10)
                        .padding(.horizontal, 16)
                        .padding(.bottom, 8)
                        .frame(maxWidth: .infinity)
                        .background {
                            AkademiaToolbarBackground()
                                .ignoresSafeArea(edges: .top)
                        }
                }
                .overlay(alignment: .bottom) {
                    ServiceTypesCarousel(types: serviceTypes)
                        .padding(.leading, 18)
                        .padding(.trailing, 0)
                        .padding(.bottom, servicesBottomOffset(for: proxy))
                }
                .toolbar(.hidden, for: .navigationBar)
            }
        }
        .tint(AkademiaColor.accentPink)
        .background(AkademiaColor.backgroundSecondary)
    }

    private func servicesBottomOffset(for proxy: GeometryProxy) -> CGFloat {
        let tabBarBottom = proxy.safeAreaInsets.bottom > 0 ? 10.0 : 22.5
        return tabBarBottom + 61 + 18
    }
}

private struct ServicesListView: View {
    private let documents = OrderedServiceDocument.samples

    let topContentMargin: CGFloat

    var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(alignment: .leading, spacing: 32) {
                ServiceSearchField()

                OrderedDocumentsSection(documents: documents)
            }
            .padding(.horizontal, 16)
            .padding(.top, topContentMargin)
            .padding(.bottom, 232)
            .frame(maxWidth: .infinity, alignment: .topLeading)
        }
        .background(AkademiaColor.backgroundSecondary)
    }
}

private struct ServiceSearchField: View {
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 22, weight: .regular))
                .foregroundStyle(.black)
                .frame(width: 24, height: 24)
                .accessibilityHidden(true)

            Text("Поиск")
                .font(.system(size: 17, weight: .regular))
                .tracking(-0.43)
                .foregroundStyle(Color(UIColor.tertiaryLabel))

            Spacer(minLength: 8)

            Image(systemName: "mic")
                .font(.system(size: 19, weight: .medium))
                .foregroundStyle(Color(UIColor.secondaryLabel))
                .accessibilityHidden(true)
        }
        .padding(.leading, 11)
        .padding(.trailing, 10)
        .frame(height: 44)
        .background {
            Capsule()
                .fill(AkademiaColor.controlChrome)
                .overlay(Color.white.opacity(0.5).clipShape(Capsule()))
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Поиск")
    }
}

private struct OrderedDocumentsSection: View {
    let documents: [OrderedServiceDocument]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .center, spacing: 12) {
                Text("Заказанные справки")
                    .font(.system(size: 22, weight: .bold))
                    .tracking(-0.26)
                    .foregroundStyle(AkademiaColor.labelPrimary)
                    .lineLimit(1)
                    .accessibilityAddTraits(.isHeader)

                Spacer(minLength: 8)

                Button("Все") {}
                    .font(.system(size: 15, weight: .regular))
                    .tracking(-0.23)
                    .foregroundStyle(AkademiaColor.accentPink)
                    .buttonStyle(.plain)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 7)
            }
            .padding(.horizontal, 16)

            VStack(spacing: 0) {
                ForEach(documents) { document in
                    OrderedDocumentRow(document: document)

                    if document.id != documents.last?.id {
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

private struct OrderedDocumentRow: View {
    let document: OrderedServiceDocument

    var body: some View {
        HStack(alignment: .center, spacing: 12) {
            VStack(alignment: .leading, spacing: 0) {
                Text(document.title)
                    .font(.system(size: 17, weight: .regular))
                    .tracking(-0.43)
                    .foregroundStyle(.primary)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)

                Text(document.subtitle)
                    .font(.system(size: 15, weight: .regular))
                    .tracking(-0.23)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }

            Spacer(minLength: 8)

            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(AkademiaColor.accentPink)
                .accessibilityLabel("Готово")

            Image(systemName: "chevron.right")
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(Color(UIColor.tertiaryLabel))
                .accessibilityHidden(true)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 13)
        .frame(minHeight: 68, alignment: .center)
        .contentShape(Rectangle())
    }
}

private struct ServiceTypesCarousel: View {
    let types: [ServiceType]

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 17) {
                ForEach(types) { type in
                    ServiceTypePill(type: type)
                }
            }
            .padding(.horizontal, 2)
        }
        .scrollClipDisabled()
    }
}

private struct ServiceTypePill: View {
    let type: ServiceType

    var body: some View {
        HStack(spacing: 8) {
            ZStack {
                Circle()
                    .fill(Color.white.opacity(0.35))
                    .overlay(Circle().fill(Color.black.opacity(0.05)))

                type.icon
                    .foregroundStyle(type.tint)
            }
            .frame(width: 40, height: 40)

            VStack(alignment: .leading, spacing: 0) {
                Text(type.title)
                    .font(.system(size: 15, weight: .medium))
                    .tracking(-0.2)
                    .foregroundStyle(.black)
                    .lineLimit(1)

                Text(type.detail)
                    .font(.system(size: 14, weight: .regular))
                    .tracking(-0.08)
                    .foregroundStyle(.black.opacity(0.4))
                    .lineLimit(1)
            }
        }
        .padding(.horizontal, 14)
        .frame(height: 70)
        .background {
            Capsule()
                .fill(.regularMaterial)
                .overlay(Capsule().fill(Color.white.opacity(0.7)))
        }
        .accessibilityElement(children: .combine)
    }
}

private struct OrderedServiceDocument: Identifiable {
    let id: String
    let title: String
    let subtitle: String

    static let samples: [OrderedServiceDocument] = [
        OrderedServiceDocument(
            id: "study-confirmation-1",
            title: "Подтверждающая факт обучения",
            subtitle: "0143329 от 16.04.2026"
        ),
        OrderedServiceDocument(
            id: "study-period-transfer",
            title: "О периоде обучения\n(для перевода в другой вуз)",
            subtitle: "0143327 от 16.04.2026"
        ),
        OrderedServiceDocument(
            id: "study-confirmation-2",
            title: "Подтверждающая факт обучения",
            subtitle: "0143329 от 16.04.2026"
        )
    ]
}

private struct ServiceType: Identifiable {
    let id: String
    let title: String
    let detail: String
    let symbolName: String
    let tint: Color

    var icon: some View {
        Image(systemName: symbolName)
            .font(.system(size: 17, weight: .bold))
    }

    static let samples: [ServiceType] = [
        ServiceType(
            id: "certificates",
            title: "Справки",
            detail: "до 5 рабочих дней",
            symbolName: "text.rectangle",
            tint: AkademiaColor.accentPink
        ),
        ServiceType(
            id: "extracts",
            title: "Выписки",
            detail: "до 5 рабочих дней",
            symbolName: "person.text.rectangle",
            tint: AkademiaColor.accentPink
        ),
        ServiceType(
            id: "applications",
            title: "Заявления",
            detail: "до 3 рабочих дней",
            symbolName: "doc.text",
            tint: AkademiaColor.accentPink
        )
    ]
}

#Preview {
    ServicesTabView(onProfileTap: {})
}
