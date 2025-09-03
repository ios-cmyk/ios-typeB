//
//  CheckboxSize.swift
//  typeB
//
//  Created by Vehan Hemsara on 31/08/2025.
//

import SwiftUI

// MARK: - Checkbox Size Enum

enum CheckboxSize {
    case small
    case medium
    case large
    
    var dimension: CGFloat {
        switch self {
        case .small:
            return 16
        case .medium:
            return 20
        case .large:
            return 24
        }
    }
    
    var cornerRadius: CGFloat {
        switch self {
        case .small:
            return 5
        case .medium:
            return 5
        case .large:
            return 6
        }
    }
    
    var checkmarkSize: CGFloat {
        switch self {
        case .small:
            return 10
        case .medium:
            return 12
        case .large:
            return 14
        }
    }
    
    var labelFontSize: CGFloat {
        switch self {
        case .small:
            return 14
        case .medium:
            return 16
        case .large:
            return 18
        }
    }
}

// MARK: - Checkbox Style Enum

enum CheckboxStyle {
    case standard
    case rounded
    case minimal
    
    var cornerRadius: CGFloat {
        switch self {
        case .standard:
            return 4
        case .rounded:
            return 12
        case .minimal:
            return 2
        }
    }
}

// MARK: - Custom Checkbox Component

struct CustomCheckbox: View {
    // MARK: - Properties

    @Binding var isChecked: Bool
    let label: String?
    let size: CheckboxSize
    let style: CheckboxStyle
    let isDisabled: Bool
    let alignment: HorizontalAlignment
    let spacing: CGFloat
    let onToggle: ((Bool) -> Void)?
    
    // MARK: - Private State

    @State private var isPressed = false
    
    // MARK: - Computed Properties

    private var checkboxBackgroundColor: Color {
        if isDisabled {
            return isChecked ? .primary1.opacity(0.3) : .surface
        }
        return isChecked ? .primary1 : .surface
    }
    
    private var checkboxBorderColor: Color {
        if isDisabled {
            return .line.opacity(0.5)
        }
        if isChecked {
            return .primary1
        }
        return .line
    }
    
    private var checkmarkColor: Color {
        return isDisabled ? .appWhite.opacity(0.7) : .appWhite
    }
    
    private var labelColor: Color {
        return isDisabled ? .secondary.opacity(0.5) : .onSurface
    }
    
    private var effectiveCornerRadius: CGFloat {
        return style.cornerRadius
    }
    
    // MARK: - Initializer

    init(
        isChecked: Binding<Bool>,
        label: String? = nil,
        size: CheckboxSize = .medium,
        style: CheckboxStyle = .standard,
        isDisabled: Bool = false,
        alignment: HorizontalAlignment = .leading,
        spacing: CGFloat = 8,
        onToggle: ((Bool) -> Void)? = nil
    ) {
        self._isChecked = isChecked
        self.label = label
        self.size = size
        self.style = style
        self.isDisabled = isDisabled
        self.alignment = alignment
        self.spacing = spacing
        self.onToggle = onToggle
    }
    
    // MARK: - Body

