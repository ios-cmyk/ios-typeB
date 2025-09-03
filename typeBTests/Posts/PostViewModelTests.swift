@testable import typeB
import XCTest

@MainActor
final class PostViewModelTests: XCTestCase {
    private var sut: PostViewModel!
    private var mockRepository: MockPostRepository!
    
    override func setUp() {
        super.setUp()
        mockRepository = MockPostRepository()
        sut = PostViewModel(repository: mockRepository)
    }
    
    override func tearDown() {
        sut = nil
        mockRepository = nil
        super.tearDown()
    }
    
    // MARK: - Initial State Tests
    
    func test_initialState_hasCorrectDefaults() {
        // Then
        XCTAssertEqual(sut.posts.count, 0)
        XCTAssertEqual(sut.networkState, .idle)
        XCTAssertEqual(sut.searchText, "")
        XCTAssertFalse(sut.isRefreshing)
        XCTAssertEqual(sut.paginationState.currentPage, 0)
        XCTAssertTrue(sut.paginationState.hasMorePages)
        XCTAssertFalse(sut.paginationState.isLoadingMore)
        XCTAssertEqual(sut.paginationState.totalItems, 0)
    }
    
    // MARK: - Load Posts Tests
    
    func test_loadPosts_withSuccess_updatesStateCorrectly() async {
        // Given
        let mockPosts = createMockPosts(count: 5)
        let mockResponse = PostsResponse(posts: mockPosts, total: 20, skip: 0, limit: 10)
        mockRepository.mockPostsResponse = mockResponse
        
        // When
        await sut.loadPosts()
        
        // Then
        XCTAssertEqual(sut.posts.count, 5)
        XCTAssertEqual(sut.networkState, .success)
        XCTAssertEqual(sut.paginationState.currentPage, 0)
        XCTAssertEqual(sut.paginationState.totalItems, 20)
        XCTAssertTrue(sut.paginationState.hasMorePages)
        XCTAssertFalse(sut.paginationState.isLoadingMore)
    }
    
    func test_loadPosts_withApiError_setsErrorState() async {
        // Given
        mockRepository.mockFetchPostsError = ApiError(message: "Network error")
        
        // When
        await sut.loadPosts()
        
        // Then
        XCTAssertEqual(sut.posts.count, 0)
        XCTAssertEqual(sut.networkState, .error("Network error"))
        XCTAssertEqual(sut.paginationState.currentPage, 0)
        XCTAssertEqual(sut.paginationState.totalItems, 0)
    }
    
    func test_loadPosts_withUnknownError_setsGenericErrorState() async {
        // Given
        mockRepository.mockFetchPostsError = NSError(domain: "TestError", code: -1, userInfo: nil)
        
        // When
        await sut.loadPosts()
        
        // Then
        XCTAssertEqual(sut.networkState, .error("Failed to load posts"))
        XCTAssertEqual(sut.posts.count, 0)
    }
    
    func test_loadPosts_setsLoadingStateDuringExecution() async {
        // Given
        mockRepository.shouldDelay = true
        let mockResponse = PostsResponse(posts: [], total: 0, skip: 0, limit: 10)
        mockRepository.mockPostsResponse = mockResponse
        
        // When
        Task {
            await sut.loadPosts()
        }
        
        try? await Task.sleep(nanoseconds: 10_000_000) // 0.01 seconds
        XCTAssertEqual(sut.networkState, .loading)
        
        try? await Task.sleep(nanoseconds: 600_000_000) // 0.6 seconds
        XCTAssertEqual(sut.networkState, .success)
    }
    
    func test_loadPosts_resetsStateOnNewLoad() async {
        // Given
        sut.posts = createMockPosts(count: 3)
        sut.paginationState.currentPage = 2
        sut.paginationState.totalItems = 50
        
        let mockResponse = PostsResponse(posts: createMockPosts(count: 2), total: 10, skip: 0, limit: 10)
        mockRepository.mockPostsResponse = mockResponse
        
        // When
        await sut.loadPosts()
        
        // Then
        XCTAssertEqual(sut.posts.count, 2)
        XCTAssertEqual(sut.paginationState.currentPage, 0)
        XCTAssertEqual(sut.paginationState.totalItems, 10)
    }
    
    // MARK: - Load More Posts Tests
    
