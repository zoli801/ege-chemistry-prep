import AppKit
import SwiftUI
import UniformTypeIdentifiers

enum DashboardSection: String, CaseIterable, Identifiable {
    case overview = "ЛК"
    case download = "Задания"
    case practice = "Тренировка"

    var id: String { rawValue }
}

struct DashboardView: View {
    @EnvironmentObject private var auth: AuthManager
    @EnvironmentObject private var practice: PracticeStore
    @State private var section: DashboardSection = .overview

    var body: some View {
        GeometryReader { proxy in
            let compact = proxy.size.width < 1120
            let sidebarWidth = compact ? 225.0 : 280.0

            HStack(spacing: compact ? 10 : 16) {
                SidebarView(section: $section, compact: compact)
                    .frame(width: sidebarWidth)

                Group {
                    switch section {
                    case .overview:
                        OverviewView(goToDownload: { section = .download }, goToPractice: { section = .practice })
                    case .download:
                        DownloadView(goToPractice: { section = .practice })
                    case .practice:
                        PracticeView()
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .padding(compact ? 10 : 18)
        }
    }
}

struct SidebarView: View {
    @EnvironmentObject private var auth: AuthManager
    @AppStorage("isDarkTheme") private var isDarkTheme = false
    @AppStorage("appScale") private var appScale = 0.92
    @Binding var section: DashboardSection
    let compact: Bool

    var body: some View {
        GlassPanel(padding: compact ? 12 : 18) {
            VStack(alignment: .leading, spacing: compact ? 12 : 18) {
                if let user = auth.activeUser {
                    HStack(spacing: 12) {
                        AvatarView(data: user.avatarData, size: compact ? 46 : 58)
                        VStack(alignment: .leading, spacing: 4) {
                            Text(user.nickname)
                                .font(.system(size: compact ? 17 : 20, weight: .bold, design: .rounded))
                                .foregroundStyle(.ink)
                                .lineLimit(1)
                            Text(user.email)
                                .font(.system(size: 12, weight: .medium))
                                .foregroundStyle(.muted)
                                .lineLimit(1)
                        }
                    }

                    if !user.description.isEmpty {
                        Text(user.description)
                            .font(.system(size: 13))
                            .foregroundStyle(.ink.opacity(0.82))
                            .lineLimit(3)
                    }
                }

                VStack(spacing: 8) {
                    ForEach(DashboardSection.allCases) { item in
                        Button {
                            section = item
                        } label: {
                            HStack {
                                Text(item.rawValue)
                                Spacer()
                            }
                        }
                        .buttonStyle(SidebarButtonStyle(active: section == item))
                    }
                }

                Divider()

                Toggle(isOn: $isDarkTheme) {
                    Text("Темная тема")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(.ink)
                }
                .toggleStyle(.switch)

                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("Масштаб")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(.ink)
                        Spacer()
                        Text("\(Int(appScale * 100))%")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundStyle(.muted)
                    }
                    Slider(value: $appScale, in: 0.80...1.20, step: 0.05)
                    Button("100%") {
                        appScale = 1.0
                    }
                    .buttonStyle(SecondaryButtonStyle())
                }

                let stats = auth.stats()
                VStack(spacing: 8) {
                    SidebarMetric(title: "Всего решено", value: "\(stats.total)", tint: .cyanAccent)
                    SidebarMetric(title: "Правильно", value: "\(stats.correct)", tint: .greenAccent)
                    SidebarMetric(title: "Ошибки", value: "\(stats.wrong)", tint: .coralAccent)
                }

                Spacer()

                Button("Выйти") {
                    auth.logout()
                }
                .buttonStyle(SecondaryButtonStyle())
            }
            .frame(maxHeight: .infinity, alignment: .top)
        }
    }
}

struct SidebarButtonStyle: ButtonStyle {
    @Environment(\.colorScheme) private var colorScheme
    let active: Bool

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 14, weight: .semibold))
            .foregroundStyle(active ? Color.white : Color.ink)
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .background(active ? Color.cyanAccent : surface(configuration: configuration))
            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
    }

    private func surface(configuration: Configuration) -> Color {
        (colorScheme == .dark ? Color(hex: 0x172033) : Color.white)
            .opacity(configuration.isPressed ? 0.55 : 0.62)
    }
}

struct SidebarMetric: View {
    let title: String
    let value: String
    let tint: Color

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(.muted)
                Text(value)
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundStyle(.ink)
            }
            Spacer()
            Circle()
                .fill(tint)
                .frame(width: 10, height: 10)
        }
        .padding(12)
        .background(Color.softSurface)
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
    }
}

struct OverviewView: View {
    @EnvironmentObject private var auth: AuthManager
    @EnvironmentObject private var practice: PracticeStore
    let goToDownload: () -> Void
    let goToPractice: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                HeaderBlock(title: "Личный кабинет", subtitle: "Локальный аккаунт, статистика и профиль на этом Mac")