    var body: some View {
        Button(action: {
            if !isDisabled {
                withAnimation(.easeInOut(duration: 0.15)) {
                    isChecked.toggle()
                    onToggle?(isChecked)
                }
            }
        }) {
            checkboxContent
        }
        .buttonStyle(PlainButtonStyle())
        .disabled(isDisabled)
        .scaleEffect(isPressed ? 0.95 : 1.0)
        .animation(.easeInOut(duration: 0.1), value: isPressed)
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in
                    if !isDisabled {
                        isPressed = true
                    }
                }
                .onEnded { _ in
                    isPressed = false
                }
        )
    }
    
    // MARK: - Checkbox Content

    @ViewBuilder
    private var checkboxContent: some View {
        if let label = label {
            HStack(alignment: .top, spacing: spacing) {
                checkboxView
                labelView(label)
            }
        } else {
            checkboxView
        }
    }
    
    // MARK: - Checkbox View

    private var checkboxView: some View {
        ZStack {
            RoundedRectangle(cornerRadius: effectiveCornerRadius)
                .fill(checkboxBackgroundColor)
                .overlay(
                    RoundedRectangle(cornerRadius: effectiveCornerRadius)
                        .stroke(checkboxBorderColor, lineWidth: 1.5)
                )
                .frame(width: size.dimension, height: size.dimension)
            
            if isChecked {
                checkmarkView
                    .transition(.scale.combined(with: .opacity))
            }
        }
        .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isChecked)
    }
    
    // MARK: - Checkmark View

    private var checkmarkView: some View {
        Image(systemName: "checkmark")
            .font(.system(size: size.checkmarkSize, weight: .bold))
            .foregroundColor(checkmarkColor)
    }
    
    // MARK: - Label View

    private func labelView(_ text: String) -> some View {
        Text(text)
            .lexendRegular(size.labelFontSize)
            .foregroundColor(labelColor)
            .multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// MARK: - Convenience Initializers

extension CustomCheckbox {
    // Standard checkbox with label
    static func standard(
        _ label: String,
        isChecked: Binding<Bool>,
        size: CheckboxSize = .medium,
        onToggle: ((Bool) -> Void)? = nil
    ) -> CustomCheckbox {
        CustomCheckbox(
            isChecked: isChecked,
            label: label,
            size: size,
            style: .standard,
            onToggle: onToggle
        )
    }
    
    // Rounded checkbox
    static func rounded(
        _ label: String? = nil,
        isChecked: Binding<Bool>,
        size: CheckboxSize = .medium,
        onToggle: ((Bool) -> Void)? = nil
    ) -> CustomCheckbox {
        CustomCheckbox(
            isChecked: isChecked,
            label: label,
            size: size,
            style: .rounded,
            onToggle: onToggle
        )
    }
    
    // Minimal checkbox
    static func minimal(
        _ label: String? = nil,
        isChecked: Binding<Bool>,
        size: CheckboxSize = .medium,
        onToggle: ((Bool) -> Void)? = nil
    ) -> CustomCheckbox {
        CustomCheckbox(
            isChecked: isChecked,
            label: label,
            size: size,
            style: .minimal,
            onToggle: onToggle
        )
    }
    
    // Terms and conditions style
    static func terms(
        _ label: String,
        isChecked: Binding<Bool>,
        onToggle: ((Bool) -> Void)? = nil
    ) -> CustomCheckbox {
        CustomCheckbox(
            isChecked: isChecked,
            label: label,
            size: .small,
            style: .standard,
            spacing: 12,
            onToggle: onToggle
        )
    }
}

// MARK: - Checkbox Group Helper

struct CheckboxGroup<Data: Hashable, Content: View>: View {
    let data: [Data]
    @Binding var selectedItems: Set<Data>
    let content: (Data, Binding<Bool>) -> Content
    let spacing: CGFloat
    
    init(
        _ data: [Data],
        selectedItems: Binding<Set<Data>>,
        spacing: CGFloat = 12,
        @ViewBuilder content: @escaping (Data, Binding<Bool>) -> Content
    ) {
        self.data = data
        self._selectedItems = selectedItems
        self.spacing = spacing
        self.content = content
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: spacing) {
            ForEach(Array(data.enumerated()), id: \.element) { _, item in
                content(item, Binding(
                    get: { selectedItems.contains(item) },
                    set: { isSelected in
                        if isSelected {
                            selectedItems.insert(item)
                        } else {
                            selectedItems.remove(item)
                        }
                    }
                ))
            }
        }
    }
}

// MARK: - Preview

#if DEBUG
struct CustomCheckbox_Previews: PreviewProvider {
    static var previews: some View {
        PreviewContainer()
            .padding()
            .background(Color.appWhite)
            .previewDisplayName("Custom Checkboxes")
    }
}

private struct PreviewContainer: View {
    @State private var rememberMe = false
    @State private var termsAccepted = false
    @State private var notifications = true
    @State private var marketing = false
    @State private var analytics = true
    
    @State private var selectedFeatures: Set<String> = ["Feature 1"]
    @State private var selectedOptions: Set<CheckboxOption> = []
    
