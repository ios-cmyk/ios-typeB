//
//  LoadingStateView.swift
//  typeB
//
//  Created by Vehan Hemsara on 02/09/2025.
//

import SwiftUI

struct LoadingStateView: View {
    var body: some View {
        VStack(spacing: 24) {
            ZStack {
                Circle()
                    .stroke(AppColorPalette.Neutral.surface, lineWidth: 4)
                    .frame(width: 50, height: 50)

                Circle()
                    .trim(from: 0, to: 0.7)
                    .stroke(AppColorPalette.Primary.main, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                    .frame(width: 50, height: 50)
                    .rotationEffect(.degrees(-90))
                    .animation(
                        Animation.easeInOut(duration: 1.5).repeatForever(autoreverses: false),
                        value: UUID()
                    )
            }

            VStack(spacing: 8) {
                Text("Loading Posts")
                    .lexendMedium(18)
                    .foregroundColor(AppColorPalette.Neutral.onSurface)

                Text("Fetching the latest content for you")
                    .lexendRegular(14)
                    .foregroundColor(AppColorPalette.Neutral.secondary)
            }
        }
    }
}