    func test_loadMorePosts_withSuccess_appendsPostsCorrectly() async {
        // Given - Initial state with posts
        let initialPosts = createMockPosts(count: 5, startId: 1)
        let initialResponse = PostsResponse(posts: initialPosts, total: 20, skip: 0, limit: 10)
        mockRepository.mockPostsResponse = initialResponse
        await sut.loadPosts()
        
        // Set up second page
        let morePosts = createMockPosts(count: 5, startId: 6)
        let moreResponse = PostsResponse(posts: morePosts, total: 20, skip: 10, limit: 10)
        mockRepository.mockPostsResponse = moreResponse
        
        // When
        await sut.loadMorePosts()
        
        // Then
        XCTAssertEqual(sut.posts.count, 10)
        XCTAssertEqual(sut.posts[0].id, 1) // First post from initial load
        XCTAssertEqual(sut.posts[5].id, 6) // First post from load more
        XCTAssertEqual(sut.paginationState.currentPage, 1)
        XCTAssertTrue(sut.paginationState.hasMorePages)
    }
    
    func test_loadMorePosts_whenNoMorePages_doesNotMakeRequest() async {
        // Given - State with no more pages
        sut.paginationState.hasMorePages = false
        
        // When
        await sut.loadMorePosts()
        
        // Then
        XCTAssertEqual(mockRepository.fetchPostsCallCount, 0)
    }
    
    func test_loadMorePosts_whenAlreadyLoadingMore_doesNotMakeRequest() async {
        // Given - Already loading more
        sut.paginationState.isLoadingMore = true
        
        // When
        await sut.loadMorePosts()
        
        // Then
        XCTAssertEqual(mockRepository.fetchPostsCallCount, 0)
    }
    
    func test_loadMorePosts_withError_setsErrorStateAndResetsLoadingMore() async {
        // Given - Initial successful load
        let initialPosts = createMockPosts(count: 5)
        let initialResponse = PostsResponse(posts: initialPosts, total: 20, skip: 0, limit: 10)
        mockRepository.mockPostsResponse = initialResponse
        await sut.loadPosts()
        
        mockRepository.mockFetchPostsError = ApiError(message: "Load more failed")
        
        // When
        await sut.loadMorePosts()
        
        // Then
        XCTAssertEqual(sut.networkState, .error("Load more failed"))
        XCTAssertFalse(sut.paginationState.isLoadingMore)
        XCTAssertEqual(sut.posts.count, 5)
    }
    
    // MARK: - Refresh Posts Tests
    
    func test_refreshPosts_setsRefreshingStateCorrectly() async {
        // Given
        mockRepository.shouldDelay = true // Force delay
        let mockResponse = PostsResponse(posts: createMockPosts(count: 3), total: 10, skip: 0, limit: 10)
        mockRepository.mockPostsResponse = mockResponse
        
        // When
        let refreshTask = Task {
            await sut.refreshPosts()
        }
        
        try? await Task.sleep(nanoseconds: 50_000_000) // 0.05 seconds
        XCTAssertTrue(sut.isRefreshing)
        
        // Wait for completion
        await refreshTask.value
        XCTAssertFalse(sut.isRefreshing)
        XCTAssertEqual(sut.posts.count, 3)
    }
    
    // MARK: - Search Tests
    
    func test_searchText_triggersSearch() async {
        // Given
        let searchResults = createMockPosts(count: 2)
        let searchResponse = PostsResponse(posts: searchResults, total: 2, skip: 0, limit: 10)
        mockRepository.mockSearchResponse = searchResponse
        
        // When
        sut.searchText = "test query"
        
        try? await Task.sleep(nanoseconds: 500_000_000) // 0.5 seconds
        
        // Then - Wait for search to complete
        let expectation = XCTestExpectation(description: "Search completed")
        
        // Check periodically for completion
        Task {
            for _ in 0..<10 {
                if sut.posts.count == 2 {
                    expectation.fulfill()
                    break
                }
                try? await Task.sleep(nanoseconds: 100_000_000)
            }
        }
        
        await fulfillment(of: [expectation], timeout: 2.0)
        
        XCTAssertEqual(sut.posts.count, 2)
        XCTAssertEqual(mockRepository.searchPostsCallCount, 1)
    }
    