                let stats = auth.stats()
                HStack(spacing: 12) {
                    MetricTile(title: "Всего", value: "\(stats.total)", tint: .cyanAccent)
                    MetricTile(title: "Верно", value: "\(stats.correct)", tint: .greenAccent)
                    MetricTile(title: "Неверно", value: "\(stats.wrong)", tint: .coralAccent)
                    MetricTile(title: "В базе", value: "\(auth.currentProblems.count)", tint: .violetAccent)
                }

                HStack(alignment: .top, spacing: 16) {
                    GlassPanel {
                        VStack(alignment: .leading, spacing: 14) {
                            Text("По типам")
                                .font(.system(size: 18, weight: .bold))
                                .foregroundStyle(.ink)
                            ForEach(ProblemType.allCases) { type in
                                TypeProgressRow(
                                    title: "\(type.title) · \(type.subtitle)",
                                    value: stats.byType[type, default: 0],
                                    total: max(stats.total, 1),
                                    tint: tint(for: type)
                                )
                            }
                        }
                    }

                    GlassPanel {
                        VStack(alignment: .leading, spacing: 14) {
                            Text("По дням")
                                .font(.system(size: 18, weight: .bold))
                                .foregroundStyle(.ink)
                            DailyChart(stats: stats.daily)
                        }
                    }
                }

                ProfileEditor()

                HStack {
                    Button("Скачать задания") { goToDownload() }
                        .buttonStyle(PrimaryButtonStyle(tint: .greenAccent))
                    Button("Начать тренировку") {
                        practice.startVariant(from: auth.currentProblems)
                        goToPractice()
                    }
                    .buttonStyle(SecondaryButtonStyle())
                    .disabled(auth.currentProblems.isEmpty)
                }
            }
            .padding(.bottom, 18)
        }
    }

    private func tint(for type: ProblemType) -> Color {
        switch type {
        case .first: return .cyanAccent
        case .second: return .greenAccent
        case .third: return .violetAccent
        }
    }
}

struct HeaderBlock: View {
    let title: String
    let subtitle: String

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(title)
                .font(.system(size: 32, weight: .black, design: .rounded))
                .foregroundStyle(.ink)
            Text(subtitle)
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(.muted)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct TypeProgressRow: View {
    let title: String
    let value: Int
    let total: Int
    let tint: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 7) {
            HStack {
                Text(title)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(.ink)
                Spacer()
                Text("\(value)")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(.muted)
            }
            GeometryReader { proxy in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.black.opacity(0.08))
                    Capsule()
                        .fill(tint)
                        .frame(width: proxy.size.width * CGFloat(Double(value) / Double(max(total, 1))))
                }
            }
            .frame(height: 8)
        }
    }
}

struct DailyChart: View {
    let stats: [DailyStat]

    var body: some View {
        if stats.isEmpty {
            Text("Здесь появится график, когда решишь первые задания.")
                .font(.system(size: 13))
                .foregroundStyle(.muted)
                .frame(maxWidth: .infinity, minHeight: 140, alignment: .center)
        } else {
            HStack(alignment: .bottom, spacing: 8) {
                ForEach(stats.suffix(12)) { item in
                    VStack(spacing: 6) {
                        RoundedRectangle(cornerRadius: 4, style: .continuous)
                            .fill(Color.cyanAccent)
                            .frame(width: 18, height: CGFloat(max(12, min(110, item.solved * 14))))
                            .overlay(alignment: .top) {
                                if item.correct > 0 {
                                    RoundedRectangle(cornerRadius: 4, style: .continuous)
                                        .fill(Color.greenAccent)
                                        .frame(height: CGFloat(max(4, min(110, item.correct * 14))))
                                }
                            }
                        Text(item.dayKey)
                            .font(.system(size: 10, weight: .medium))
                            .foregroundStyle(.muted)
                    }
                }
            }
            .frame(maxWidth: .infinity, minHeight: 140, alignment: .bottomLeading)
        }
    }
}

struct ProfileEditor: View {
    @EnvironmentObject private var auth: AuthManager
    @State private var nickname = ""
    @State private var description = ""
    @State private var pickedAvatar: Data?

    var body: some View {
        GlassPanel {
            VStack(alignment: .leading, spacing: 12) {
                Text("Профиль")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(.ink)

                HStack(alignment: .top, spacing: 14) {
                    AvatarView(data: pickedAvatar ?? auth.activeUser?.avatarData, size: 72)

                    VStack(spacing: 10) {
                        TextField("Ник", text: $nickname)
                            .textFieldStyle(.roundedBorder)
                        TextField("Описание до 101 символа", text: $description)
                            .textFieldStyle(.roundedBorder)
                            .onChange(of: description) { value in
                                if value.count > 101 {
                                    description = String(value.prefix(101))
                                }
                            }

                        HStack {
                            Button("Аватар") { pickAvatar() }
                                .buttonStyle(SecondaryButtonStyle())
                            Text("\(description.count)/101")
                                .font(.system(size: 12, weight: .medium))
                                .foregroundStyle(.muted)
                            Spacer()
                            Button("Сохранить") {
                                auth.updateProfile(
                                    nickname: nickname,
                                    description: description,
                                    avatarData: pickedAvatar
                                )
                            }
                            .buttonStyle(PrimaryButtonStyle(tint: .violetAccent))
                        }
                    }
                }
            }
        }
        .onAppear {
            nickname = auth.activeUser?.nickname ?? ""
            description = auth.activeUser?.description ?? ""
        }
    }

