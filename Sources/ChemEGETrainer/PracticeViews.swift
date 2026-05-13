import AppKit
import SwiftUI

enum ReferenceTableKind: String, CaseIterable, Identifiable {
    case periodic = "Таблица Менделеева"
    case solubility = "Таблица растворимости"

    var id: String { rawValue }

    var imageName: String {
        switch self {
        case .periodic: return "official-periodic-table"
        case .solubility: return "official-solubility-table"
        }
    }
}

struct PracticeView: View {
    @EnvironmentObject private var auth: AuthManager
    @EnvironmentObject private var practice: PracticeStore

    @State private var answer = ""
    @State private var showSolution = false
    @State private var result: Bool?
    @State private var selectedReferenceTable: ReferenceTableKind = .periodic

    var body: some View {
        ZStack {
            if let problem = practice.currentProblem {
                problemView(problem)
            } else {
                EmptyPracticeView()
            }

            if let result {
                ResultPopup(correct: result) {
                    advanceAfterResult()
                }
                .transition(.scale(scale: 0.9).combined(with: .opacity))
            }
        }
        .animation(.spring(response: 0.26, dampingFraction: 0.86), value: result)
        .onChange(of: practice.currentProblem?.remoteId) { _ in
            resetProblemState()
        }
    }

    private func problemView(_ problem: Problem) -> some View {
        GeometryReader { proxy in
            let compact = proxy.size.width < 960
            let questionWidth = max(350, min(560, proxy.size.width * 0.45))

            VStack(alignment: .leading, spacing: compact ? 10 : 14) {
                HeaderBlock(
                    title: "Тренировка",
                    subtitle: "\(problem.type.title) · №\(problem.remoteId) · \(practice.currentIndex + 1)/\(max(practice.activeQueue.count, 1))"
                )
                .layoutPriority(1)

                if compact {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 12) {
                            questionPanel(problem)
                            referencePanel
                                .frame(height: max(320, min(520, proxy.size.height * 0.52)))
                        }
                    }
                } else {
                    HStack(alignment: .top, spacing: 14) {
                        questionPanel(problem)
                            .frame(width: questionWidth, alignment: .top)
                            .layoutPriority(1)

                        referencePanel
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                            .layoutPriority(2)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                }
            }
            .frame(width: proxy.size.width, height: proxy.size.height, alignment: .topLeading)
        }
    }

    private func questionPanel(_ problem: Problem) -> some View {
        GlassPanel {
            VStack(alignment: .leading, spacing: 13) {
                HStack {
                    Text("\(problem.type.title) · №\(problem.remoteId)")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(tint(for: problem.type))
                        .clipShape(RoundedRectangle(cornerRadius: 7, style: .continuous))
                    Spacer()
                }

                if !problem.elements.isEmpty {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(problem.elements) { element in
                                ElementChoiceChip(element: element)
                            }
                        }
                    }
                }

                ScrollView {
                    VStack(alignment: .leading, spacing: 12) {
                        Text(problem.prompt)
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundStyle(.ink)
                            .lineSpacing(4)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .frame(minHeight: 150, maxHeight: 280)

                VStack(alignment: .leading, spacing: 9) {
                    TextField("Ответ", text: $answer)
                        .textFieldStyle(.roundedBorder)
                        .font(.system(size: 18, weight: .semibold, design: .rounded))
                        .onSubmit { check(problem) }

                    HStack {
                        Button("Проверить") { check(problem) }
                            .buttonStyle(PrimaryButtonStyle(tint: .greenAccent))
                        Button("Пропустить") { practice.skip() }
                            .buttonStyle(SecondaryButtonStyle())
                        Button(showSolution ? "Скрыть решение" : "Решение") {
                            withAnimation { showSolution.toggle() }
                        }
                        .buttonStyle(SecondaryButtonStyle())
                        Spacer()
                    }
                }

                if showSolution {
                    Text(problem.solution.isEmpty ? "Решение не найдено на странице задания." : problem.solution)
                        .font(.system(size: 14))
                        .foregroundStyle(.ink.opacity(0.86))
                        .padding(12)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color.softSurface)
                        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                        .transition(.opacity.combined(with: .move(edge: .top)))
                }
            }
        }
    }

    private var referencePanel: some View {
        GlassPanel {
            VStack(alignment: .leading, spacing: 12) {
                Picker("", selection: $selectedReferenceTable) {
                    ForEach(ReferenceTableKind.allCases) { kind in
                        Text(kind.rawValue).tag(kind)
                    }
                }
                .pickerStyle(.segmented)
                .frame(maxWidth: 380)

                OfficialReferenceTableView(kind: selectedReferenceTable)
            }
        }
    }

    private func check(_ problem: Problem) {
        let normalized = normalizeUserAnswer(answer)
        guard !normalized.isEmpty else { return }
        let correct = problem.answers.contains(normalized)
        auth.recordAttempt(problem: problem, answer: answer, correct: correct)
        result = correct
    }

    private func advanceAfterResult() {
        result = nil
        if practice.currentIndex < practice.activeQueue.count - 1 {
            practice.next()
        } else {
            resetProblemState()
        }
    }

    private func resetProblemState() {
        answer = ""
        showSolution = false
        result = nil
    }

    private func tint(for type: ProblemType) -> Color {
        switch type {
        case .first: return .cyanAccent
        case .second: return .greenAccent
        case .third: return .violetAccent
        }
    }
}

