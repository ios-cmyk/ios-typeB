//
//  NewsView.swift
//  typeB
//
//  Created by Vehan Hemsara on 02/09/2025.
//
import SwiftUI

struct NewsView: View {
    var body: some View {
        NavigationView {
            VStack {
                Text("Latest News")
                    .h1()
                    .foregroundColor(.onSurface)

                Text("Stay updated with the latest headlines and breaking news")
                    .bodyText()
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)

                Spacer()
            }
            .padding()
            .navigationTitle("News")
            .navigationBarTitleDisplayMode(.large)
        }
    }
}
