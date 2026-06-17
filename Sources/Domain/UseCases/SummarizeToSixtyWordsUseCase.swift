import Foundation

struct SummarizeToSixtyWordsUseCase: Sendable {
    private let wordLimit = 60

    func execute(text: String) -> String {
        let cleaned = text
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "\\s+", with: " ", options: .regularExpression)

        guard !cleaned.isEmpty else { return "" }

        let words = cleaned.split(separator: " ", omittingEmptySubsequences: true)
        guard words.count > wordLimit else { return cleaned }

        return words.prefix(wordLimit).joined(separator: " ") + "..."
    }
}
