//
//  ButtonType.swift
//  typeB
//
//  Created by Vehan Hemsara on 31/08/2025.
//

import SwiftUI

// MARK: - Button Type Enum

enum ButtonType {
    case primary
    case secondary
    case outline
    case text
    case social
    
    // MARK: - Style Properties

    var backgroundColor: Color {
        switch self {
        case .primary:
            return .primary1
        case .secondary:
            return .secondary
        case .outline, .text:
            return .clear
        case .social:
            return .appWhite
        }
    }
    
    var foregroundColor: Color {
        switch self {
        case .primary:
            return .appWhite
        case .secondary:
            return .appWhite
        case .outline:
            return .primary1
        case .text:
            return .onSurface
        case .social:
            return .onSurface
        }
    }
    
    var borderColor: Color {
        switch self {
        case .primary, .secondary, .text:
            return .clear
        case .outline:
            return .primary1
        case .social:
            return .line
        }
    }
    
    var borderWidth: CGFloat {
        switch self {
        case .primary, .secondary, .text:
            return 0
        case .outline, .social:
            return 1
        }
    }
}

// MARK: - Button State Enum

enum ButtonState {
    case normal
    case loading
    case disabled
    
    var isInteractionEnabled: Bool {
        switch self {
        case .normal:
            return true
        case .loading, .disabled:
            return false
        }
    }
}

// MARK: - Button Size Enum

enum ButtonSize {
    case small
    case medium
    case large
    
    var height: CGFloat {
        switch self {
        case .small:
            return 40
        case .medium:
            return 59
        case .large:
            return 65
        }
    }
    
    var fontSize: CGFloat {
        switch self {
        case .small:
            return 14
        case .medium:
            return 16
        case .large:
            return 18
        }
    }
    
    var horizontalPadding: CGFloat {
        switch self {
        case .small:
            return 16
        case .medium:
            return 20
        case .large:
            return 24
        }
    }
}

// MARK: - Icon Position Enum

enum IconPosition {
    case leading
    case trailing
}

// MARK: - Custom Button Component

struct CustomButton: View {
    // MARK: - Properties

    let title: String
    let type: ButtonType
    let size: ButtonSize
    let state: ButtonState
    let action: () -> Void
    
    // Icon Properties
    let icon: String?
    let iconPosition: IconPosition
    
    // Customization
    let fullWidth: Bool
    let cornerRadius: CGFloat?
    
    // MARK: - Private State

    @State private var isPressed = false
    
    // MARK: - Computed Properties

    private var buttonOpacity: Double {
        switch state {
        case .normal:
            return isPressed ? 0.8 : 1.0
        case .loading:
            return 0.8
        case .disabled:
            return 0.5
        }
    }
    
    private var actualBackgroundColor: Color {
        if state == .disabled {
            return type.backgroundColor.opacity(0.3)
        }
        return type.backgroundColor
    }
    
    private var actualForegroundColor: Color {
        if state == .disabled {
            return type.foregroundColor.opacity(0.5)
        }
        return type.foregroundColor
    }
    
    private var actualBorderColor: Color {
        if state == .disabled {
            return type.borderColor.opacity(0.3)
        }
        return type.borderColor
    }
    
    // MARK: - Initializer

    init(
        title: String,
        type: ButtonType = .primary,
        size: ButtonSize = .medium,
        state: ButtonState = .normal,
        icon: String? = nil,
        iconPosition: IconPosition = .leading,
        fullWidth: Bool = true,
        cornerRadius: CGFloat? = nil,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.type = type
        self.size = size
        self.state = state
        self.icon = icon
        self.iconPosition = iconPosition
        self.fullWidth = fullWidth
        self.cornerRadius = cornerRadius
        self.action = action
    }
    
    // MARK: - Body

