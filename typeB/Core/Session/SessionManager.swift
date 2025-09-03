//
//  SessionManager.swift
//  typeB
//
//  Created by Vehan Hemsara on 02/09/2025.
//

import Foundation
import SwiftUI

@MainActor
class SessionManager: ObservableObject {
    static let shared = SessionManager()
    
    @Published var isAuthenticated: Bool = false
    @Published var currentUser: User?
    @Published var isLoading: Bool = false
    @Published var isInitializing: Bool = true

    let userRepository: UserRepositoryProtocol
    let tokenManager = TokenManager.shared
    
    private init(userRepository: UserRepositoryProtocol = UserRepository()) {
        self.userRepository = userRepository
        checkInitialAuthState()
    }
    
    private func checkInitialAuthState() {
        let hasToken = tokenManager.hasValidToken()
        print("🔍 Token check result: \(hasToken)")
        
        if hasToken {
            print("✅ Token found, will verify with server")
            
            Task {
                await fetchCurrentUser()
            }
        } else {
            isAuthenticated = false
            isInitializing = false
            print("❌ No token, not authenticated")
        }
    }
    
    func login(email: String, password: String) async throws {
        isLoading = true
        defer { isLoading = false }
        
        do {
            let loginResponse = try await userRepository.login(email: email, password: password)
            
            tokenManager.saveTokens(
                accessToken: loginResponse.accessToken,
                refreshToken: loginResponse.refreshToken
            )
            
            isAuthenticated = true
            currentUser = loginResponse.user
            print("🔐 Login successful - isAuthenticated: \(isAuthenticated)")
            
        } catch {
            print("Login failed: \(error)")
            
            throw error
        }
    }

    func fetchCurrentUser() async {
        isInitializing = true
        
        do {
            currentUser = try await userRepository.fetchCurrentUser()
            print("✅ User loaded successfully: \(currentUser?.email ?? "Unknown")")
            
            if currentUser != nil {
                isAuthenticated = true
                print("✅ User fetched successfully - isAuthenticated: \(isAuthenticated)")
            }
            
        } catch {
            print("❌ Failed to fetch user: \(error)")
            
            if let apiError = error as? ApiError {
                print("API Error - Status: \(apiError.status), Message: \(apiError.message)")
                
                if apiError.status == .unauthorized {
                    print("🔐 Token expired, logging out...")
                    forceLogout()
                } else {
                    isAuthenticated = false
                }
            } else {
                isAuthenticated = false
            }
        }
        
        isInitializing = false
        print("🏁 fetchCurrentUser completed - isAuthenticated: \(isAuthenticated), isInitializing: \(isInitializing)")
    }

    func logout() {
        performLocalLogout()
    }
    
    func forceLogout() {
        performLocalLogout()
    }
    
    private func performLocalLogout() {
        tokenManager.clearTokens()
        isAuthenticated = false
        currentUser = nil
        isInitializing = false
        print("🧹 Logout completed - isAuthenticated: \(isAuthenticated)")
    }
}
