import Foundation

// MARK: - Post Models

struct Post: Codable, Identifiable {
    let id: Int
    let title: String
    let body: String
    let tags: [String]
    let reactions: PostReactions
    let views: Int
    let userId: Int
}

struct PostReactions: Codable {
    let likes: Int
    let dislikes: Int
}

struct PostsResponse: Codable {
    let posts: [Post]
    let total: Int
    let skip: Int
    let limit: Int
}

// MARK: - Network State

enum NetworkState: Equatable {
    case idle
    case loading
    case success
    case error(String)

    static func == (lhs: NetworkState, rhs: NetworkState) -> Bool {
        switch (lhs, rhs) {
        case (.idle, .idle),
             (.loading, .loading),
             (.success, .success):
            return true
        case (.error(let lhsMessage), .error(let rhsMessage)):
            return lhsMessage == rhsMessage
        default:
            return false
        }
    }
}

// MARK: - Pagination State

struct PaginationState {
    var currentPage: Int = 0
    var hasMorePages: Bool = true
    var isLoadingMore: Bool = false
    var totalItems: Int = 0

    mutating func reset() {
        currentPage = 0
        hasMorePages = true
        isLoadingMore = false
        totalItems = 0
    }

    mutating func updateForResponse(skip: Int, limit: Int, total: Int, itemsReceived: Int) {
        totalItems = total

        guard limit > 0 else {
            currentPage = 0
            hasMorePages = false
            isLoadingMore = false
            return
        }

        currentPage = skip / limit
        hasMorePages = (skip + itemsReceived) < total
        isLoadingMore = false
    }
}
