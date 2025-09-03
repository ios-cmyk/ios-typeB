//
//  TextFieldType.swift
//  typeB
//
//  Created by Vehan Hemsara on 31/08/2025.
//

import SwiftUI

enum TextFieldType: CaseIterable {
    case text
    case email
    case password
    case phone
    
    var keyboardType: UIKeyboardType {
        switch self {
        case .text:
            return .default
        case .email:
            return .emailAddress
        case .password:
            return .default
        case .phone:
            return .phonePad
        }
    }
    
    var contentType: UITextContentType? {
        switch self {
        case .text:
            return nil
        case .email:
            return .emailAddress
        case .password:
            return .password
        case .phone:
            return .telephoneNumber
        }
    }
    
    var autocapitalization: TextInputAutocapitalization {
        switch self {
        case .text:
            return .never
        case .email, .password:
            return .never
        case .phone:
            return .never
        }
    }
}

struct CustomTextField: View {
    let placeholder: String
    let type: TextFieldType
    @Binding var text: String
    let errorMessage: String?
    let isRequired: Bool
    
    @State private var isSecured: Bool = true
    @FocusState private var isFocused: Bool
    
    private var hasError: Bool {
        errorMessage != nil && !errorMessage!.isEmpty
    }
    
    private var borderColor: Color {
        if hasError {
            return .critical
        } else if isFocused {
            return .primary1
        } else {
            return .line
        }
    }
    
    private var showPasswordToggle: Bool {
        type == .password && !text.isEmpty
    }
    
    init(
        placeholder: String,
        type: TextFieldType = .text,
        text: Binding<String>,
        errorMessage: String? = nil,
        isRequired: Bool = false
    ) {
        self.placeholder = placeholder
        self.type = type
        self._text = text
        self.errorMessage = errorMessage
        self.isRequired = isRequired
    }
    
    // MARK: - Body

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ZStack(alignment: .trailing) {
                textFieldView
                
                if showPasswordToggle {
                    passwordToggleButton
                }
            }
            
            // Error Message
            if hasError {
                errorMessageView
            }
        }
    }
    
    // MARK: - TextField View

    private var textFieldView: some View {
        Group {
            if type == .password && isSecured {
                SecureField(placeholderText, text: $text)
                    .textFieldModifier(
                        borderColor: borderColor,
                        keyboardType: type.keyboardType,
                        contentType: type.contentType,
                        autocapitalization: type.autocapitalization,
                        focused: $isFocused
                    )
            } else {
                TextField(placeholderText, text: $text)
                    .textFieldModifier(
                        borderColor: borderColor,
                        keyboardType: type.keyboardType,
                        contentType: type.contentType,
                        autocapitalization: type.autocapitalization,
                        focused: $isFocused
                    )
            }
        }
    }
    
    // MARK: - Password Toggle Button

    private var passwordToggleButton: some View {
        Button(action: {
            withAnimation(.easeInOut(duration: 0.2)) {
                isSecured.toggle()
            }
        }) {
            Image(systemName: isSecured ? "eye.slash" : "eye")
                .foregroundColor(.secondary)
                .frame(width: 24, height: 24)
        }
        .padding(.trailing, 16)
    }
    
    // MARK: - Error Message View

    private var errorMessageView: some View {
        HStack(spacing: 6) {
            Image(systemName: "exclamationmark.circle.fill")
                .foregroundColor(.critical)
                .caption()
            
            Text(errorMessage ?? "")
                .caption()
                .foregroundColor(.critical)
            
            Spacer()
        }
    }
    
    private var placeholderText: String {
        isRequired ? "\(placeholder) *" : placeholder
    }
}

private struct TextFieldModifier: ViewModifier {
    let borderColor: Color
    let keyboardType: UIKeyboardType
    let contentType: UITextContentType?
    let autocapitalization: TextInputAutocapitalization
    @FocusState.Binding var focused: Bool
    
