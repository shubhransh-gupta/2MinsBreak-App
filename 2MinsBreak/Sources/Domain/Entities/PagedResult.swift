import Foundation

struct PagedResult<Value: Sendable>: Sendable {
    let values: [Value]
    let nextToken: String?

    var hasMore: Bool {
        nextToken != nil
    }
}
