//
//  FeaturedPostsSection.swift
//  typeB
//
//  Created by Vehan Hemsara on 02/09/2025.
//

import SwiftUI

struct FeaturedPostsSection: View {
    let posts: [Post]

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeaderView(title: "Featured Posts", showViewAll: true)

            if posts.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 16) {
                        ForEach(0 ..< 2, id: \.self) { _ in
                            FeaturedPostLoadingCard()
                        }
                    }
                    .padding(.horizontal, 16)
                }
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 16) {
                        ForEach(posts) { post in
                            FeaturedPostCard(post: post)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                }
            }
        }
    }
}
