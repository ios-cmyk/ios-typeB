import Foundation
import SwiftUI

@MainActor
class AuthViewModel: ObservableObject {
    @Published var email = ""
    @Published var password = ""
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var showAlert = false

    private let session = SessionManager.shared

    // MARK: - Login

    func login() async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            try await session.login(email: email, password: password)

            if !session.isAuthenticated {
                errorMessage = "Login failed. Please try again."
                showAlert = true
            }
        } catch {
            if let apiError = error as? ApiError {
                errorMessage = apiError.message
            } else {
                errorMessage = "An unexpected error occurred. Please try again."
            }
            showAlert = true
        }
    }

    func clearError() {
        errorMessage = nil
        showAlert = false
    }
}
