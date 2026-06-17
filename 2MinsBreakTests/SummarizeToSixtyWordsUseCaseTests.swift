import Testing
@testable import _MinsBreak

struct SummarizeToSixtyWordsUseCaseTests {
    private let useCase = SummarizeToSixtyWordsUseCase()

    @Test func returnsShortTextUnchanged() {
        let text = "Markets rose on strong earnings."
        #expect(useCase.execute(text: text) == text)
    }

    @Test func truncatesBeyondSixtyWords() {
        let words = (1 ... 80).map { "word\($0)" }.joined(separator: " ")
        let result = useCase.execute(text: words)
        let resultWords = result.replacingOccurrences(of: "...", with: "").split(separator: " ")
        #expect(resultWords.count == 60)
        #expect(result.hasSuffix("..."))
    }
}
