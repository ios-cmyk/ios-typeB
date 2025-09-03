//
//  SectionHeaderView.swift
//  typeB
//
//  Created by Vehan Hemsara on 02/09/2025.
//
import SwiftUI

struct SectionHeaderView: View {
    let title: String
    let showViewAll: Bool

    var body: some View {
        HStack {
            Text(title)
                .lexendMedium(18)
                .foregroundColor(AppColorPalette.Neutral.onSurface)

            Spacer()

            if showViewAll {
                Button("View All") {}
                    .foregroundColor(AppColorPalette.Primary.main)
                    .lexendRegular(14)
            }
        }
        .padding(.horizontal, 16)
    }
}