    func body(content: Content) -> some View {
        content
            .bodyText()
            .foregroundColor(.onSurface)
            .padding(.horizontal, 16)
            .padding(.vertical, 18)
            .background(Color.surface)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(borderColor, lineWidth: 1)
            )
            .cornerRadius(12)
            .keyboardType(keyboardType)
            .textContentType(contentType)
            .textInputAutocapitalization(autocapitalization)
            .autocorrectionDisabled()
            .focused($focused)
            .animation(.easeInOut(duration: 0.2), value: borderColor)
    }
}

private extension View {
    func textFieldModifier(
        borderColor: Color,
        keyboardType: UIKeyboardType,
        contentType: UITextContentType?,
        autocapitalization: TextInputAutocapitalization,
        focused: FocusState<Bool>.Binding
    ) -> some View {
        modifier(TextFieldModifier(
            borderColor: borderColor,
            keyboardType: keyboardType,
            contentType: contentType,
            autocapitalization: autocapitalization,
            focused: focused
        ))
    }
}

// MARK: -  Extensions

extension CustomTextField {
    static func validateEmail(_ email: String) -> String? {
        let emailRegex = "^[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}$"
        let emailPredicate = NSPredicate(format: "SELF MATCHES %@", emailRegex)
        return emailPredicate.evaluate(with: email) ? nil : "Please enter a valid email address"
    }
    
    static func validatePassword(_ password: String) -> String? {
        if password.isEmpty {
            return "Password is required"
        }
        if password.count < 8 {
            return "Password must be at least 8 characters"
        }
        return nil
    }
    
    static func validatePhone(_ phone: String) -> String? {
        let phoneRegex = "^[+]?[0-9]{10,15}$"
        let phonePredicate = NSPredicate(format: "SELF MATCHES %@", phoneRegex)
        return phonePredicate.evaluate(with: phone) ? nil : "Please enter a valid phone number"
    }
    
    static func validateRequired(_ text: String, fieldName: String) -> String? {
        return text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            ? "\(fieldName) is required"
            : nil
    }
}

#if DEBUG
struct CustomTextField_Previews: PreviewProvider {
    static var previews: some View {
        PreviewContainer()
            .padding()
            .background(Color.appWhite)
            .previewDisplayName("Custom TextFields")
    }
}

private struct PreviewContainer: View {
    @State private var emailText = ""
    @State private var passwordText = ""
    @State private var phoneText = ""
    @State private var textText = ""
    
    @State private var emailError: String? = nil
    @State private var passwordError: String? = nil
    @State private var phoneError: String? = nil
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                Text("TextField Components")
                    .h2()
                    .foregroundColor(.onSurface)
                
                VStack(spacing: 16) {
                    CustomTextField(
                        placeholder: "Email Address",
                        type: .email,
                        text: $emailText,
                        errorMessage: emailError,
                        isRequired: true
                    )
                    .onChange(of: emailText) { _, newValue in
                        emailError = CustomTextField.validateEmail(newValue)
                    }
                    
                    CustomTextField(
                        placeholder: "Password",
                        type: .password,
                        text: $passwordText,
                        errorMessage: passwordError,
                        isRequired: true
                    )
                    .onChange(of: passwordText) { _, newValue in
                        passwordError = CustomTextField.validatePassword(newValue)
                    }
                    
                    CustomTextField(
                        placeholder: "Phone Number",
                        type: .phone,
                        text: $phoneText,
                        errorMessage: phoneError
                    )
                    .onChange(of: phoneText) { _, newValue in
                        phoneError = CustomTextField.validatePhone(newValue)
                    }
                    
                    CustomTextField(
                        placeholder: "Full Name",
                        type: .text,
                        text: $textText
                    )
                    
                    Group {
                        CustomTextField(
                            placeholder: "Email with Error",
                            type: .email,
                            text: .constant("invalid-email"),
                            errorMessage: "Please enter a valid email address",
                            isRequired: true
                        )
                        
                        CustomTextField(
                            placeholder: "Password with Error",
                            type: .password,
                            text: .constant("123"),
                            errorMessage: "Password must be at least 8 characters",
                            isRequired: true
                        )
                    }
                }
            }
        }
    }
}
#endif
