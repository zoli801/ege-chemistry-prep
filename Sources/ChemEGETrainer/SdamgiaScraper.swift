import Foundation

enum ScraperError: LocalizedError {
    case noProblemsFound
    case invalidResponse(URL)
    case cannotParse(Int)

    var errorDescription: String? {
        switch self {
        case .noProblemsFound:
            return "Не удалось найти задания на Решу ЕГЭ."
        case .invalidResponse(let url):
            return "Сайт не отдал страницу: \(url.absoluteString)"
        case .cannotParse(let id):
            return "Не удалось разобрать задание №\(id)."
        }
    }
}

final class SdamgiaScraper {
    typealias ProgressHandler = (Double, String) -> Void

    private let baseURL = URL(string: "https://chem-ege.sdamgia.ru")!
    private let themeIds: [ProblemType: [Int]] = [
        .first: [150, 179],
        .second: [171, 158, 151],
        .third: [188, 187, 152]
    ]

    private let session: URLSession

    init() {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.timeoutIntervalForRequest = 30
        configuration.httpAdditionalHeaders = [
            "User-Agent": "ChemEGETrainer/0.1 macOS SwiftUI"
        ]
        session = URLSession(configuration: configuration)
    }

    func fetchProblems(request: DownloadRequest, progress: @escaping ProgressHandler) async throws -> [Problem] {
        var selected: [(id: Int, type: ProblemType, themeId: Int)] = []

        for type in ProblemType.allCases {
            let desired = request.count(for: type)
            guard desired > 0 else { continue }

            progress(0.02, "Ищу задания: \(type.title)")
            let ids = try await collectIds(type: type, limit: desired)
            selected.append(contentsOf: ids)
        }

        guard !selected.isEmpty else { throw ScraperError.noProblemsFound }

        let total = Double(selected.count)
        var problems: [Problem] = []

        for (index, item) in selected.enumerated() {
            let fraction = Double(index) / total
            progress(0.08 + fraction * 0.88, "Скачиваю №\(item.id) (\(index + 1)/\(selected.count))")
            if let problem = try? await fetchProblem(id: item.id, fallbackType: item.type, themeId: item.themeId) {
                problems.append(problem)
            }
            try? await Task.sleep(nanoseconds: 70_000_000)
        }

        progress(1, "Готово: \(problems.count) заданий")
        if problems.isEmpty { throw ScraperError.noProblemsFound }
        return problems
    }

