// A provider receives a HelpRequest and returns text. 3a has only the stand-in: no network, no key.
import Foundation

protocol AnswerProvider { func answer(_ r: HelpRequest) async throws -> String }

struct StandInProvider: AnswerProvider {
    func answer(_ r: HelpRequest) async throws -> String {
        try await Task.sleep(nanoseconds: 700_000_000)
        var s = "Stand-in answer. No AI was called and nothing left this Mac. The provider received your question (\(r.question.count) characters) and the passage (\(r.passage.count) characters)"
        if let sur = r.surrounding { s += " and its surrounding text (\(sur.count) characters)" }
        return s + "."
    }
}
