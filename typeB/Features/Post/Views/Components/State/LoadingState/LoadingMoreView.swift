//
//  LoadingMoreView.swift
//  typeB
//
//  Created by Vehan Hemsara on 02/09/2025.
//

import SwiftUI

struct LoadingMoreView: View {
    var body: some View {
        HStack(spacing: 12) {
            ProgressView()
                .scaleEffect(0.9)
                .tint(AppColorPalette.Primary.main)

            Text("Loading more posts...")
                .lexendRegular(14)
                .foregroundColor(AppColorPalette.Neutral.secondary)
        }
        .padding()
        .background(AppColorPalette.Neutral.surface)
        .cornerRadius(8)
    }
}