    var body: some View {
        Button(action: {
            if state.isInteractionEnabled {
                action()
            }
        }) {
            buttonContent
        }
        .buttonStyle(PlainButtonStyle())
        .disabled(!state.isInteractionEnabled)
        .scaleEffect(isPressed ? 0.98 : 1.0)
        .opacity(buttonOpacity)
        .animation(.easeInOut(duration: 0.1), value: isPressed)
        .animation(.easeInOut(duration: 0.2), value: state)
        .onTapGesture {
            // This is handled by the button action
        }
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in
                    if state.isInteractionEnabled {
                        isPressed = true
                    }
                }
                .onEnded { _ in
                    isPressed = false
                }
        )
    }
    
    // MARK: - Button Content

    private var buttonContent: some View {
        HStack(spacing: 8) {
            if state == .loading {
                loadingIndicator
            } else {
                buttonElements
            }
        }
        .lexendMedium(size.fontSize)
        .foregroundColor(actualForegroundColor)
        .frame(height: size.height)
        .frame(maxWidth: fullWidth ? .infinity : nil)
        .padding(.horizontal, size.horizontalPadding)
        .background(actualBackgroundColor)
        .overlay(
            RoundedRectangle(cornerRadius: cornerRadius ?? (size.height / 2))
                .stroke(actualBorderColor, lineWidth: type.borderWidth)
        )
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius ?? (size.height / 2)))
    }
    
    // MARK: - Button Elements

    @ViewBuilder
    private var buttonElements: some View {
        if iconPosition == .leading {
            iconView
            titleView
        } else {
            titleView
            iconView
        }
    }
    
    // MARK: - Icon View

    @ViewBuilder
    private var iconView: some View {
        if let icon = icon {
            Image(icon)
                .lexendMedium(size.fontSize).padding(.trailing, 4)
        }
    }
    
    // MARK: - Title View

    private var titleView: some View {
        Text(title)
            .lineLimit(1)
    }
    
    // MARK: - Loading Indicator

    private var loadingIndicator: some View {
        HStack(spacing: 8) {
            ProgressView()
                .scaleEffect(0.8)
                .tint(actualForegroundColor)
            
            Text("Loading...")
                .opacity(0.8)
        }
    }
}

// MARK: - Convenience Initializers

extension CustomButton {
    // Primary Button
    static func primary(
        _ title: String,
        icon: String? = nil,
        state: ButtonState = .normal,
        size: ButtonSize = .medium,
        action: @escaping () -> Void
    ) -> CustomButton {
        CustomButton(
            title: title,
            type: .primary,
            size: size,
            state: state,
            icon: icon,
            action: action
        )
    }
    
    // Secondary Button
    static func secondary(
        _ title: String,
        icon: String? = nil,
        state: ButtonState = .normal,
        size: ButtonSize = .medium,
        action: @escaping () -> Void
    ) -> CustomButton {
        CustomButton(
            title: title,
            type: .secondary,
            size: size,
            state: state,
            icon: icon,
            action: action
        )
    }
    
    // Outline Button
    static func outline(
        _ title: String,
        icon: String? = nil,
        state: ButtonState = .normal,
        size: ButtonSize = .medium,
        action: @escaping () -> Void
    ) -> CustomButton {
        CustomButton(
            title: title,
            type: .outline,
            size: size,
            state: state,
            icon: icon,
            action: action
        )
    }
    
    // Social Button (like Google)
    static func social(
        _ title: String,
        icon: String,
        state: ButtonState = .normal,
        size: ButtonSize = .medium,
        action: @escaping () -> Void
    ) -> CustomButton {
        CustomButton(
            title: title,
            type: .social,
            size: size,
            state: state,
            icon: icon,
            action: action
        )
    }
    
    // Text Button
    static func text(
        _ title: String,
        icon: String? = nil,
        state: ButtonState = .normal,
        action: @escaping () -> Void
    ) -> CustomButton {
        CustomButton(
            title: title,
            type: .text,
            size: .medium,
            state: state,
            icon: icon,
            fullWidth: false,
            action: action
        )
    }
}

// MARK: - Google Icon View (Custom)

struct GoogleIcon: View {
    var body: some View {
        HStack(spacing: 2) {
            Circle()
                .fill(Color.blue)
                .frame(width: 4, height: 4)
            Circle()
                .fill(Color.red)
                .frame(width: 4, height: 4)
            Circle()
                .fill(Color.yellow)
                .frame(width: 4, height: 4)
            Circle()
                .fill(Color.green)
                .frame(width: 4, height: 4)
        }
        .frame(width: 20, height: 20)
    }
}

