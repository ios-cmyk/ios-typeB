//
//  AppColors.swift
//  typeB
//
//  Created by Vehan Hemsara on 31/08/2025.
//

import SwiftUI

enum AppColorPalette {
    enum Primary {
        static let main = Color.primary1
        static let dark = Color.primary2
    }

    enum Neutral {
        static let white = Color.appWhite
        static let secondary = Color.secondary
        static let surface = Color.surface
        static let onSurface = Color.onSurface
        static let line = Color.line
    }

    enum Semantic {
        static let error = Color.critical
        static let warning = Color.warning
        static let success = Color.success
    }
}

// MARK: - Preview Helper

#if DEBUG
struct AppColors_Previews: PreviewProvider {
    static var previews: some View {
        VStack(spacing: 16) {
            ColorRow(name: "Primary 1", color: .primary1)
            ColorRow(name: "Primary 2", color: .primary2)
            ColorRow(name: "White", color: .appWhite)
            ColorRow(name: "Secondary", color: .secondary)
            ColorRow(name: "On Surface", color: .onSurface)
            ColorRow(name: "Line", color: .line)
            ColorRow(name: "Surface", color: .surface)
            ColorRow(name: "Critical", color: .critical)
            ColorRow(name: "Warning", color: .warning)
            ColorRow(name: "Success", color: .success)
        }
        .padding()
        .previewDisplayName("App Colors")
    }
}

struct ColorRow: View {
    let name: String
    let color: Color

    var body: some View {
        HStack {
            Rectangle()
                .fill(color)
                .frame(width: 50, height: 30)
                .cornerRadius(4)

            Text(name)
                .foregroundColor(.onSurface)

            Spacer()
        }
    }
}
#endif