struct ElementChoiceChip: View {
    let element: ElementChoice

    var body: some View {
        Text("\(element.number). \(element.symbol)")
            .font(.system(size: 16, weight: .black, design: .rounded))
            .foregroundStyle(.ink)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(Color.softSurface)
            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .stroke(Color.ink.opacity(0.08), lineWidth: 1)
            )
    }
}

struct EmptyPracticeView: View {
    @EnvironmentObject private var auth: AuthManager
    @EnvironmentObject private var practice: PracticeStore

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HeaderBlock(title: "Тренировка", subtitle: "Сначала скачай задания или собери вариант из локальной базы")
            GlassPanel {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Нет активного варианта")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundStyle(.ink)
                    Text("В базе сейчас \(auth.currentProblems.count) заданий.")
                        .font(.system(size: 14))
                        .foregroundStyle(.muted)
                    Button("Начать из локальной базы") {
                        practice.startVariant(from: auth.currentProblems)
                    }
                    .buttonStyle(PrimaryButtonStyle(tint: .cyanAccent))
                    .disabled(auth.currentProblems.isEmpty)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            }
        }
    }
}

struct ResultPopup: View {
    let correct: Bool
    let onNext: () -> Void

    var body: some View {
        ZStack {
            Color.black.opacity(0.18)
                .ignoresSafeArea()
                .onTapGesture { onNext() }

            VStack(spacing: 12) {
                Text(correct ? "Правильно" : "Неверно")
                    .font(.system(size: 34, weight: .black, design: .rounded))
                    .foregroundStyle(.white)
                Text("Нажми на окно, чтобы идти дальше")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.9))
            }
            .padding(.horizontal, 44)
            .padding(.vertical, 30)
            .background(correct ? Color.greenAccent : Color.coralAccent)
            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
            .shadow(color: Color.black.opacity(0.2), radius: 26, x: 0, y: 14)
            .onTapGesture { onNext() }
        }
    }
}

struct OfficialReferenceTableView: View {
    let kind: ReferenceTableKind
    @State private var zoom: CGFloat = 1