    func test_searchText_withEmptyQuery_loadsAllPosts() async {
        // Given
        let allPosts = createMockPosts(count: 10)
        let allPostsResponse = PostsResponse(posts: allPosts, total: 50, skip: 0, limit: 10)
        mockRepository.mockPostsResponse = allPostsResponse
        
        // When
        sut.searchText = ""
        
        try? await Task.sleep(nanoseconds: 500_000_000) // Wait for debounce
        
        // Then - Wait for load to complete
        let expectation = XCTestExpectation(description: "Load posts completed")
        
        Task {
            for _ in 0..<10 {
                if sut.posts.count == 10 {
                    expectation.fulfill()
                    break
                }
                try? await Task.sleep(nanoseconds: 100_000_000)
            }
        }
        
        await fulfillment(of: [expectation], timeout: 2.0)
    }
    
    func test_clearSearch_resetsSearchTextAndLoadsPosts() async {
        // Given
        sut.searchText = "search query"
        let allPosts = createMockPosts(count: 5)
        let allPostsResponse = PostsResponse(posts: allPosts, total: 20, skip: 0, limit: 10)
        mockRepository.mockPostsResponse = allPostsResponse
        
        // When
        await sut.clearSearch()
        
        // Then
        XCTAssertEqual(sut.searchText, "")
        XCTAssertEqual(sut.posts.count, 5)
        XCTAssertEqual(mockRepository.fetchPostsCallCount, 1)
    }
    
    // MARK: - Computed Properties Tests
    
    func test_isLoading_returnsCorrectState() {
        // When idle
        sut.networkState = .idle
        XCTAssertFalse(sut.isLoading)
        
        // When loading
        sut.networkState = .loading
        XCTAssertTrue(sut.isLoading)
        
        // When success
        sut.networkState = .success
        XCTAssertFalse(sut.isLoading)
        
        // When error
        sut.networkState = .error("Error")
        XCTAssertFalse(sut.isLoading)
    }
    
    func test_errorMessage_returnsCorrectMessage() {
        // When not error
        sut.networkState = .success
        XCTAssertNil(sut.errorMessage)
        
        // When error
        sut.networkState = .error("Test error message")
        XCTAssertEqual(sut.errorMessage, "Test error message")
    }
    
    func test_isEmpty_returnsCorrectState() {
        // When posts exist
        sut.posts = createMockPosts(count: 1)
        sut.networkState = .success
        XCTAssertFalse(sut.isEmpty)
        
        // When no posts but not success
        sut.posts = []
        sut.networkState = .loading
        XCTAssertFalse(sut.isEmpty)
        
        // When no posts and success
        sut.posts = []
        sut.networkState = .success
        XCTAssertTrue(sut.isEmpty)
    }
    
    func test_isSearching_returnsCorrectState() {
        // When no search text
        sut.searchText = ""
        XCTAssertFalse(sut.isSearching)
        
        // When only whitespace
        sut.searchText = "   "
        XCTAssertFalse(sut.isSearching)
        
        // When has search text
        sut.searchText = "search query"
        XCTAssertTrue(sut.isSearching)
    }
    
    func test_canLoadMore_returnsCorrectState() {
        // Setup for can load more
        sut.paginationState.hasMorePages = true
        sut.paginationState.isLoadingMore = false
        sut.networkState = .success
        XCTAssertTrue(sut.canLoadMore)
        
        // When no more pages
        sut.paginationState.hasMorePages = false
        XCTAssertFalse(sut.canLoadMore)
        
        // When already loading more
        sut.paginationState.hasMorePages = true
        sut.paginationState.isLoadingMore = true
        XCTAssertFalse(sut.canLoadMore)
        
        // When loading
        sut.paginationState.isLoadingMore = false
        sut.networkState = .loading
        XCTAssertFalse(sut.canLoadMore)
    }
    
    // MARK: - View Helper Tests
    
