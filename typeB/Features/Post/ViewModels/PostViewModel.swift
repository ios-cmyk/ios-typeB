//
//  PostViewModel.swift
//  typeB
//
//  Created by Vehan Hemsara on 31/08/2025.
//

import Combine
import Foundation
import SwiftUI

@MainActor
class PostViewModel: ObservableObject {
    // MARK: - Published Properties

    @Published var posts: [Post] = []
    @Published var networkState: NetworkState = .idle
    @Published var paginationState = PaginationState()
    @Published var searchText = ""
    @Published var isRefreshing = false
    
    // MARK: - Private Properties

    private let repository: PostRepositoryProtocol
    private var cancellables = Set<AnyCancellable>()
    private var searchWorkItem: DispatchWorkItem?
    
    // MARK: - Configuration

    private let defaultLimit: Int
    private let debounceDelay: TimeInterval
    
    // MARK: - Initialization

    init(repository: PostRepositoryProtocol = PostRepository()) {
        self.repository = repository
        self.defaultLimit = AppConfiguration.shared.paginationLimit
        self.debounceDelay = TimeInterval(AppConfiguration.shared.searchDebounceDelay) / 1000.0 // Convert ms to seconds
        
        setupSearchDebouncing()
    }
    
    // MARK: - Public Methods

    func loadPosts() async {
        guard networkState != .loading else { return }
        
        print("🟡 Starting to load posts...")
        networkState = .loading
        paginationState.reset()
        
        do {
            print("🟡 Making API request...")
            let response = try await repository.fetchPosts(limit: defaultLimit, skip: 0)
            print("🟢 API Success: Received \(response.posts.count) posts")
            
            posts = response.posts
            paginationState.updateForResponse(
                skip: response.skip,
                limit: response.limit,
                total: response.total,
                itemsReceived: response.posts.count
            )
            networkState = .success
            
        } catch let error as ApiError {
            print("🔴 API Error: \(error.message)")
            networkState = .error(error.message)
        } catch {
            print("🔴 Unknown Error: \(error.localizedDescription)")
            networkState = .error("Failed to load posts")
        }
    }
    
    /// Load more posts (pagination)
    func loadMorePosts() async {
        guard !paginationState.isLoadingMore,
              paginationState.hasMorePages,
              networkState != .loading else { return }
        
        paginationState.isLoadingMore = true
        
        let nextSkip = (paginationState.currentPage + 1) * defaultLimit
        
        do {
            let response = try await repository.fetchPosts(limit: defaultLimit, skip: nextSkip)
            
            posts.append(contentsOf: response.posts)
            paginationState.updateForResponse(
                skip: response.skip,
                limit: response.limit,
                total: response.total,
                itemsReceived: response.posts.count
            )
            
        } catch let error as ApiError {
            networkState = .error(error.message)
            paginationState.isLoadingMore = false
        } catch {
            networkState = .error("Failed to load more posts")
            paginationState.isLoadingMore = false
        }
    }
    
    /// Refresh posts (pull-to-refresh)
    func refreshPosts() async {
        isRefreshing = true
        await loadPosts()
        isRefreshing = false
    }
    
    /// Search posts with debouncing
    private func performSearch() async {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        
        guard !query.isEmpty else {
            await loadPosts()
            return
        }
        
        guard networkState != .loading else { return }
        
        networkState = .loading
        paginationState.reset()
        
        do {
            let response = try await repository.searchPosts(
                query: query,
                limit: defaultLimit,
                skip: 0
            )
            
            posts = response.posts
            paginationState.updateForResponse(
                skip: response.skip,
                limit: response.limit,
                total: response.total,
                itemsReceived: response.posts.count
            )
            networkState = .success
            
        } catch let error as ApiError {
            networkState = .error(error.message)
        } catch {
            networkState = .error("Failed to search posts")
        }
    }
    
    /// Load more search results
    func loadMoreSearchResults() async {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty,
              !paginationState.isLoadingMore,
              paginationState.hasMorePages else { return }
        
        paginationState.isLoadingMore = true
        
        let nextSkip = (paginationState.currentPage + 1) * defaultLimit
        
        do {
            let response = try await repository.searchPosts(
                query: query,
                limit: defaultLimit,
                skip: nextSkip
            )
            
            posts.append(contentsOf: response.posts)
            paginationState.updateForResponse(
                skip: response.skip,
                limit: response.limit,
                total: response.total,
                itemsReceived: response.posts.count
            )
            
        } catch let error as ApiError {
            networkState = .error(error.message)
            paginationState.isLoadingMore = false
        } catch {
            networkState = .error("Failed to load more search results")
            paginationState.isLoadingMore = false
        }
    }
    
    /// Clear search and reload posts
    func clearSearch() async {
        searchText = ""
        await loadPosts()
    }
    
    // MARK: - Private Methods

    private func setupSearchDebouncing() {
        $searchText
            .debounce(for: .seconds(debounceDelay), scheduler: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.triggerSearch()
            }
            .store(in: &cancellables)
    }
    
    private func triggerSearch() {
        // Cancel previous search
        searchWorkItem?.cancel()
        
        // Create new search work item
        let workItem = DispatchWorkItem { [weak self] in
            Task { [weak self] in
                await self?.performSearch()
            }
        }
        
        searchWorkItem = workItem
        
        // Execute after debounce delay
        DispatchQueue.main.asyncAfter(deadline: .now() + debounceDelay, execute: workItem)
    }
}

// MARK: - Computed Properties

extension PostViewModel {
    var isLoading: Bool {
        if case .loading = networkState {
            return true
        }
        return false
    }
    
    var errorMessage: String? {
        if case .error(let message) = networkState {
            return message
        }
        return nil
    }
    
    var isSuccess: Bool {
        if case .success = networkState {
            return true
        }
        return false
    }
    
    var isEmpty: Bool {
        return posts.isEmpty && isSuccess
    }
    
    var isSearching: Bool {
        return !searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
    
    var canLoadMore: Bool {
        return paginationState.hasMorePages && !paginationState.isLoadingMore && !isLoading
    }
}

// MARK: - View Helpers

extension PostViewModel {
    /// Called when a post appears (for pagination)
    func onPostAppear(_ post: Post) {
        guard let lastPost = posts.last,
              post.id == lastPost.id else { return }
        
        Task {
            if isSearching {
                await loadMoreSearchResults()
            } else {
                await loadMorePosts()
            }
        }
    }
    
    /// Get loading message
    func getLoadingMessage() -> String {
        if isRefreshing {
            return "Refreshing..."
        } else if paginationState.isLoadingMore {
            return "Loading more..."
        } else {
            return "Loading posts..."
        }
    }
    
    /// Get pagination info
    func getPaginationInfo() -> String {
        let totalPages = (paginationState.totalItems + defaultLimit - 1) / defaultLimit
        let currentPage = paginationState.currentPage + 1
        return "Page \(currentPage) of \(totalPages) • \(paginationState.totalItems) total posts"
    }
    
    /// Get current configuration info (for debugging)
    func getConfigInfo() -> String {
        return "Limit: \(defaultLimit), Debounce: \(Int(debounceDelay * 1000))ms"
    }
}