    var body: some View {
        ScrollView {
            VStack(spacing: 32) {
                // Header
                Text("Checkbox Components")
                    .h2()
                    .foregroundColor(.onSurface)
                
                // Basic Checkboxes
                sectionView("Basic Checkboxes") {
                    VStack(alignment: .leading, spacing: 16) {
                        CustomCheckbox.standard("Remember me", isChecked: $rememberMe)
                        
                        CustomCheckbox(
                            isChecked: $termsAccepted,
                            label: "I accept the terms and conditions and privacy policy"
                        )
                        
                        CustomCheckbox(
                            isChecked: $notifications,
                            label: "Enable push notifications"
                        )
                    }
                }
                
                // Different Sizes
                sectionView("Checkbox Sizes") {
                    VStack(alignment: .leading, spacing: 16) {
                        CustomCheckbox.standard("Small checkbox", isChecked: .constant(true), size: .small)
                        CustomCheckbox.standard("Medium checkbox", isChecked: .constant(true), size: .medium)
                        CustomCheckbox.standard("Large checkbox", isChecked: .constant(true), size: .large)
                    }
                }
                
                // Different Styles
                sectionView("Checkbox Styles") {
                    VStack(alignment: .leading, spacing: 16) {
                        CustomCheckbox.standard("Standard style", isChecked: .constant(true))
                        CustomCheckbox.rounded("Rounded style", isChecked: .constant(true))
                        CustomCheckbox.minimal("Minimal style", isChecked: .constant(true))
                    }
                }
                
                // Without Labels
                sectionView("Checkboxes without Labels") {
                    HStack(spacing: 20) {
                        CustomCheckbox(isChecked: .constant(false))
                        CustomCheckbox(isChecked: .constant(true))
                        CustomCheckbox(isChecked: .constant(true), style: .rounded)
                        CustomCheckbox(isChecked: .constant(false), style: .minimal)
                    }
                }
                
                // States
                sectionView("Checkbox States") {
                    VStack(alignment: .leading, spacing: 16) {
                        CustomCheckbox.standard("Normal unchecked", isChecked: .constant(false))
                        CustomCheckbox.standard("Normal checked", isChecked: .constant(true))
                        CustomCheckbox(
                            isChecked: .constant(false),
                            label: "Disabled unchecked",
                            isDisabled: true
                        )
                        CustomCheckbox(
                            isChecked: .constant(true),
                            label: "Disabled checked",
                            isDisabled: true
                        )
                    }
                }
                
                // Interactive Examples
                sectionView("Interactive Examples") {
                    VStack(alignment: .leading, spacing: 16) {
                        CustomCheckbox.standard("Marketing emails", isChecked: $marketing) { isChecked in
                            print("Marketing emails: \(isChecked)")
                        }
                        
                        CustomCheckbox.standard("Analytics tracking", isChecked: $analytics) { isChecked in
                            print("Analytics tracking: \(isChecked)")
                        }
                        
                        CustomCheckbox.terms("I agree to the terms of service and privacy policy", isChecked: $termsAccepted) { isChecked in
                            print("Terms accepted: \(isChecked)")
                        }
                    }
                }
                
                // Checkbox Group Example
                sectionView("Checkbox Group") {
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Select features:")
                            .headline()
                            .foregroundColor(.onSurface)
                        
                        CheckboxGroup(["Feature 1", "Feature 2", "Feature 3", "Feature 4"], selectedItems: $selectedFeatures) { feature, isSelected in
                            CustomCheckbox.standard(feature, isChecked: isSelected)
                        }
                        
                        Text("Selected: \(selectedFeatures.sorted().joined(separator: ", "))")
                            .caption()
                            .foregroundColor(.secondary)
                    }
                }
                
                // Complex Example
                sectionView("Settings Example") {
                    VStack(alignment: .leading, spacing: 20) {
                        Text("Notification Preferences")
                            .headline()
                            .foregroundColor(.onSurface)
                        
                        VStack(alignment: .leading, spacing: 16) {
                            CheckboxGroup(CheckboxOption.allCases, selectedItems: $selectedOptions) { option, isSelected in
                                VStack(alignment: .leading, spacing: 4) {
                                    CustomCheckbox(
                                        isChecked: isSelected,
                                        label: option.title,
                                        size: .medium
                                    )
                                    
                                    if !option.description.isEmpty {
                                        Text(option.description)
                                            .caption()
                                            .foregroundColor(.secondary)
                                            .padding(.leading, 28)
                                    }
                                }
                            }
                        }
                    }
                }
                
                // Current Values Display
                sectionView("Current Values") {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("State Values:")
                            .headline()
                            .foregroundColor(.onSurface)
                        
                        Group {
                            Text("Remember me: \(rememberMe ? "✓" : "✗")")
                            Text("Terms accepted: \(termsAccepted ? "✓" : "✗")")
                            Text("Notifications: \(notifications ? "✓" : "✗")")
                            Text("Marketing: \(marketing ? "✓" : "✗")")
                            Text("Analytics: \(analytics ? "✓" : "✗")")
                        }
                        .caption()
                        .foregroundColor(.secondary)
                    }
                    .padding()
                    .background(Color.surface)
                    .cornerRadius(8)
                }
            }
        }
    }
    
    // MARK: - Section Helper

    private func sectionView<Content: View>(
        _ title: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(title)
                .headline()
                .foregroundColor(.onSurface)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            content()
        }
    }
}

// MARK: - Example Data Model

private enum CheckboxOption: String, CaseIterable, Hashable {
    case pushNotifications = "push"
    case emailUpdates = "email"
    case smsAlerts = "sms"
    case weeklyDigest = "digest"
    
    var title: String {
        switch self {
        case .pushNotifications:
            return "Push Notifications"
        case .emailUpdates:
            return "Email Updates"
        case .smsAlerts:
            return "SMS Alerts"
        case .weeklyDigest:
            return "Weekly Digest"
        }
    }
    
    var description: String {
        switch self {
        case .pushNotifications:
            return "Receive instant notifications on your device"
        case .emailUpdates:
            return "Get updates delivered to your email inbox"
        case .smsAlerts:
            return "Receive important alerts via SMS"
        case .weeklyDigest:
            return "Weekly summary of your activity"
        }
    }
}
#endif
