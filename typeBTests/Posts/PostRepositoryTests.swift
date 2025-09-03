//
//  PostRepositoryTests.swift
//  typeB
//
//  Created by Vehan Hemsara on 02/09/2025.
//

@testable import typeB
import XCTest

final class PostRepositoryTests: XCTestCase {
    private var sut: PostRepository!
    
    override func setUp() {
        super.setUp()
        sut = PostRepository()
    }
    
    override func tearDown() {
        sut = nil
        super.tearDown()
    }
    
    // MARK: - Fetch Posts Tests
    
    func test_fetchPosts_withDefaultPagination_callsCorrectEndpoint() async {
        // When & Then
        do {
            let result = try await sut.fetchPosts()
            
            // Should get posts with default pagination (limit: 10, skip: 0)
            XCTAssertGreaterThan(result.posts.count, 0)
            XCTAssertLessThanOrEqual(result.posts.count, 10)
            XCTAssertGreaterThan(result.total, 0)
            XCTAssertEqual(result.skip, 0)
            XCTAssertEqual(result.limit, 10)
            
        } catch {
            XCTFail("Should fetch posts successfully: \(error)")
        }
    }
    
    func test_fetchPosts_withCustomPagination_callsCorrectEndpoint() async {
        // Given
        let customLimit = 5
        let customSkip = 10
        
        // When & Then
        do {
            let result = try await sut.fetchPosts(limit: customLimit, skip: customSkip)
            
            // Should respect custom pagination
            XCTAssertLessThanOrEqual(result.posts.count, customLimit)
            XCTAssertEqual(result.skip, customSkip)
            XCTAssertEqual(result.limit, customLimit)
            
        } catch {
            XCTFail("Should fetch posts with custom pagination: \(error)")
        }
    }
    
    func test_fetchPosts_withLargeSkip_handlesCorrectly() async {
        // Given
        let largeSkip = 1000
        
        // When & Then
        do {
            let result = try await sut.fetchPosts(limit: 10, skip: largeSkip)
            
            XCTAssertEqual(result.skip, largeSkip)
            
        } catch {
            XCTAssertTrue(error is ApiError)
        }
    }
    
    // MARK: - Fetch Single Post Tests
    
    func test_fetchPost_withValidId_returnsPost() async {
        // Given
        let validPostId = 1
        
        // When & Then
        do {
            let result = try await sut.fetchPost(id: validPostId)
            
            // Should return a valid post
            XCTAssertEqual(result.id, validPostId)
            XCTAssertFalse(result.title.isEmpty)
            XCTAssertFalse(result.body.isEmpty)
            XCTAssertGreaterThan(result.userId, 0)
            
        } catch {
            XCTFail("Should fetch post with valid ID: \(error)")
        }
    }
    
    func test_fetchPost_withInvalidId_throwsError() async {
        // Given
        let invalidPostId = -1
        
        // When & Then
        do {
            _ = try await sut.fetchPost(id: invalidPostId)
            XCTFail("Should throw error with invalid post ID")
        } catch let apiError as ApiError {
            XCTAssertNotNil(apiError.message)
        } catch {
            XCTFail("Should throw ApiError")
        }
    }
    
    func test_fetchPost_withNonExistentId_throwsError() async {
        // Given
        let nonExistentId = 99999
        
        // When & Then
        do {
            _ = try await sut.fetchPost(id: nonExistentId)
            XCTFail("Should throw error with non-existent post ID")
        } catch let apiError as ApiError {
            XCTAssertNotNil(apiError.message)
        } catch {
            XCTFail("Should throw ApiError")
        }
    }
    
    func test_fetchPost_withZeroId_throwsError() async {
        // Given
        let zeroId = 0
        
        // When & Then
        do {
            _ = try await sut.fetchPost(id: zeroId)
            XCTFail("Should throw error with zero ID")
        } catch let apiError as ApiError {
            XCTAssertNotNil(apiError.message)
        } catch {
            XCTFail("Should throw ApiError")
        }
    }
    
    // MARK: - Search Posts Tests
    
