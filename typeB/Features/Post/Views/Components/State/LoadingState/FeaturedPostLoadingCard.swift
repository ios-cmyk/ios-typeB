//
//  FeaturedPostLoadingCard.swift
//  typeB
//
//  Created by Vehan Hemsara on 02/09/2025.
//

import SwiftUI

struct FeaturedPostLoadingCard: View {
    @State private var isAnimating = false

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            RoundedRectangle(cornerRadius: 8)
                .fill(AppColorPalette.Neutral.surface)
                .frame(height: 120)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .fill(
                            LinearGradient(
                                colors: [Color.clear, AppColorPalette.Neutral.surface.opacity(0.6), Color.clear],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .offset(x: isAnimating ? 200 : -200)
                        .animation(
                            Animation.easeInOut(duration: 1.5).repeatForever(autoreverses: false),
                            value: isAnimating
                        )
                )
                .clipped()

            VStack(alignment: .leading, spacing: 8) {
                RoundedRectangle(cornerRadius: 4)
                    .fill(AppColorPalette.Neutral.surface)
                    .frame(height: 16)

                RoundedRectangle(cornerRadius: 4)
                    .fill(AppColorPalette.Neutral.surface)
                    .frame(width: 120, height: 12)
            }
        }
        .padding(16)
        .frame(width: 200)
        .background(AppColorPalette.Neutral.white)
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 4)
        .onAppear {
            isAnimating = true
        }
    }
}
