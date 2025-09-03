//
//  ColorExtensions.swift
//  typeB
//
//  Created by Vehan Hemsara on 31/08/2025.
//

import SwiftUI

extension Color {
    // MARK: - Primary Colors

    static let primary1 = Color(hex: "#2DC28D")
    static let primary2 = Color(hex: "#093726")

    // MARK: - Base Colors

    static let appWhite = Color(hex: "#FFFFFF")
    static let secondary = Color(hex: "#6C6C78")
    static let onSurface = Color(hex: "#131317")
    static let line = Color(hex: "#E5E5E5")
    static let surface = Color(hex: "#F5F5F5")

    // MARK: - Semantic Colors

    static let critical = Color(hex: "#EB5A5A")
    static let warning = Color(hex: "#FABE3C")
    static let success = Color(hex: "#A4D325")

    // MARK: - Hex Initializer

    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3:
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }

        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

// MARK: - UIColor Extension

extension UIColor {
    static let primary1 = UIColor(Color.primary1)
    static let primary2 = UIColor(Color.primary2)
    static let appWhite = UIColor(Color.appWhite)
    static let secondary = UIColor(Color.secondary)
    static let onSurface = UIColor(Color.onSurface)
    static let line = UIColor(Color.line)
    static let surface = UIColor(Color.surface)
    static let critical = UIColor(Color.critical)
    static let warning = UIColor(Color.warning)
    static let success = UIColor(Color.success)
}
