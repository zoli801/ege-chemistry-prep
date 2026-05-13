import Foundation

enum ProblemType: Int, Codable, CaseIterable, Identifiable, Hashable {
    case first = 1
    case second = 2
    case third = 3

    var id: Int { rawValue }

    var title: String {
        switch self {
        case .first: return "Тип 1"
        case .second: return "Тип 2"
        case .third: return "Тип 3"
        }
    }

    var subtitle: String {
        switch self {
        case .first: return "Электронная конфигурация"
        case .second: return "Свойства элементов"
        case .third: return "ЭО, степень окисления, валентность"
        }
    }
}

struct ElementChoice: Codable, Hashable, Identifiable {
    var id: Int { number }
    let number: Int
    let symbol: String
}

struct Problem: Codable, Identifiable, Hashable {
    var id: Int { remoteId }
    let remoteId: Int
    let type: ProblemType
    let themeId: Int
    let sourceURL: URL
    let intro: String
    let elements: [ElementChoice]
    let prompt: String
    let solution: String
    let answers: [String]
    let downloadedAt: Date
}

struct Attempt: Codable, Identifiable, Hashable {
    let id: UUID
    let problemId: Int
    let type: ProblemType
    let answer: String
    let correct: Bool
    let date: Date
}

struct UserProfile: Codable, Identifiable, Hashable {
    let id: UUID
    var email: String
    var nickname: String
    var passwordSalt: Data
    var passwordHash: Data
    var description: String
    var avatarData: Data?
    var createdAt: Date
    var lastLoginAt: Date
}

struct AppData: Codable {
    var users: [UserProfile] = []
    var activeUserId: UUID?
    var problems: [Problem] = []
    var attemptsByUser: [UUID: [Attempt]] = [:]

    static let empty = AppData()

    private enum CodingKeys: String, CodingKey {
        case users
        case activeUserId
        case problems
        case problemsByUser
        case attemptsByUser
    }

    init(
        users: [UserProfile] = [],
        activeUserId: UUID? = nil,
        problems: [Problem] = [],
        attemptsByUser: [UUID: [Attempt]] = [:]
    ) {
        self.users = users
        self.activeUserId = activeUserId
        self.problems = problems
        self.attemptsByUser = attemptsByUser
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        users = try container.decodeIfPresent([UserProfile].self, forKey: .users) ?? []
        activeUserId = try container.decodeIfPresent(UUID.self, forKey: .activeUserId)
        attemptsByUser = try container.decodeIfPresent([UUID: [Attempt]].self, forKey: .attemptsByUser) ?? [:]

        if let sharedProblems = try container.decodeIfPresent([Problem].self, forKey: .problems) {
            problems = sharedProblems
        } else {
            let oldProblemsByUser = try container.decodeIfPresent([UUID: [Problem]].self, forKey: .problemsByUser) ?? [:]
            var seen = Set<Int>()
            problems = oldProblemsByUser.values
                .flatMap { $0 }
                .filter { problem in
                    if seen.contains(problem.remoteId) { return false }
                    seen.insert(problem.remoteId)
                    return true
                }
        }
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(users, forKey: .users)
        try container.encodeIfPresent(activeUserId, forKey: .activeUserId)
        try container.encode(problems, forKey: .problems)
        try container.encode(attemptsByUser, forKey: .attemptsByUser)
    }
}

struct DownloadRequest: Codable, Equatable {
    var type1: Int = 20
    var type2: Int = 20
    var type3: Int = 20

    func count(for type: ProblemType) -> Int {
        switch type {
        case .first: return type1
        case .second: return type2
        case .third: return type3
        }
    }

    var total: Int { type1 + type2 + type3 }
}

struct DailyStat: Identifiable, Hashable {
    var id: String { dayKey }
    let dayKey: String
    let solved: Int
    let correct: Int
}

struct UserStats {
    let total: Int
    let correct: Int
    let wrong: Int
    let byType: [ProblemType: Int]
    let daily: [DailyStat]
}
