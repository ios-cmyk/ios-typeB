//
//  EmptyPostsView.swift
//  typeB
//
//  Created by Vehan Hemsara on 02/09/2025.
//
import SwiftUI

struct EmptyPostsView: View {
    var body: some View {
        VStack(spacing: 20) {
            ZStack {
                Circle()
                    .fill(AppColorPalette.Neutral.surface)
                    .frame(width: 80, height: 80)

                Image(systemName: "doc.text")
                    .font(.system(size: 32))
                    .foregroundColor(AppColorPalette.Neutral.secondary)
            }

            VStack(spacing: 8) {
                Text("No posts yet")
                    .lexendSemiBold(18)
                    .foregroundColor(AppColorPalette.Neutral.onSurface)

                Text("Pull down to refresh and load content")
                    .lexendRegular(14)
                    .foregroundColor(AppColorPalette.Neutral.secondary)
                    .multilineTextAlignment(.center)
            }
        }
        .padding(40)
    }
}