// MARK: - Preview

#if DEBUG
struct CustomButton_Previews: PreviewProvider {
    static var previews: some View {
        PreviewContainer()
            .padding()
            .background(Color.appWhite)
            .previewDisplayName("Custom Buttons")
    }
}

private struct PreviewContainer: View {
    @State private var buttonState: ButtonState = .normal
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Header
                Text("Button Components")
                    .h2()
                    .foregroundColor(.onSurface)
                
                VStack(spacing: 20) {
                    // Primary Buttons
                    sectionView("Primary Buttons") {
                        CustomButton.primary("Login") {
                            print("Login tapped")
                        }
                        
                        CustomButton.primary("Login", icon: "person.fill") {
                            print("Login with icon tapped")
                        }
                        
                        CustomButton(
                            title: "Login",
                            type: .primary,
                            state: .loading,
                            action: {}
                        )
                    }
                    
                    // Secondary & Outline
                    sectionView("Secondary & Outline") {
                        CustomButton.secondary("Cancel") {
                            print("Cancel tapped")
                        }
                        
                        CustomButton.outline("Learn More", icon: "arrow.right") {
                            print("Learn More tapped")
                        }
                    }
                    
                    // Social Buttons
                    sectionView("Social Buttons") {
                        CustomButton.social("Login with Google", icon: "globe") {
                            print("Google login tapped")
                        }
                        
                        // Custom Google button with better styling
                        CustomButton(
                            title: "Login with Google",
                            type: .social,
                            icon: "globe",
                            action: {
                                print("Google login tapped")
                            }
                        )
                    }
                    
                    // Button States
                    sectionView("Button States") {
                        CustomButton.primary("Normal State") {
                            print("Normal tapped")
                        }
                        
                        CustomButton.primary("Loading State", state: .loading) {
                            print("Loading tapped")
                        }
                        
                        CustomButton.primary("Disabled State", state: .disabled) {
                            print("Disabled tapped")
                        }
                    }
                    
                    // Button Sizes
                    sectionView("Button Sizes") {
                        CustomButton(
                            title: "Small",
                            size: .small,
                            fullWidth: false,
                            action: {}
                        )
                        
                        CustomButton(
                            title: "Medium",
                            size: .medium,
                            fullWidth: false,
                            action: {}
                        )
                        
                        CustomButton(
                            title: "Large",
                            size: .large,
                            fullWidth: false,
                            action: {}
                        )
                    }
                    
                    // Text Buttons
                    sectionView("Text Buttons") {
                        HStack {
                            CustomButton.text("Skip") {
                                print("Skip tapped")
                            }
                            
                            Spacer()
                            
                            CustomButton.text("Forgot Password?", icon: "questionmark.circle") {
                                print("Forgot password tapped")
                            }
                        }
                    }
                    
                    // Interactive State Test
                    sectionView("Interactive Test") {
                        VStack(spacing: 12) {
                            CustomButton(
                                title: buttonState == .loading ? "Processing..." : "Toggle State",
                                state: buttonState,
                                action: {
                                    withAnimation {
                                        switch buttonState {
                                        case .normal:
                                            buttonState = .loading
                                            DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                                                buttonState = .disabled
                                            }
                                            DispatchQueue.main.asyncAfter(deadline: .now() + 4) {
                                                buttonState = .normal
                                            }
                                        case .loading:
                                            buttonState = .disabled
                                        case .disabled:
                                            buttonState = .normal
                                        }
                                    }
                                }
                            )
                            
                            Text("Current state: \(String(describing: buttonState))")
                                .caption()
                                .foregroundColor(.secondary)
                        }
                    }
                }
            }
        }
    }
    
    // MARK: - Section Helper

    private func sectionView<Content: View>(
        _ title: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .headline()
                .foregroundColor(.onSurface)
            
            VStack(spacing: 8) {
                content()
            }
        }
    }
}
#endif
