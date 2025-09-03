import SwiftUI

class LoginFormState: ObservableObject {
    @Published var email: String = ""
    @Published var password: String = ""
    @Published var rememberMe: Bool = false
    
    @Published var emailError: String? = nil
    @Published var passwordError: String? = nil
    @Published var generalError: String? = nil
    @Published var showAlert: Bool = false
    
    func validateForm() -> Bool {
        var isValid = true
        
        passwordError = CustomTextField.validatePassword(password)
        if passwordError != nil { isValid = false }
        
        return isValid
    }
    
    func clearErrors() {
        emailError = nil
        passwordError = nil
        generalError = nil
        showAlert = false
    }
    
    func showError(_ message: String) {
        generalError = message
        showAlert = true
    }
    
    func reset() {
        email = ""
        password = ""
        rememberMe = false
        clearErrors()
    }
}

struct LoginForm: View {
    // MARK: - Properties
    
    @StateObject private var formState = LoginFormState()
    @ObservedObject var sessionManager: SessionManager
    
    let onGoogleLogin: () -> Void
    let onSignUp: () -> Void
    let onForgotPassword: () -> Void
    
    // MARK: - Body

    var body: some View {
        VStack(spacing: 24) {
            Text("Welcome Back")
                .h2()
                .foregroundColor(.onSurface)
                .lineLimit(nil)
                .multilineTextAlignment(.leading)
            
            formFieldsView
            
            actionsRowView
            
            loginButtonView
            
            dividerView
            
            googleLoginView
            
            signUpLinkView
            
            Spacer(minLength: 40)
        }
        .padding(.horizontal, 24)
        .background(Color.appWhite)
        .onChange(of: formState.email) { _, _ in
            formState.emailError = nil
            if formState.showAlert {
                formState.clearErrors()
            }
        }
        .onChange(of: formState.password) { _, _ in
            formState.passwordError = nil
            if formState.showAlert {
                formState.clearErrors()
            }
        }
        .onChange(of: sessionManager.isAuthenticated) { _, isAuthenticated in
            if isAuthenticated {
                formState.reset()
            }
        }
        .alert("Login Error", isPresented: $formState.showAlert) {
            Button("OK") {
                formState.clearErrors()
            }
        } message: {
            Text(formState.generalError ?? "Unknown error")
        }
    }
    
    // MARK: - Form Fields

    private var formFieldsView: some View {
        VStack(spacing: 16) {
            CustomTextField(
                placeholder: "Email Address",
                type: .text,
                text: $formState.email,
                errorMessage: formState.emailError,
                isRequired: true
            )
            .disabled(sessionManager.isLoading)
            
            CustomTextField(
                placeholder: "Password",
                type: .password,
                text: $formState.password,
                errorMessage: formState.passwordError,
                isRequired: true
            )
            .disabled(sessionManager.isLoading)
        }
    }
    
    // MARK: - Actions Row

    private var actionsRowView: some View {
        HStack {
            CustomCheckbox.standard("Remember me", isChecked: $formState.rememberMe) { isChecked in
                print("Remember me toggled: \(isChecked)")
            }
            .disabled(sessionManager.isLoading)
            
            Spacer()
            
            Button(action: onForgotPassword) {
                Text("Forgot password?")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.primary1)
            }
            .disabled(sessionManager.isLoading)
        }
    }
    
    // MARK: - Login Button

    private var loginButtonView: some View {
        CustomButton.primary(
            "Login",
            state: sessionManager.isLoading ? .loading : .normal
        ) {
            handleLogin()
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
    
    // MARK: - Google Login

    private var googleLoginView: some View {
        CustomButton.social(
            "Login with Google",
            icon: "google_icon",
            state: sessionManager.isLoading ? .disabled : .normal
        ) {
            onGoogleLogin()
        }
    }
    
    // MARK: - Sign Up Link

    private var signUpLinkView: some View {
        HStack(spacing: 4) {
            Text("Not a member?")
                .font(.system(size: 14, weight: .regular))
                .foregroundColor(.secondary)
            
            Button(action: onSignUp) {
                Text("Sign up")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.primary1)
            }
        }
        .disabled(sessionManager.isLoading)
    }
    
    // MARK: - Login Handler

    private func handleLogin() {
        formState.clearErrors()
        
        guard formState.validateForm() else {
            return
        }
        
        Task {
            do {
                try await sessionManager.login(email: formState.email, password: formState.password)
                
                if !sessionManager.isAuthenticated {
                    formState.showError("Login failed. Please try again.")
                }
            } catch {
                if let apiError = error as? ApiError {
                    formState.showError(apiError.message)
                } else {
                    formState.showError("An unexpected error occurred. Please try again.")
                }
            }
        }
    }
}
