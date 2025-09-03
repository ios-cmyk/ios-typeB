import Foundation

enum EndPoints {
    static let baseURL = AppConfiguration.shared.baseURL
    static let showApiLogs = AppConfiguration.shared.showApiLogs
       
    // Auth endpoints
    static let loginEndpoint = Endpoint<LoginDTO>(
        url: "/auth/login",
        method: .POST,
        isProtected: false
    )
    
    static let getCurrentUserEndpoint = Endpoint<EmptyDTO>(
        url: "/auth/me",
        method: .GET,
        isProtected: true
    )
    
    // Posts endpoints
    static let getPostsEndpoint = Endpoint<EmptyDTO>(
        url: "/posts",
        method: .GET,
        isProtected: false
    )
    
    static let getSinglePostEndpoint = Endpoint<EmptyDTO>(
        url: "/posts/1",
        method: .GET,
        isProtected: false
    )
    
    static let searchPostsEndpoint = Endpoint<EmptyDTO>(
        url: "/posts/search",
        method: .GET,
        isProtected: false
    )
    
    // Users endpoints
    static let getUsersEndpoint = Endpoint<EmptyDTO>(
        url: "/users",
        method: .GET,
        isProtected: false
    )
    
    static let getSingleUserEndpoint = Endpoint<EmptyDTO>(
        url: "/users/1",
        method: .GET,
        isProtected: false
    )
}

// MARK: - DTOs


struct EmptyDTO: DTO {
    func toMap() -> [String: Any] {
        return [:]
    }
}

extension EndPoints {
    // Posts with pagination
    static func getPostsWithPagination(limit: Int = AppConfiguration.shared.paginationLimit, skip: Int = 0) -> Endpoint<EmptyDTO> {
        let endpoint = getPostsEndpoint
        let params = [
            QParam(key: "limit", value: String(limit)),
            QParam(key: "skip", value: String(skip))
        ]
        endpoint.setParams(params)
        return endpoint
    }
    
    // Search posts with pagination
    static func searchPosts(query: String, limit: Int = AppConfiguration.shared.paginationLimit, skip: Int = 0) -> Endpoint<EmptyDTO> {
        let endpoint = searchPostsEndpoint
        let params = [
            QParam(key: "q", value: query),
            QParam(key: "limit", value: String(limit)),
            QParam(key: "skip", value: String(skip))
        ]
        endpoint.setParams(params)
        return endpoint
    }
    
    // Get specific post by ID
    static func getPost(id: Int) -> Endpoint<EmptyDTO> {
        return Endpoint<EmptyDTO>(
            url: "/posts/\(id)",
            method: .GET,
            isProtected: false
        )
    }
    
    // Get specific user by ID
    static func getUser(id: Int) -> Endpoint<EmptyDTO> {
        return Endpoint<EmptyDTO>(
            url: "/users/\(id)",
            method: .GET,
            isProtected: false
        )
    }
}
