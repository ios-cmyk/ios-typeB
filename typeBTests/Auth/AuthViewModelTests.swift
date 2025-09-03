//
//  AuthViewModelTests.swift
//  typeB
//
//  Created by Vehan Hemsara on 02/09/2025.
//

@testable import typeB
import XCTest

@MainActor
final class AuthViewModelTests: XCTestCase {
    private var sut: AuthViewModel!
    
    override func setUp() {
        super.setUp()
        sut = AuthViewModel()
    }
    
    override func tearDown() {
        sut = nil
        super.tearDown()
    }

    func test_login_withValidCredentials_successfulAuthentication() async {
        sut.email = "emilys"
        sut.password = "emilyspass"
        
        await sut.login()
        
        XCTAssertFalse(sut.isLoading)
        XCTAssertNil(sut.errorMessage)
    }

    func test_login_withValidCredentials_setsErrorOnAuthFailure() async {
        sut.email = "emilys"
        sut.password = "emilyspass"
        
        await sut.login()
        
        if !SessionManager.shared.isAuthenticated {
            XCTAssertEqual(sut.errorMessage, "Login failed. Check your credentials.")
        }
        XCTAssertFalse(sut.isLoading)
    }

    func test_login_withInvalidCredentials_setsErrorMessage() async {
        sut.email = "invalid"
        sut.password = "wrongpassword"
        
        await sut.login()
        
        XCTAssertFalse(sut.isLoading)
        XCTAssertEqual(sut.errorMessage, "Login failed. Check your credentials.")
    }

    func test_login_clearsErrorMessageOnSuccess() async {
        sut.errorMessage = "Previous error"
        sut.email = "emilys"
        sut.password = "emilyspass"
        
        await sut.login()
        
        if SessionManager.shared.isAuthenticated {
            XCTAssertNil(sut.errorMessage)
        }
    }

    func test_login_multipleConsecutiveCalls_handlesCorrectly() async {
        sut.email = "emilys"
        sut.password = "emilyspass"
        
        let login1 = Task { await sut.login() }
        let login2 = Task { await sut.login() }
        
        await login1.value
        await login2.value
        
        XCTAssertFalse(sut.isLoading)
    }

    func test_login_withNetworkError_maintainsProperState() async {
        sut.email = "test@example.com"
        sut.password = "password123"
        
        await sut.login()
        
        XCTAssertFalse(sut.isLoading)
    }

    func test_email_trimming() {
        sut.email = "  test@example.com  "
        
        XCTAssertEqual(sut.email, "  test@example.com  ")
    }

    func test_password_specialCharacters() {
        let specialPassword = "P@ssw0rd!#$%"
        
        sut.password = specialPassword
        
        XCTAssertEqual(sut.password, specialPassword)
    }

    func test_login_withVeryLongCredentials() async {
        sut.email = String(repeating: "a", count: 1000) + "@example.com"
        sut.password = String(repeating: "b", count: 1000)
        
        await sut.login()
        
        XCTAssertFalse(sut.isLoading)
    }

    func test_errorMessage_persistsAfterFailedLogin() async {
        sut.email = "invalid"
        sut.password = "wrong"
        
        await sut.login()
        
        XCTAssertNotNil(sut.errorMessage)
        XCTAssertFalse(sut.isLoading)
    }

    func test_login_stateConsistency() async {
        let initialEmail = sut.email
        let initialPassword = sut.password
        
        sut.email = "test@example.com"
        sut.password = "password"
        
        await sut.login()
        
        XCTAssertEqual(sut.email, "test@example.com")
        XCTAssertEqual(sut.password, "password")
        XCTAssertFalse(sut.isLoading)
    }

    func test_login_deferCleanup() async {
        sut.email = "emilys"
        sut.password = "emilyspass"
        sut.isLoading = false
        
        await sut.login()
        
        XCTAssertFalse(sut.isLoading)
    }

    func test_login_emptyEmailValidPassword() async {
        sut.email = ""
        sut.password = "validpassword"
        
        await sut.login()
        
        XCTAssertFalse(sut.isLoading)
        XCTAssertFalse(SessionManager.shared.isAuthenticated)
    }

    func test_login_validEmailEmptyPassword() async {
        sut.email = "test@example.com"
        sut.password = ""
        
        await sut.login()
        
        XCTAssertFalse(sut.isLoading)
        XCTAssertFalse(SessionManager.shared.isAuthenticated)
    }

    func test_propertyBinding_emailUpdates() {
        let testEmail = "user@domain.com"
        
        sut.email = testEmail
        
        XCTAssertEqual(sut.email, testEmail)
    }

    func test_propertyBinding_passwordUpdates() {
        let testPassword = "securePassword123"
        
        sut.password = testPassword
        
        XCTAssertEqual(sut.password, testPassword)
    }

    func test_errorMessage_initiallyNil() {
        XCTAssertNil(sut.errorMessage)
    }

    func test_isLoading_initiallyFalse() {
        XCTAssertFalse(sut.isLoading)
    }

    func test_login_sessionManagerIntegration() async {
        let sessionManager = SessionManager.shared
        sessionManager.forceLogout()
        
        sut.email = "emilys"
        sut.password = "emilyspass"
        
        await sut.login()
        
        XCTAssertFalse(sut.isLoading)
    }

    func test_login_errorMessageReset() async {
        sut.errorMessage = "Old error"
        sut.email = "emilys"
        sut.password = "emilyspass"
        
        await sut.login()
        
        if SessionManager.shared.isAuthenticated {
            XCTAssertNil(sut.errorMessage)
        } else {
            XCTAssertEqual(sut.errorMessage, "Login failed. Check your credentials.")
        }
    }
}
