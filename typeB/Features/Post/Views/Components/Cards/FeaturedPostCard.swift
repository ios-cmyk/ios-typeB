//
//  FeaturedPostCard.swift
//  typeB
//
//  Created by Vehan Hemsara on 31/08/2025.
//

import SwiftUI

struct FeaturedPostCard: View {
    let post: Post

    var body: some View {
        VStack {
            RoundedRectangle(cornerRadius: 0)
                .fill(AppColorPalette.Primary.main)
                .frame(height: 140)
                .overlay(
                    Text("📖")
                        .font(.system(size: 32))
                )

            VStack(alignment: .leading, spacing: 8) {
                Text(post.title)
                    .headline()
                    .foregroundColor(AppColorPalette.Neutral.onSurface)
                    .multilineTextAlignment(.leading)
                    .lineLimit(2)

                HStack(spacing: 12) {
                    HStack(spacing: 4) {
                        Text("👤")
                            .caption()
                        Text("\(post.views)")
                            .caption()
                            .foregroundColor(AppColorPalette.Neutral.secondary)
                    }

                    HStack(spacing: 4) {
                        Text("❤️")
                            .caption()
                        Text("\(post.reactions.likes)")
                            .caption()
                            .foregroundColor(AppColorPalette.Neutral.secondary)
                    }

                    Spacer()
                }
            }
            .padding(20)
        }
        .frame(width: 280)

        .background(AppColorPalette.Neutral.white)
        .cornerRadius(20)
        .clipped()
        .shadow(color: Color.black.opacity(0.1), radius: 10, x: 0, y: 4)
    }
}
