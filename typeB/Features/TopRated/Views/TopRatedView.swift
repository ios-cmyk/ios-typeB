//
//  TopRatedView.swift
//  typeB
//
//  Created by Vehan Hemsara on 02/09/2025.
//

import SwiftUI

struct TopRatedView: View {
    var body: some View {
        NavigationView {
            VStack {
                Text("Top Rated Content")
                    .h1()
                    .foregroundColor(.onSurface)

                Text("Discover the highest rated articles and posts")
                    .bodyText()
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)

                Spacer()
            }
            .padding()
            .navigationTitle("Top Rate")
            .navigationBarTitleDisplayMode(.large)
        }
    }
}