    func test_onPostAppear_withLastPost_triggersLoadMore() async {
        // Given - Setup initial posts
        let initialPosts = createMockPosts(count: 5)
        let initialResponse = PostsResponse(posts: initialPosts, total: 10, skip: 0, limit: 10)
        mockRepository.mockPostsResponse = initialResponse
        await sut.loadPosts()
        
        // Verify initial state
        XCTAssertEqual(sut.posts.count, 5)
        XCTAssertTrue(sut.paginationState.hasMorePages)
        
        // Setup load more response
        let moreResponse = PostsResponse(posts: createMockPosts(count: 2, startId: 6), total: 10, skip: 5, limit: 5)
        mockRepository.mockPostsResponse = moreResponse
        
        let initialCallCount = mockRepository.fetchPostsCallCount
        
        // When - Trigger onPostAppear with last post
        sut.onPostAppear(initialPosts.last!)
        
        let expectation = XCTestExpectation(description: "Load more completed")
        
        Task {
            for _ in 0..<20 {
                if mockRepository.fetchPostsCallCount > initialCallCount {
                    expectation.fulfill()
                    break
                }
                try? await Task.sleep(nanoseconds: 50_000_000) // 0.05 seconds
            }
        }
        
        await fulfillment(of: [expectation], timeout: 3.0)
        
        // Verify load more was called
        XCTAssertGreaterThan(mockRepository.fetchPostsCallCount, initialCallCount, "Load more should have been triggered")
    }
    
    func test_onPostAppear_withNonLastPost_doesNotTriggerLoadMore() {
        // Given
        let posts = createMockPosts(count: 5)
        sut.posts = posts
        let initialCallCount = mockRepository.fetchPostsCallCount
        
        sut.onPostAppear(posts.first!)
        
        // Then - Should not trigger load more
        XCTAssertEqual(mockRepository.fetchPostsCallCount, initialCallCount)
    }
    
    func test_getLoadingMessage_returnsCorrectMessage() {
        // When refreshing
        sut.isRefreshing = true
        XCTAssertEqual(sut.getLoadingMessage(), "Refreshing...")
        
        // When loading more
        sut.isRefreshing = false
        sut.paginationState.isLoadingMore = true
        XCTAssertEqual(sut.getLoadingMessage(), "Loading more...")
        
        // When regular loading
        sut.isRefreshing = false
        sut.paginationState.isLoadingMore = false
        XCTAssertEqual(sut.getLoadingMessage(), "Loading posts...")
    }
    
    func test_getPaginationInfo_returnsCorrectInfo() {
        // Given
        sut.paginationState.currentPage = 1
        sut.paginationState.totalItems = 25
        
        // When
        let info = sut.getPaginationInfo()
        
        // Then
        XCTAssertEqual(info, "Page 2 of 3 • 25 total posts")
    }
}

// MARK: - Mock Repository

class MockPostRepository: PostRepositoryProtocol {
    var mockPostsResponse: PostsResponse?
    var mockSearchResponse: PostsResponse?
    var mockPost: Post?
    var mockFetchPostsError: Error?
    var mockSearchPostsError: Error?
    var mockFetchPostError: Error?
    var shouldDelay: Bool = false
    
    var fetchPostsCallCount: Int = 0
    var searchPostsCallCount: Int = 0
    var fetchPostCallCount: Int = 0
    
    func fetchPosts(limit: Int, skip: Int) async throws -> PostsResponse {
        fetchPostsCallCount += 1
        
        if shouldDelay {
            try? await Task.sleep(nanoseconds: 500_000_000) // 0.5 seconds
        }
        
        if let error = mockFetchPostsError {
            throw error
        }
        
        guard let response = mockPostsResponse else {
            throw ApiError(message: "No mock response configured")
        }
        
        return response
    }
    
    func searchPosts(query: String, limit: Int, skip: Int) async throws -> PostsResponse {
        searchPostsCallCount += 1
        
        if let error = mockSearchPostsError {
            throw error
        }
        
        guard let response = mockSearchResponse else {
            throw ApiError(message: "No mock search response configured")
        }
        
        return response
    }
    
    func fetchPost(id: Int) async throws -> Post {
        fetchPostCallCount += 1
        
        if let error = mockFetchPostError {
            throw error
        }
        
        guard let post = mockPost else {
            throw ApiError(message: "No mock post configured")
        }
        
        return post
    }
}

// MARK: - Test Helpers

private func createMockPosts(count: Int, startId: Int = 1) -> [Post] {
    return (startId..<startId + count).map { id in
        Post(
            id: id,
            title: "Test Post \(id)",
            body: "This is the body of test post \(id)",
            tags: ["test", "mock"],
            reactions: PostReactions(likes: 10, dislikes: 2),
            views: 100,
            userId: 1
        )
    }
}
