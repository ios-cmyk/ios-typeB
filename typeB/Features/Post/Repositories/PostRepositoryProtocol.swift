//
//  PostRepositoryProtocol.swift
//  typeB
//
//  Created by Vehan Hemsara on 02/09/2025.
//
import SwiftUI

protocol PostRepositoryProtocol {
    func fetchPosts(limit: Int, skip: Int) async throws -> PostsResponse
    func fetchPost(id: Int) async throws -> Post
    func searchPosts(query: String, limit: Int, skip: Int) async throws -> PostsResponse
}
