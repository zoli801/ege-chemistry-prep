import AppKit
import Combine
import Foundation

@MainActor
final class AuthManager: ObservableObject {
    @Published private(set) var data: AppData = .empty
    @Published var errorMessage: String?

    var activeUser: UserProfile? {
        guard let id = data.activeUserId else { return nil }
        return data.users.first(where: { $0.id == id })
    }

    var currentProblems: [Problem] {
        data.problems
    }

    var currentAttempts: [Attempt] {
        guard let id = data.activeUserId else { return [] }
        return data.attemptsByUser[id, default: []]
    }

    func load() {
        do {
            data = try SecureStore.shared.load()
        } catch {
            data = .empty
            errorMessage = error.localizedDescription
        }
    }

    func register(email: String, nickname: String, password: String) -> Bool {
        let normalizedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let cleanNickname = nickname.trimmingCharacters(in: .whitespacesAndNewlines)

        guard normalizedEmail.contains("@"), normalizedEmail.contains(".") else {
            errorMessage = "Проверь почту: нужен нормальный email."
            return false
        }
        guard !cleanNickname.isEmpty else {
            errorMessage = "Ник не должен быть пустым."
            return false
        }
        if let passwordError = PasswordHasher.validateStrength(password) {
            errorMessage = passwordError
            return false
        }
        guard !data.users.contains(where: { $0.email.lowercased() == normalizedEmail }) else {
            errorMessage = "Такой email уже зарегистрирован."
            return false
        }

        let salt = PasswordHasher.randomSalt()
        let user = UserProfile(
            id: UUID(),
            email: normalizedEmail,
            nickname: cleanNickname,
            passwordSalt: salt,
            passwordHash: PasswordHasher.hash(password: password, salt: salt),
            description: "",
            avatarData: nil,
            createdAt: Date(),
            lastLoginAt: Date()
        )

        data.users.append(user)
        data.activeUserId = user.id
        persist()
        return true
    }

    func login(email: String, password: String) -> Bool {
        let normalizedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard let index = data.users.firstIndex(where: { $0.email.lowercased() == normalizedEmail }) else {
            errorMessage = "Пользователь не найден."
            return false
        }

        let user = data.users[index]
        guard PasswordHasher.verify(password: password, salt: user.passwordSalt, expectedHash: user.passwordHash) else {
            errorMessage = "Неверный пароль."
            return false
        }

        data.users[index].lastLoginAt = Date()
        data.activeUserId = user.id
        persist()
        return true
    }

    func logout() {
        data.activeUserId = nil
        persist()
    }

    func updateProfile(nickname: String, description: String, avatarData: Data?) {
        guard let id = data.activeUserId,
              let index = data.users.firstIndex(where: { $0.id == id })
        else { return }

        let cleanDescription = String(description.prefix(101))
        let cleanNickname = nickname.trimmingCharacters(in: .whitespacesAndNewlines)
        if !cleanNickname.isEmpty {
            data.users[index].nickname = cleanNickname
        }
        data.users[index].description = cleanDescription
        if let avatarData {
            data.users[index].avatarData = avatarData
        }
        persist()
    }

    func saveProblems(_ problems: [Problem]) {
        var existing = data.problems
        var seen = Set(existing.map(\.remoteId))
        for problem in problems where !seen.contains(problem.remoteId) {
            existing.append(problem)
            seen.insert(problem.remoteId)
        }
        data.problems = existing.sorted { $0.downloadedAt > $1.downloadedAt }
        persist()
    }

    func recordAttempt(problem: Problem, answer: String, correct: Bool) {
        guard let id = data.activeUserId else { return }
        let attempt = Attempt(
            id: UUID(),
            problemId: problem.remoteId,
            type: problem.type,
            answer: answer,
            correct: correct,
            date: Date()
        )
        data.attemptsByUser[id, default: []].append(attempt)
        persist()
    }

    func stats() -> UserStats {
        let attempts = currentAttempts
        let byType = Dictionary(grouping: attempts, by: \.type)
            .mapValues(\.count)

        let calendar = Calendar.current
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ru_RU")
        formatter.dateFormat = "dd.MM"

        let dailyGroups = Dictionary(grouping: attempts) { attempt in
            calendar.startOfDay(for: attempt.date)
        }

        let daily = dailyGroups.keys.sorted().map { day in
            let values = dailyGroups[day, default: []]
            return DailyStat(
                dayKey: formatter.string(from: day),
                solved: values.count,
                correct: values.filter(\.correct).count
            )
        }

        let correct = attempts.filter(\.correct).count
        return UserStats(
            total: attempts.count,
            correct: correct,
            wrong: attempts.count - correct,
            byType: byType,
            daily: daily
        )
    }

    private func persist() {
        do {
            try SecureStore.shared.save(data)
            errorMessage = nil
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

enum DownloadState: Equatable {
    case idle
    case loading(progress: Double, message: String)
    case finished(count: Int)
    case failed(String)
}

@MainActor
final class PracticeStore: ObservableObject {
    @Published var downloadState: DownloadState = .idle
    @Published var activeQueue: [Problem] = []
    @Published var currentIndex: Int = 0

    private let scraper = SdamgiaScraper()

    var currentProblem: Problem? {
        guard activeQueue.indices.contains(currentIndex) else { return nil }
        return activeQueue[currentIndex]
    }

    func attach(auth: AuthManager) {
        if activeQueue.isEmpty {
            activeQueue = auth.currentProblems
        }
    }

    func startVariant(from problems: [Problem]) {
        activeQueue = problems.shuffled()
        currentIndex = 0
    }

    func next() {
        guard !activeQueue.isEmpty else { return }
        currentIndex = min(currentIndex + 1, activeQueue.count - 1)
    }

    func skip() {
        next()
    }

    func download(request: DownloadRequest, auth: AuthManager) {
        downloadState = .loading(progress: 0, message: "Готовлю загрузку...")

        Task {
            do {
                let problems = try await scraper.fetchProblems(request: request) { [weak self] progress, message in
                    Task { @MainActor in
                        self?.downloadState = .loading(progress: progress, message: message)
                    }
                }
                auth.saveProblems(problems)
                activeQueue = problems.shuffled()
                currentIndex = 0
                downloadState = .finished(count: problems.count)
            } catch {
                downloadState = .failed(error.localizedDescription)
            }
        }
    }
}