    private func collectIds(type: ProblemType, limit: Int) async throws -> [(id: Int, type: ProblemType, themeId: Int)] {
        var result: [(id: Int, type: ProblemType, themeId: Int)] = []
        var seen = Set<Int>()

        for themeId in themeIds[type, default: []] {
            let url = baseURL.appendingPathComponent("test")
                .appending(queryItems: [
                    URLQueryItem(name: "theme", value: "\(themeId)"),
                    URLQueryItem(name: "ttest", value: "true")
                ])
            let html = try await fetchString(url)
            let ids = matches(in: html, pattern: #"/problem\?id=([0-9]+)"#)
                .compactMap { Int($0[1]) }

            for id in ids where !seen.contains(id) {
                result.append((id, type, themeId))
                seen.insert(id)
                if result.count >= limit { return result.shuffled() }
            }
        }

        return result.shuffled()
    }

    private func fetchProblem(id: Int, fallbackType: ProblemType, themeId: Int) async throws -> Problem {
        let url = baseURL.appendingPathComponent("problem")
            .appending(queryItems: [URLQueryItem(name: "id", value: "\(id)")])
        let html = try await fetchString(url)

        let parsedType = parseType(html) ?? fallbackType
        let introHTML = parseIntroHTML(html, id: id)
        let elementsFromIntro = parseElements(introHTML)
        let elements = elementsFromIntro.isEmpty ? parseElements(html) : elementsFromIntro
        let prompt = parseBody(html)
        let solution = parseSolution(html, id: id)
        let answers = parseAnswers(html)

        guard !prompt.isEmpty, !answers.isEmpty else {
            throw ScraperError.cannotParse(id)
        }

        return Problem(
            remoteId: id,
            type: parsedType,
            themeId: themeId,
            sourceURL: url,
            intro: "",
            elements: elements,
            prompt: prompt,
            solution: solution,
            answers: answers,
            downloadedAt: Date()
        )
    }

    private func fetchString(_ url: URL) async throws -> String {
        let (data, response) = try await session.data(from: url)
        guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else {
            throw ScraperError.invalidResponse(url)
        }
        return String(decoding: data, as: UTF8.self)
    }

    private func parseType(_ html: String) -> ProblemType? {
        guard let match = matches(in: html, pattern: #"Тип\s*([123])(?:&nbsp;|\s)*№"#).first,
              let raw = Int(match[1])
        else { return nil }
        return ProblemType(rawValue: raw)
    }

    private func parseIntroHTML(_ html: String, id: Int) -> String {
        let textPattern = #"<div id="text\#(id)"#
        guard let start = html.range(of: textPattern, options: .regularExpression),
              let bodyStart = html[start.lowerBound...].range(of: #"<div[^>]+id="body[0-9]+""#, options: .regularExpression)
        else { return "" }

        return String(html[start.lowerBound..<bodyStart.lowerBound])
    }

    private func parseElements(_ html: String) -> [ElementChoice] {
        let symbols = matches(in: html, pattern: #"alt=["'][^"']*ChemForm\s*([A-Za-z]{1,3})\.?[^"']*["']"#)
            .map { $0[1] }
        return symbols.prefix(5).enumerated().map { index, symbol in
            ElementChoice(number: index + 1, symbol: symbol)
        }
    }

    private func parseBody(_ html: String) -> String {
        guard let match = matches(
            in: html,
            pattern: #"<div align="justify"[^>]*id="body[0-9]+"[^>]*class="pbody">(.*?)</div>"#,
            dotMatchesLineSeparators: true
        ).first else {
            return ""
        }
        return htmlToText(match[1])
    }

    private func parseSolution(_ html: String, id: Int) -> String {
        let pattern = #"<div align="justify"[^>]*id="sol\#(id)"[^>]*class="solution"[^>]*>(.*?)</div><div class="answer""#
        guard let match = matches(in: html, pattern: pattern, dotMatchesLineSeparators: true).first else {
            return ""
        }
        return htmlToText(match[1])
    }

    private func parseAnswers(_ html: String) -> [String] {
        guard let match = matches(
            in: html,
            pattern: #"<div class="answer"[^>]*>.*?Ответ:\s*([^<]+)"#,
            dotMatchesLineSeparators: true
        ).first else {
            return []
        }

        return match[1]
            .components(separatedBy: "|")
            .map(normalizeAnswer)
            .filter { !$0.isEmpty }
    }

    private func htmlToText(_ html: String) -> String {
        var text = html
        text = text.replacingOccurrences(
            of: #"<img[^>]+alt="\\ChemForm([A-Za-z]{1,3})\.?"[^>]*>"#,
            with: "$1",
            options: .regularExpression
        )
        text = text.replacingOccurrences(of: #"<br\s*/?>"#, with: "\n", options: .regularExpression)
        text = text.replacingOccurrences(of: "</p>", with: "\n")
        text = text.replacingOccurrences(of: "<p", with: "\n<p")
        text = text.replacingOccurrences(of: #"<[^>]+>"#, with: " ", options: .regularExpression)
        text = decodeHTMLEntities(text)
        text = text.replacingOccurrences(of: "\u{00AD}", with: "")
        text = text.replacingOccurrences(of: "\u{202F}", with: " ")
        text = text.replacingOccurrences(of: #"[ \t]{2,}"#, with: " ", options: .regularExpression)
        text = text.replacingOccurrences(of: #"\n[ \t]+"#, with: "\n", options: .regularExpression)
        text = text.replacingOccurrences(of: #"\n{3,}"#, with: "\n\n", options: .regularExpression)
        return text.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private func decodeHTMLEntities(_ value: String) -> String {
        var result = value
        let named: [String: String] = [
            "&nbsp;": " ",
            "&#8239;": " ",
            "&shy;": "",
            "&mdash;": "-",
            "&ndash;": "-",
            "&minus;": "-",
            "&quot;": "\"",
            "&laquo;": "\"",
            "&raquo;": "\"",
            "&amp;": "&",
            "&lt;": "<",
            "&gt;": ">"
        ]
        for (entity, replacement) in named {
            result = result.replacingOccurrences(of: entity, with: replacement)
        }

        let regex = try? NSRegularExpression(pattern: #"&#(x?[0-9A-Fa-f]+);"#)
        let matches = regex?.matches(in: result, range: NSRange(result.startIndex..., in: result)) ?? []
        for match in matches.reversed() {
            guard let range = Range(match.range(at: 1), in: result),
                  let fullRange = Range(match.range(at: 0), in: result)
            else { continue }

            let raw = String(result[range])
            let number: UInt32?
            if raw.lowercased().hasPrefix("x") {
                number = UInt32(raw.dropFirst(), radix: 16)
            } else {
                number = UInt32(raw, radix: 10)
            }

            if let number, let scalar = UnicodeScalar(number) {
                result.replaceSubrange(fullRange, with: String(scalar))
            }
        }
        return result
    }

    private func normalizeAnswer(_ answer: String) -> String {
        answer
            .lowercased()
            .replacingOccurrences(of: #"[\s,.;:-]+"#, with: "", options: .regularExpression)
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private func matches(in text: String, pattern: String, dotMatchesLineSeparators: Bool = false) -> [[String]] {
        var options: NSRegularExpression.Options = []
        if dotMatchesLineSeparators { options.insert(.dotMatchesLineSeparators) }

        guard let regex = try? NSRegularExpression(pattern: pattern, options: options) else { return [] }
        let nsRange = NSRange(text.startIndex..<text.endIndex, in: text)
        return regex.matches(in: text, range: nsRange).map { match in
            (0..<match.numberOfRanges).map { index in
                guard let range = Range(match.range(at: index), in: text) else { return "" }
                return String(text[range])
            }
        }
    }
}

extension URL {
    func appending(queryItems: [URLQueryItem]) -> URL {
        var components = URLComponents(url: self, resolvingAgainstBaseURL: false)!
        components.queryItems = (components.queryItems ?? []) + queryItems
        return components.url!
    }
}

func normalizeUserAnswer(_ answer: String) -> String {
    answer
        .lowercased()
        .replacingOccurrences(of: #"[\s,.;:-]+"#, with: "", options: .regularExpression)
        .trimmingCharacters(in: .whitespacesAndNewlines)
}
