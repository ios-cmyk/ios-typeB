//
//  ChatView.swift
//  typeB
//
//  Created by Vehan Hemsara on 02/09/2025.
//

import SwiftUI

struct ChatView: View {
    var body: some View {
        NavigationView {
            VStack {
                Text("Messages")
                    .h1()
                    .foregroundColor(.onSurface)

                Text("Connect with friends and join conversations")
                    .bodyText()
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)

                Spacer()
            }
            .padding()
            .navigationTitle("Chat")
            .navigationBarTitleDisplayMode(.large)
        }
    }
}
