import SwiftUI

struct HomeView: View {
    @StateObject private var postViewModel = PostViewModel()
    @State private var searchText = ""
    
    var body: some View {
        NavigationView {
            ZStack {
                AppColorPalette.Neutral.white
                    .ignoresSafeArea()
                
                if postViewModel.isLoading && postViewModel.posts.isEmpty {
                    LoadingStateView()
                } else if let errorMessage = postViewModel.errorMessage {
                    ErrorStateView(
                        message: errorMessage,
                        onRetry: {
                            Task {
                                await postViewModel.loadPosts()
                            }
                        }
                    )
                } else {
                    contentView
                        .refreshable {
                            await postViewModel.refreshPosts()
                        }
                }
            }
            .navigationBarHidden(true)
            .task {
                await postViewModel.loadPosts()
            }
        }
    }
    
    private var contentView: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                HomeHeaderView()
                
                // Search Bar
                SearchBarView(text: $postViewModel.searchText, placeholder: "Search posts ...")
                    .padding(.horizontal, 16)
                
                // Featured Posts Section
                if !postViewModel.isSearching && postViewModel.posts.count >= 2 {
                    FeaturedPostsSection(posts: Array(postViewModel.posts.prefix(2)))
                }
                
                // Recent Posts Section
                RecentPostsSection(
                    posts: postViewModel.posts,
                    isLoading: postViewModel.paginationState.isLoadingMore,
                    onPostAppear: { post in
                        postViewModel.onPostAppear(post)
                    }
                )
                
                // Loading More Indicator
                if postViewModel.paginationState.isLoadingMore {
                    LoadingMoreView()
                        .padding()
                }
            }
        }
    }
}

#Preview {
    HomeView()
}

#Preview("Loading State") {
    LoadingStateView()
        .background(AppColorPalette.Neutral.white)
}

#Preview("Error State") {
    ErrorStateView(message: "Failed to connect to server. Please check your internet connection and try again.") {
        print("Retry tapped")
    }
    .background(AppColorPalette.Neutral.white)
}
