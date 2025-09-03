//
//  RecentPostsSection.swift
//  typeB
//
//  Created by Vehan Hemsara on 02/09/2025.
//

import SwiftUI

struct RecentPostsSection: View {
    let posts: [Post]
    let isLoading: Bool
    let onPostAppear: (Post) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeaderView(title: "Recent Posts", showViewAll: true)

            LazyVStack(spacing: 12) {
                if posts.isEmpty && !isLoading {
                    EmptyPostsView()
                } else {
                    ForEach(posts) { post in
                        RecentPostCard(post: post)
                            .onAppear {
                                onPostAppear(post)
                            }
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
        }
    }
}
