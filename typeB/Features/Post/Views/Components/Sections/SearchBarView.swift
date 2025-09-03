//
//  SearchBarView.swift
//  typeB
//
//  Created by Vehan Hemsara on 02/09/2025.
//

import SwiftUI

struct SearchBarView: View {
    @Binding var text: String
    let placeholder: String
    @State private var isEditing = false

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "magnifyingglass")
                .foregroundColor(AppColorPalette.Neutral.secondary)
                .font(.system(size: 16))

            TextField(placeholder, text: $text)
                .foregroundColor(AppColorPalette.Neutral.onSurface)
                .onTapGesture {
                    isEditing = true
                }
                .onChange(of: text) { _ in
                    isEditing = !text.isEmpty
                }

            if isEditing && !text.isEmpty {
                Button(action: {
                    text = ""
                    isEditing = false
                }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(AppColorPalette.Neutral.secondary)
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(AppColorPalette.Neutral.surface)
        .cornerRadius(100)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(isEditing ? AppColorPalette.Primary.main : Color.clear, lineWidth: 1)
        )
        .animation(.easeInOut(duration: 0.2), value: isEditing)
    }
}
