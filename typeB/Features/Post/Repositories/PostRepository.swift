//
//  PostRepository.swift
//  typeB
//
//  Created by Vehan Hemsara on 31/08/2025.
//

import Foundation

class PostRepository: PostRepositoryProtocol {
    func fetchPosts(limit: Int = AppConfiguration.shared.paginationLimit, skip: Int = 0) async throws -> PostsResponse {
        let endpoint = EndPoints.getPostsWithPagination(limit: limit, skip: skip)
        
        do {
            let response = try await ApiService.sendRequest(endpoint: endpoint)
            
            guard let data = response.data else {
                throw ApiError(message: "No data received from server")
            }
            
            return try parsePostsResponse(from: data)
            
        } catch let apiError as ApiError {
            throw apiError
        } catch {
            throw ApiError(message: "Failed to fetch posts: \(error.localizedDescription)")
        }
    }
    
    // MARK: - Fetch Single Post

    func fetchPost(id: Int) async throws -> Post {
        let endpoint = EndPoints.getPost(id: id)
        
        do {
            let response = try await ApiService.sendRequest(endpoint: endpoint)
            
            guard let data = response.data else {
                throw ApiError(message: "No data received from server")
            }
            
            return try parsePostResponse(from: data)
            
        } catch let apiError as ApiError {
            throw apiError
        } catch {
            throw ApiError(message: "Failed to fetch post: \(error.localizedDescription)")
        }
    }
    
    // MARK: - Search Posts

    func searchPosts(query: String, limit: Int = AppConfiguration.shared.paginationLimit, skip: Int = 0) async throws -> PostsResponse {
        let endpoint = EndPoints.searchPosts(query: query, limit: limit, skip: skip)
        
        do {
            let response = try await ApiService.sendRequest(endpoint: endpoint)
            
            guard let data = response.data else {
                throw ApiError(message: "No data received from server")
            }
            
            return try parsePostsResponse(from: data)
            
        } catch let apiError as ApiError {
            throw apiError
        } catch {
            throw ApiError(message: "Failed to search posts: \(error.localizedDescription)")
        }
    }
    
    // MARK: - Private Parsing Methods

    private func parsePostsResponse(from data: [String: Any]) throws -> PostsResponse {
        do {
            let jsonData = try JSONSerialization.data(withJSONObject: data)
            let postsResponse = try JSONDecoder().decode(PostsResponse.self, from: jsonData)
            return postsResponse
        } catch {
            throw ApiError(message: "Failed to parse posts response: \(error.localizedDescription)")
        }
    }
    
    private func parsePostResponse(from data: [String: Any]) throws -> Post {
        do {
            let jsonData = try JSONSerialization.data(withJSONObject: data)
            let post = try JSONDecoder().decode(Post.self, from: jsonData)
            return post
        } catch {
            throw ApiError(message: "Failed to parse post response: \(error.localizedDescription)")
        }
    }
}
