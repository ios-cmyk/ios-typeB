//
//  RecentPostCard.swift
//  typeB
//
//  Created by Vehan Hemsara on 31/08/2025.
//

import SwiftUI

struct RecentPostCard: View {
    let post: Post
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 10) {
                CustomAvatar.user(
                    name: post.title,
                    imageURL: nil,
                    size: .small,
                    backgroundColor: .line,
                )
                
                Text(post.tags.isEmpty ? post.title : post.tags.first!)
                    .lexendMedium(16)
                    .foregroundColor(.onSurface)
                
                Spacer()
            }
            
            Text(post.title)
                .h3()
                .foregroundColor(.onSurface)
                .lineLimit(nil)
                .multilineTextAlignment(.leading)
            
            Text(post.body)
                .bodySmall()
                .foregroundColor(.secondary)
                .lineLimit(nil)
                .multilineTextAlignment(.leading)
            
            HStack(spacing: 16) {
                HStack(spacing: 4) {
                    Text("❤️")
                        .caption()
                    Text("\(post.reactions.likes)")
                        .caption()
                        .foregroundColor(.secondary)
                }
                
                HStack(spacing: 4) {
                    Text("💬")
                        .caption()
                    Text("\(post.views)")
                        .caption()
                        .foregroundColor(.secondary)
                }
                
                HStack(spacing: 4) {
                    Text("🕒")
                        .caption()
                    Text("post.reactions")
                        .caption()
                        .foregroundColor(.secondary)
                }
                
                Spacer()
            }
        }
        .padding(18)
        .background(.white)
        .cornerRadius(18)
        .shadow(
            color: Color.black.opacity(0.12),
            radius: 5,
            x: 0,
            y: 2
        )
    }
}