    private func pickAvatar() {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.image]
        panel.allowsMultipleSelection = false
        panel.canChooseDirectories = false
        if panel.runModal() == .OK, let url = panel.url {
            pickedAvatar = try? Data(contentsOf: url)
        }
    }
}

struct AvatarView: View {
    let data: Data?
    let size: CGFloat

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(LinearGradient(
                    colors: [.cyanAccent.opacity(0.9), .greenAccent.opacity(0.9), .coralAccent.opacity(0.75)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ))

            if let data, let image = NSImage(data: data) {
                Image(nsImage: image)
                    .resizable()
                    .scaledToFill()
                    .frame(width: size, height: size)
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
            } else {
                Text("CE")
                    .font(.system(size: size * 0.34, weight: .black, design: .rounded))
                    .foregroundStyle(.white)
            }
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
    }
}

struct DownloadView: View {
    @EnvironmentObject private var auth: AuthManager
    @EnvironmentObject private var practice: PracticeStore
    @State private var request = DownloadRequest()
    let goToPractice: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                HeaderBlock(title: "Загрузка заданий", subtitle: "Парсинг запускается только по кнопке и идет с сайта Решу ЕГЭ")

                GlassPanel {
                    VStack(alignment: .leading, spacing: 16) {
                        CountControl(title: "Тип 1", subtitle: "Электронная конфигурация", value: $request.type1)
                        CountControl(title: "Тип 2", subtitle: "Свойства элементов", value: $request.type2)
                        CountControl(title: "Тип 3", subtitle: "ЭО, валентность, степени окисления", value: $request.type3)

                        HStack {
                            Button("Скачать задания") {
                                practice.download(request: request, auth: auth)
                            }
                            .buttonStyle(PrimaryButtonStyle(tint: .greenAccent))
                            .disabled(request.total == 0)

                            if !auth.currentProblems.isEmpty {
                                Button("Вариант из скачанных") {
                                    practice.startVariant(from: auth.currentProblems)
                                    goToPractice()
                                }
                                .buttonStyle(SecondaryButtonStyle())
                            }
                            Spacer()
                            Text("Будет загружено: \(request.total)")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundStyle(.muted)
                        }
                    }
                }

                DownloadStateView(state: practice.downloadState)

                GlassPanel {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Локальная база")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundStyle(.ink)
                        if auth.currentProblems.isEmpty {
                            Text("Пока пусто. Нажми «Скачать задания», чтобы собрать первый набор.")
                                .font(.system(size: 13))
                                .foregroundStyle(.muted)
                        } else {
                            ForEach(auth.currentProblems.prefix(80)) { problem in
                                HStack {
                                    Text(problem.type.title)
                                        .font(.system(size: 12, weight: .bold))
                                        .foregroundStyle(.white)
                                        .padding(.horizontal, 8)
                                        .padding(.vertical, 4)
                                        .background(tint(for: problem.type))
                                        .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                                    Text("№\(problem.remoteId)")
                                        .font(.system(size: 13, weight: .bold))
                                        .foregroundStyle(.ink)
                                    Text(problem.prompt)
                                        .font(.system(size: 13))
                                        .foregroundStyle(.muted)
                                        .lineLimit(1)
                                    Spacer()
                                }
                                .padding(.vertical, 4)
                            }
                        }
                    }
                }
            }
            .padding(.bottom, 18)
        }
    }

    private func tint(for type: ProblemType) -> Color {
        switch type {
        case .first: return .cyanAccent
        case .second: return .greenAccent
        case .third: return .violetAccent
        }
    }
}

struct CountControl: View {
    let title: String
    let subtitle: String
    @Binding var value: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.system(size: 15, weight: .bold))
                        .foregroundStyle(.ink)
                    Text(subtitle)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(.muted)
                }
                Spacer()
                Stepper("", value: $value, in: 0...250, step: 1)
                    .labelsHidden()
                TextField("", value: $value, format: .number)
                    .textFieldStyle(.roundedBorder)
                    .frame(width: 64)
            }
            Slider(
                value: Binding(
                    get: { Double(value) },
                    set: { value = min(250, max(0, Int($0))) }
                ),
                in: 0...250,
                step: 1
            )
        }
    }
}

struct DownloadStateView: View {
    let state: DownloadState

    var body: some View {
        switch state {
        case .idle:
            EmptyView()
        case .loading(let progress, let message):
            GlassPanel {
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        ProgressView()
                            .controlSize(.small)
                        Text(message)
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(.ink)
                        Spacer()
                        Text("\(Int(progress * 100))%")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundStyle(.muted)
                    }
                    ProgressView(value: progress)
                        .progressViewStyle(.linear)
                }
            }
        case .finished(let count):
            GlassPanel {
                Text("Готово: скачано \(count) заданий. Можно начинать тренировку.")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(.greenAccent)
            }
        case .failed(let message):
            GlassPanel {
                Text(message)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(.coralAccent)
            }
        }
    }
}