    var body: some View {
        GeometryReader { proxy in
            if let image = loadImage(), image.size.width > 0, image.size.height > 0 {
                ZStack(alignment: .topTrailing) {
                    zoomableImage(image, in: proxy.size)
                    zoomControls
                        .padding(10)
                }
            } else {
                Text("Таблица не найдена в ресурсах приложения.")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(.coralAccent)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .frame(minHeight: 320)
        .onChange(of: kind) { _ in
            zoom = 1
        }
    }

    private var zoomControls: some View {
        HStack(spacing: 6) {
            Button {
                changeZoom(by: 0.86)
            } label: {
                Image(systemName: "minus.magnifyingglass")
                    .frame(width: 22, height: 22)
            }

            Text("\(Int(round(zoom * 100)))%")
                .font(.system(size: 12, weight: .bold, design: .rounded))
                .frame(minWidth: 44)

            Button {
                zoom = 1
            } label: {
                Image(systemName: "arrow.counterclockwise")
                    .frame(width: 22, height: 22)
            }

            Button {
                changeZoom(by: 1.16)
            } label: {
                Image(systemName: "plus.magnifyingglass")
                    .frame(width: 22, height: 22)
            }
        }
        .font(.system(size: 13, weight: .bold))
        .foregroundStyle(Color.black.opacity(0.82))
        .buttonStyle(.plain)
        .padding(.horizontal, 8)
        .padding(.vertical, 6)
        .background(.ultraThinMaterial)
        .background(Color.white.opacity(0.82))
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .stroke(Color.black.opacity(0.08), lineWidth: 1)
        )
    }

    private func zoomableImage(_ image: NSImage, in availableSize: CGSize) -> some View {
        let inset = 12.0
        let availableWidth = max(1, availableSize.width - inset * 2)
        let availableHeight = max(1, availableSize.height - inset * 2)
        let scale = min(availableWidth / image.size.width, availableHeight / image.size.height)
        let targetWidth = max(1, image.size.width * scale * zoom)
        let targetHeight = max(1, image.size.height * scale * zoom)
        let contentWidth = max(availableWidth, targetWidth)
        let contentHeight = max(availableHeight, targetHeight)

        return ZStack {
            Color.white

            ScrollView([.horizontal, .vertical]) {
                ZStack {
                    Color.clear
                        .frame(width: contentWidth, height: contentHeight)

                    Image(nsImage: image)
                        .resizable()
                        .interpolation(.high)
                        .frame(width: targetWidth, height: targetHeight)
                        .shadow(color: Color.black.opacity(0.08), radius: 8, x: 0, y: 4)
                }
                .frame(width: contentWidth, height: contentHeight)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            ReferenceScrollZoomOverlay(
                onScroll: { delta in
                    zoomFromScroll(delta)
                },
                onMagnify: { amount in
                    zoomFromMagnification(amount)
                }
            )
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .padding(inset)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 6, style: .continuous)
                .stroke(Color.blue.opacity(0.35), lineWidth: 1)
        )
    }

    private func zoomFromScroll(_ delta: CGFloat) {
        guard delta != 0 else { return }
        let clampedDelta = min(32, max(-32, delta))
        changeZoom(by: pow(1.012, clampedDelta))
    }

    private func zoomFromMagnification(_ amount: CGFloat) {
        guard amount != 0 else { return }
        changeZoom(by: 1 + amount)
    }

    private func changeZoom(by factor: CGFloat) {
        zoom = min(4, max(0.65, zoom * factor))
    }

    private func loadImage() -> NSImage? {
        if let appURL = Bundle.main.url(forResource: kind.imageName, withExtension: "png") {
            return NSImage(contentsOf: appURL)
        }

        let sourceURL = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
            .appendingPathComponent("Sources/ChemEGETrainer/Resources")
            .appendingPathComponent("\(kind.imageName).png")
        guard FileManager.default.fileExists(atPath: sourceURL.path) else {
            return nil
        }
        return NSImage(contentsOf: sourceURL)
    }
}

private struct ReferenceScrollZoomOverlay: NSViewRepresentable {
    var onScroll: (CGFloat) -> Void
    var onMagnify: (CGFloat) -> Void

    func makeNSView(context: Context) -> ZoomEventView {
        let view = ZoomEventView()
        view.onScroll = onScroll
        view.onMagnify = onMagnify
        return view
    }

    func updateNSView(_ nsView: ZoomEventView, context: Context) {
        nsView.onScroll = onScroll
        nsView.onMagnify = onMagnify
    }
}

private final class ZoomEventView: NSView {
    var onScroll: ((CGFloat) -> Void)?
    var onMagnify: ((CGFloat) -> Void)?

    override var acceptsFirstResponder: Bool { true }

    override func scrollWheel(with event: NSEvent) {
        let delta = event.scrollingDeltaY != 0 ? event.scrollingDeltaY : -event.scrollingDeltaX
        onScroll?(delta)
    }

    override func magnify(with event: NSEvent) {
        onMagnify?(event.magnification)
    }
}
