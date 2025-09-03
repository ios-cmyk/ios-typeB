
import SwiftUI

// MARK: - Sign Up Form State

class SignUpFormState: ObservableObject {
    @Published var fullName: String = ""
    @Published var email: String = ""
    @Published var password: String = ""
    @Published var confirmPassword: String = ""
    
    @Published var fullNameError: String? = nil
    @Published var emailError: String? = nil
    @Published var passwordError: String? = nil
    @Published var confirmPasswordError: String? = nil
    @Published var termsError: String? = nil
    @Published var generalError: String? = nil
    @Published var isLoading: Bool = false
    
    // MARK: - Validation

    func validateForm() -> Bool {
        var isValid = true
        
        fullNameError = CustomTextField.validateRequired(fullName, fieldName: "Full name")
        if fullNameError == nil && fullName.trimmingCharacters(in: .whitespacesAndNewlines).count < 2 {
            fullNameError = "Full name must be at least 2 characters"
        }
        if fullNameError != nil { isValid = false }
        
        // Email validation
        emailError = CustomTextField.validateEmail(email)
        if emailError != nil { isValid = false }
        
        // Password validation
        passwordError = CustomTextField.validatePassword(password)
        if passwordError != nil { isValid = false }
        
        // Confirm password validation
        if confirmPassword.isEmpty {
            confirmPasswordError = "Please confirm your password"
            isValid = false
        } else if password != confirmPassword {
            confirmPasswordError = "Passwords do not match"
            isValid = false
        }
        
        return isValid
    }
    
    func clearErrors() {
        fullNameError = nil
        emailError = nil
        passwordError = nil
        confirmPasswordError = nil
        termsError = nil
        generalError = nil
    }
    
    func reset() {
        fullName = ""
        email = ""
        password = ""
        confirmPassword = ""
        
        isLoading = false
        clearErrors()
    }
}

// MARK: - Sign Up Form Component

struct SignUpForm: View {
    // MARK: - Properties
    
    @StateObject private var formState = SignUpFormState()
    
    let onGoogleSignUp: () -> Void
    let onLogin: () -> Void
    
    // MARK: - Body

    var body: some View {
        VStack(spacing: 24) {
            Text("Create Account")
                .h2()
                .foregroundColor(.onSurface)
                .lineLimit(nil)
                .multilineTextAlignment(.leading)
            
            formFieldsView
            
            signUpButtonView
            
            dividerView
            
            googleSignUpView
            
            loginLinkView
            
            Spacer(minLength: 40)
        }
        .padding(.horizontal, 24)
        .background(Color.appWhite)
        .onChange(of: formState.fullName) { _, _ in
            formState.fullNameError = nil
            formState.generalError = nil
        }
        .onChange(of: formState.email) { _, _ in
            formState.emailError = nil
            formState.generalError = nil
        }
        .onChange(of: formState.password) { _, _ in
            formState.passwordError = nil
            formState.generalError = nil
        }
        .onChange(of: formState.confirmPassword) { _, _ in
            formState.confirmPasswordError = nil
            formState.generalError = nil
        }
    }
    
    // MARK: - Form Fields

    private var formFieldsView: some View {
        VStack(spacing: 16) {
            CustomTextField(
                placeholder: "Full Name",
                type: .text,
                text: $formState.fullName,
                errorMessage: formState.fullNameError,
                isRequired: true
            )
            .disabled(formState.isLoading)
            
            CustomTextField(
                placeholder: "Email Address",
                type: .email,
                text: $formState.email,
                errorMessage: formState.emailError,
                isRequired: true
            )
            .disabled(formState.isLoading)
            
            CustomTextField(
                placeholder: "Password",
                type: .password,
                text: $formState.password,
                errorMessage: formState.passwordError,
                isRequired: true
            )
            .disabled(formState.isLoading)
            
            CustomTextField(
                placeholder: "Confirm Password",
                type: .password,
                text: $formState.confirmPassword,
                errorMessage: formState.confirmPasswordError,
                isRequired: true
            )
            .disabled(formState.isLoading)
            
            if let generalError = formState.generalError {
                HStack(spacing: 8) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .foregroundColor(.critical)
                        .font(.caption)
                    
                    Text(generalError)
                        .font(.caption)
                        .foregroundColor(.critical)
                    
                    Spacer()
                }
                .padding(.top, 4)
            }
        }
    }
    
    // MARK: - Sign Up Button

    private var signUpButtonView: some View {
        CustomButton.primary(
            "Create Account",
            state: formState.isLoading ? .loading : .normal
        ) {
            handleSignUp()
        }
    }
    
    // MARK: - Divider

    private var dividerView: some View {
        HStack {
            Rectangle()
                .fill(Color.line)
                .frame(height: 1)
            
            Text("or")
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.secondary)
                .padding(.horizontal, 16)
            
            Rectangle()
                .fill(Color.line)
                .frame(height: 1)
        }
        .padding(.vertical, 8)
    }
    
    // MARK: - Google Sign Up

    private var googleSignUpView: some View {
        CustomButton.social(
            "Sign up with Google",
            icon: "google_icon",
            state: formState.isLoading ? .disabled : .normal
        ) {
            onGoogleSignUp()
        }
    }
    
    // MARK: - Login Link

    private var loginLinkView: some View {
        HStack(spacing: 4) {
            Text("Already have an account?")
                .font(.system(size: 14, weight: .regular))
                .foregroundColor(.secondary)
            
            Button(action: onLogin) {
                Text("Log in")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.primary1)
            }
            .disabled(formState.isLoading)
        }
    }
    
    // MARK: - Sign Up Handler

    private func handleSignUp() {
        formState.clearErrors()
        
        guard formState.validateForm() else {
            return
        }
        
        formState.isLoading = true
        
        Task {
            try await Task.sleep(nanoseconds: 2_000_000_000) // 2 seconds
            
            await MainActor.run {
                let isSuccess = Bool.random()
                
                if isSuccess {
                    print("Sign up successful!")
                    
                    formState.reset()
                } else {
                    formState.generalError = "Registration failed. Please try again."
                    formState.isLoading = false
                }
            }
        }
    }
}