    func test_searchPosts_withValidQuery_returnsResults() async {
        // Given
        let searchQuery = "love"
        
        // When & Then
        do {
            let result = try await sut.searchPosts(query: searchQuery)
            
            XCTAssertGreaterThan(result.posts.count, 0)
            XCTAssertEqual(result.skip, 0)
            XCTAssertEqual(result.limit, 10) // Default limit
            
            let containsQuery = result.posts.contains { post in
                post.title.lowercased().contains(searchQuery.lowercased()) ||
                    post.body.lowercased().contains(searchQuery.lowercased())
            }
            XCTAssertTrue(containsQuery, "Search results should contain the query term")
            
        } catch {
            XCTFail("Should return search results for valid query: \(error)")
        }
    }
    
    func test_searchPosts_withEmptyQuery_handlesCorrectly() async {
        // Given
        let emptyQuery = ""
        
        // When & Then
        do {
            let result = try await sut.searchPosts(query: emptyQuery)
            
            XCTAssertGreaterThanOrEqual(result.posts.count, 0)
            
        } catch {
            // API might reject empty queries
            XCTAssertTrue(error is ApiError)
        }
    }
    
    func test_searchPosts_withSpecialCharacters_handlesCorrectly() async {
        // Given
        let specialQuery = "!@#$%^&*()"
        
        // When & Then
        do {
            let result = try await sut.searchPosts(query: specialQuery)
            
            // Should handle special characters gracefully
            XCTAssertGreaterThanOrEqual(result.posts.count, 0)
            
        } catch {
            XCTAssertTrue(error is ApiError)
        }
    }
    
    func test_searchPosts_withCustomPagination_returnsCorrectResults() async {
        // Given
        let query = "the"
        let customLimit = 5
        let customSkip = 2
        
        // When & Then
        do {
            let result = try await sut.searchPosts(query: query, limit: customLimit, skip: customSkip)
            
            // Should respect custom pagination in search
            XCTAssertLessThanOrEqual(result.posts.count, customLimit)
            XCTAssertEqual(result.limit, customLimit)
            XCTAssertEqual(result.skip, customSkip)
            
        } catch {
            XCTFail("Should handle search with custom pagination: \(error)")
        }
    }
    
    // MARK: - Error Handling Tests
    
    func test_searchPosts_withLongQuery_handlesCorrectly() async {
        // Given
        let longQuery = String(repeating: "a", count: 1000)
        
        // When & Then
        do {
            let result = try await sut.searchPosts(query: longQuery)
            
            XCTAssertGreaterThanOrEqual(result.posts.count, 0)
            
        } catch {
            XCTAssertTrue(error is ApiError)
        }
    }
    
    // MARK: - Data Structure Validation Tests
    
    func test_fetchPosts_returnsValidPostStructure() async {
        // When
        do {
            let result = try await sut.fetchPosts(limit: 1)
            
            // Then - Validate first post structure
            if let firstPost = result.posts.first {
                XCTAssertGreaterThan(firstPost.id, 0)
                XCTAssertFalse(firstPost.title.isEmpty)
                XCTAssertFalse(firstPost.body.isEmpty)
                XCTAssertGreaterThan(firstPost.userId, 0)
                XCTAssertNotNil(firstPost.tags)
                XCTAssertNotNil(firstPost.reactions)
                XCTAssertGreaterThanOrEqual(firstPost.views, 0)
            }
            
        } catch {
            XCTFail("Should return valid post structure: \(error)")
        }
    }
    
    func test_fetchPost_returnsCompletePostData() async {
        // Given
        let postId = 1
        
        // When
        do {
            let post = try await sut.fetchPost(id: postId)
            
            XCTAssertEqual(post.id, postId)
            XCTAssertFalse(post.title.isEmpty)
            XCTAssertFalse(post.body.isEmpty)
            XCTAssertGreaterThan(post.userId, 0)
            XCTAssertNotNil(post.tags)
            XCTAssertGreaterThanOrEqual(post.tags.count, 0)
            XCTAssertNotNil(post.reactions)
            XCTAssertGreaterThanOrEqual(post.reactions.likes, 0)
            XCTAssertGreaterThanOrEqual(post.reactions.dislikes, 0)
            XCTAssertGreaterThanOrEqual(post.views, 0)
            
        } catch {
            XCTFail("Should return complete post data: \(error)")
        }
    }
}
