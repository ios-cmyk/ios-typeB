import SwiftUI

struct LoginView: View {
    @StateObject private var sessionManager = SessionManager.shared
    @EnvironmentObject var toastManager: ToastManager
    @State private var showRegister = false

    var body: some View {
        NavigationStack {
            GeometryReader { _ in
                VStack(spacing: 0) {
                    LoginHeader()

                    ScrollView {
                        LoginForm(
                            sessionManager: sessionManager,
                            onGoogleLogin: {
                                print("Google login tapped")

                                toastManager.showInfo(
                                    title: "Google Login",
                                    message: "Redirecting to Google..."
                                )
                            },
                            onSignUp: {
                                print("Sign up tapped")
                                showRegister = true
                            },
                            onForgotPassword: {
                                toastManager.showWarning(
                                    title: "Reset Link Sent",
                                    message: "Check your email for password reset instructions"
                                )
                            }
                        )
                        .padding(.top, 32)
                    }
                }
            }
            .navigationDestination(isPresented: $showRegister) {
                SignUpView()
            }
            .navigationBarHidden(true)
        }
        .ignoresSafeArea(.all, edges: .top)
        .onChange(of: sessionManager.isAuthenticated) { _, isAuthenticated in
            if isAuthenticated {
                showRegister = false
            }
        }
    }
}
