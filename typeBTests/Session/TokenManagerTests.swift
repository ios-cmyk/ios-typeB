//
//  TokenManagerTests.swift
//  typeBTests
//
//  Created by Vehan Hemsara on 02/09/2025.
//

import Security
@testable import typeB
import XCTest

class TokenManagerTests: XCTestCase {
    private var tokenManager: TokenManager!
    private let testService = "com.typeB.app.test"
    
    override func setUp() {
        super.setUp()
        tokenManager = TokenManager.shared
        // Clean up any existing test tokens
        clearAllTestTokens()
    }
    
    override func tearDown() {
        // Clean up after each test
        clearAllTestTokens()
        tokenManager = nil
        super.tearDown()
    }
    
    // Helper method to clean up keychain for testing
    private func clearAllTestTokens() {
        tokenManager.clearTokens()
        
        // Also clear any tokens that might stored with different service names
        let keysToClean = ["access_token", "refresh_token"]
        let servicesToClean = [
            Bundle.main.bundleIdentifier ?? "com.typeB.app",
            testService,
            "com.typeB.app"
        ]
        
        for service in servicesToClean {
            for key in keysToClean {
                let query: [String: Any] = [
                    kSecClass as String: kSecClassGenericPassword,
                    kSecAttrService as String: service,
                    kSecAttrAccount as String: key
                ]
                SecItemDelete(query as CFDictionary)
            }
        }
    }
    
    // MARK: - Save Tokens Tests
    
    func test_saveTokens_withValidTokens_savesTokensSuccessfully() {
        // Given
        let accessToken = "valid_access_token_123"
        let refreshToken = "valid_refresh_token_456"
        
        // When
        tokenManager.saveTokens(accessToken: accessToken, refreshToken: refreshToken)
        
        // Then
        XCTAssertEqual(tokenManager.getAccessToken(), accessToken)
        XCTAssertEqual(tokenManager.getRefreshToken(), refreshToken)
    }
    
    func test_saveTokens_withEmptyTokens_savesEmptyTokensSuccessfully() {
        // Given
        let accessToken = ""
        let refreshToken = ""
        
        // When
        tokenManager.saveTokens(accessToken: accessToken, refreshToken: refreshToken)
        
        // Then
        XCTAssertEqual(tokenManager.getAccessToken(), "")
        XCTAssertEqual(tokenManager.getRefreshToken(), "")
    }
    
    func test_saveTokens_withLongTokens_savesLongTokensSuccessfully() {
        // Given
        let accessToken = String(repeating: "a", count: 1000)
        let refreshToken = String(repeating: "r", count: 1000)
        
        // When
        tokenManager.saveTokens(accessToken: accessToken, refreshToken: refreshToken)
        
        // Then
        XCTAssertEqual(tokenManager.getAccessToken(), accessToken)
        XCTAssertEqual(tokenManager.getRefreshToken(), refreshToken)
    }
    
    func test_saveTokens_withSpecialCharacters_savesSpecialCharactersSuccessfully() {
        // Given
        let accessToken = "token_with_special_chars!@#$%^&*()_+-=[]{}|;:,.<>?"
        let refreshToken = "refresh_token_with_unicode_émojis_🚀_test"
        
        // When
        tokenManager.saveTokens(accessToken: accessToken, refreshToken: refreshToken)
        
        // Then
        XCTAssertEqual(tokenManager.getAccessToken(), accessToken)
        XCTAssertEqual(tokenManager.getRefreshToken(), refreshToken)
    }
    
    func test_saveTokens_overwriteExistingTokens_replacesTokensSuccessfully() {
        // Given
        let oldAccessToken = "old_access_token"
        let oldRefreshToken = "old_refresh_token"
        let newAccessToken = "new_access_token"
        let newRefreshToken = "new_refresh_token"
        
        // When
        tokenManager.saveTokens(accessToken: oldAccessToken, refreshToken: oldRefreshToken)
        tokenManager.saveTokens(accessToken: newAccessToken, refreshToken: newRefreshToken)
        
        // Then
        XCTAssertEqual(tokenManager.getAccessToken(), newAccessToken)
        XCTAssertEqual(tokenManager.getRefreshToken(), newRefreshToken)
        XCTAssertNotEqual(tokenManager.getAccessToken(), oldAccessToken)
        XCTAssertNotEqual(tokenManager.getRefreshToken(), oldRefreshToken)
    }
    
    func test_saveTokens_withJWTLikeTokens_savesComplexTokensSuccessfully() {
        // Given
        let accessToken = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJzdWIiOiIxMjM0NTY3ODkwIiwibmFtZSI6IkpvaG4gRG9lIiwiaWF0IjoxNTE2MjM5MDIyfQ.SflKxwRJSMeKKF2QT4fwpMeJf36POk6yJV_adQssw5c"
        let refreshToken = "def50200f3a6b4c2d8e9c7b1a5d3f8e2c4b6d9e8f7a3c5b2d4e6f8a9c1b3d5f7e9"
        
        // When
        tokenManager.saveTokens(accessToken: accessToken, refreshToken: refreshToken)
        
        // Then
        XCTAssertEqual(tokenManager.getAccessToken(), accessToken)
        XCTAssertEqual(tokenManager.getRefreshToken(), refreshToken)
    }
    
    // MARK: - Get Token Tests
    
    func test_getAccessToken_withExistingToken_returnsCorrectToken() {
        // Given
        let expectedToken = "stored_access_token"
        tokenManager.saveTokens(accessToken: expectedToken, refreshToken: "refresh")
        
        // When
        let retrievedToken = tokenManager.getAccessToken()
        
        // Then
        XCTAssertEqual(retrievedToken, expectedToken)
        XCTAssertNotNil(retrievedToken)
    }
    
    func test_getAccessToken_withNoStoredToken_returnsNil() {
        // Given - ensure no tokens are stored
        tokenManager.clearTokens()
        
        // When
        let retrievedToken = tokenManager.getAccessToken()
        
        // Then
        XCTAssertNil(retrievedToken)
    }
    
    func test_getRefreshToken_withExistingToken_returnsCorrectToken() {
        // Given
        let expectedToken = "stored_refresh_token"
        tokenManager.saveTokens(accessToken: "access", refreshToken: expectedToken)
        
        // When
        let retrievedToken = tokenManager.getRefreshToken()
        
        // Then
        XCTAssertEqual(retrievedToken, expectedToken)
        XCTAssertNotNil(retrievedToken)
    }
    
    func test_getRefreshToken_withNoStoredToken_returnsNil() {
        // Given - ensure no tokens are stored
        tokenManager.clearTokens()
        
        // When
        let retrievedToken = tokenManager.getRefreshToken()
        
        // Then
        XCTAssertNil(retrievedToken)
    }
    
    func test_getAccessToken_afterClearingTokens_returnsNil() {
        // Given
        tokenManager.saveTokens(accessToken: "test_access", refreshToken: "test_refresh")
        XCTAssertNotNil(tokenManager.getAccessToken()) // Verify token was saved
        
        // When
        tokenManager.clearTokens()
        let retrievedToken = tokenManager.getAccessToken()
        
        // Then
        XCTAssertNil(retrievedToken)
    }
    
    func test_getRefreshToken_afterClearingTokens_returnsNil() {
        // Given
        tokenManager.saveTokens(accessToken: "test_access", refreshToken: "test_refresh")
        XCTAssertNotNil(tokenManager.getRefreshToken()) // Verify token was saved
        
        // When
        tokenManager.clearTokens()
        let retrievedToken = tokenManager.getRefreshToken()
        
        // Then
        XCTAssertNil(retrievedToken)
    }
    
    // MARK: - Clear Tokens Tests
    
    func test_clearTokens_withExistingTokens_removesAllTokensSuccessfully() {
        // Given
        tokenManager.saveTokens(accessToken: "test_access", refreshToken: "test_refresh")
        XCTAssertNotNil(tokenManager.getAccessToken()) // Verify tokens exist
        XCTAssertNotNil(tokenManager.getRefreshToken())
        
        // When
        tokenManager.clearTokens()
        
        // Then
        XCTAssertNil(tokenManager.getAccessToken())
        XCTAssertNil(tokenManager.getRefreshToken())
    }
    
    func test_clearTokens_withNoExistingTokens_handlesGracefully() {
        // Given - ensure no tokens exist
        tokenManager.clearTokens()
        XCTAssertNil(tokenManager.getAccessToken())
        XCTAssertNil(tokenManager.getRefreshToken())
        
        // When - clear again
        tokenManager.clearTokens()
        
        // Then - should not crash and still no tokens
        XCTAssertNil(tokenManager.getAccessToken())
        XCTAssertNil(tokenManager.getRefreshToken())
    }
    
    func test_clearTokens_multipleTimes_handlesGracefully() {
        // Given
        tokenManager.saveTokens(accessToken: "test_access", refreshToken: "test_refresh")
        
        // When - clear multiple times
        tokenManager.clearTokens()
        tokenManager.clearTokens()
        tokenManager.clearTokens()
        
        // Then - should not crash
        XCTAssertNil(tokenManager.getAccessToken())
        XCTAssertNil(tokenManager.getRefreshToken())
    }
    
    // MARK: - Has Valid Token Tests
    
    func test_hasValidToken_withStoredAccessToken_returnsTrue() {
        // Given
        tokenManager.saveTokens(accessToken: "valid_token", refreshToken: "refresh_token")
        
        // When
        let hasValidToken = tokenManager.hasValidToken()
        
        // Then
        XCTAssertTrue(hasValidToken)
    }
    
    func test_hasValidToken_withNoStoredTokens_returnsFalse() {
        // Given - ensure no tokens stored
        tokenManager.clearTokens()
        
        // When
        let hasValidToken = tokenManager.hasValidToken()
        
        // Then
        XCTAssertFalse(hasValidToken)
    }
    
    func test_hasValidToken_afterClearingTokens_returnsFalse() {
        // Given
        tokenManager.saveTokens(accessToken: "test_token", refreshToken: "refresh_token")
        XCTAssertTrue(tokenManager.hasValidToken()) // Verify initially true
        
        // When
        tokenManager.clearTokens()
        let hasValidToken = tokenManager.hasValidToken()
        
        // Then
        XCTAssertFalse(hasValidToken)
    }
    
    func test_hasValidToken_withEmptyAccessToken_returnsTrue() {
        // Given
        tokenManager.saveTokens(accessToken: "", refreshToken: "refresh_token")
        
        // When
        let hasValidToken = tokenManager.hasValidToken()
        
        // Then
        XCTAssertTrue(hasValidToken) // Empty string is still a valid stored value
    }
    
    func test_hasValidToken_withOnlyRefreshTokenStored_returnsFalse() {
        // Given - save both tokens first
        tokenManager.saveTokens(accessToken: "access", refreshToken: "refresh")
        
        // Manually delete only the access token from keychain
        let service = Bundle.main.bundleIdentifier ?? "com.typeB.app"
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: "access_token"
        ]
        SecItemDelete(query as CFDictionary)
        
        // When
        let hasValidToken = tokenManager.hasValidToken()
        
        // Then
        XCTAssertFalse(hasValidToken)
        // Refresh token should still exist
        XCTAssertNotNil(tokenManager.getRefreshToken())
    }
    
    // MARK: - Integration Tests
    
    func test_tokenLifecycle_saveRetrieveClear_worksCorrectly() {
        // Given
        let accessToken = "integration_access_token"
        let refreshToken = "integration_refresh_token"
        
        // When - Save tokens
        tokenManager.saveTokens(accessToken: accessToken, refreshToken: refreshToken)
        
        // Then - Verify tokens are saved
        XCTAssertEqual(tokenManager.getAccessToken(), accessToken)
        XCTAssertEqual(tokenManager.getRefreshToken(), refreshToken)
        XCTAssertTrue(tokenManager.hasValidToken())
        
        // When - Clear tokens
        tokenManager.clearTokens()
        
        // Then - Verify tokens are cleared
        XCTAssertNil(tokenManager.getAccessToken())
        XCTAssertNil(tokenManager.getRefreshToken())
        XCTAssertFalse(tokenManager.hasValidToken())
    }
    
    func test_multipleTokenUpdates_withDifferentValues_maintainsConsistency() {
        // Given
        let tokenPairs = [
            ("token1", "refresh1"),
            ("token2", "refresh2"),
            ("token3", "refresh3"),
            ("final_token", "final_refresh")
        ]
        
        for (index, (accessToken, refreshToken)) in tokenPairs.enumerated() {
            // When
            tokenManager.saveTokens(accessToken: accessToken, refreshToken: refreshToken)
            
            // Then
            XCTAssertEqual(tokenManager.getAccessToken(), accessToken, "Failed at iteration \(index)")
            XCTAssertEqual(tokenManager.getRefreshToken(), refreshToken, "Failed at iteration \(index)")
            XCTAssertTrue(tokenManager.hasValidToken(), "Failed at iteration \(index)")
            
            // Verify previous tokens are overwritten
            if index > 0 {
                let previousToken = tokenPairs[index - 1]
                XCTAssertNotEqual(tokenManager.getAccessToken(), previousToken.0, "Previous token not overwritten at iteration \(index)")
                XCTAssertNotEqual(tokenManager.getRefreshToken(), previousToken.1, "Previous refresh token not overwritten at iteration \(index)")
            }
        }
    }
    
    func test_tokenPersistence_acrossAppRestarts_maintainsTokens() {
        // Given
        let accessToken = "persistent_access_token"
        let refreshToken = "persistent_refresh_token"
        
        // When - Save tokens
        tokenManager.saveTokens(accessToken: accessToken, refreshToken: refreshToken)
        
        // Simulate app restart by getting a new instance of TokenManager
        let newTokenManager = TokenManager.shared
        
        // Then - Verify tokens persist
        XCTAssertEqual(newTokenManager.getAccessToken(), accessToken)
        XCTAssertEqual(newTokenManager.getRefreshToken(), refreshToken)
        XCTAssertTrue(newTokenManager.hasValidToken())
    }
    
    // MARK: - Singleton Tests
    
    func test_sharedInstance_returnsSameInstance_maintainsConsistency() {
        // Given
        let instance1 = TokenManager.shared
        let instance2 = TokenManager.shared
        
        // When
        instance1.saveTokens(accessToken: "shared_test", refreshToken: "shared_refresh")
        
        // Then
        XCTAssertTrue(instance1 === instance2) // Same instance
        XCTAssertEqual(instance2.getAccessToken(), "shared_test")
        XCTAssertEqual(instance2.getRefreshToken(), "shared_refresh")
        XCTAssertTrue(instance2.hasValidToken())
    }
    
    // MARK: - Edge Cases and Error Handling
    
    func test_saveTokens_withWhitespaceOnlyTokens_savesWhitespaceSuccessfully() {
        // Given
        let accessToken = "   "
        let refreshToken = "\t\n\r"
        
        // When
        tokenManager.saveTokens(accessToken: accessToken, refreshToken: refreshToken)
        
        // Then
        XCTAssertEqual(tokenManager.getAccessToken(), accessToken)
        XCTAssertEqual(tokenManager.getRefreshToken(), refreshToken)
        XCTAssertTrue(tokenManager.hasValidToken())
    }
    
    func test_tokenOperations_withUnicodeCharacters_handlesUnicodeCorrectly() {
        // Given
        let accessToken = "token_测试_тест_テスト_🔒"
        let refreshToken = "refresh_العربية_עברית_हिन्दी_🔄"
        
        // When
        tokenManager.saveTokens(accessToken: accessToken, refreshToken: refreshToken)
        
        // Then
        XCTAssertEqual(tokenManager.getAccessToken(), accessToken)
        XCTAssertEqual(tokenManager.getRefreshToken(), refreshToken)
        XCTAssertTrue(tokenManager.hasValidToken())
    }
    
    func test_rapidSuccessiveOperations_maintainDataIntegrity() {
        // Given
        let operationCount = 50
        let expectation = XCTestExpectation(description: "Rapid operations complete")
        
        // When
        DispatchQueue.global(qos: .userInitiated).async {
            for i in 0..<operationCount {
                self.tokenManager.saveTokens(
                    accessToken: "rapid_access_\(i)",
                    refreshToken: "rapid_refresh_\(i)"
                )
                
                let _ = self.tokenManager.getAccessToken()
                let _ = self.tokenManager.getRefreshToken()
                let _ = self.tokenManager.hasValidToken()
                
                if i % 10 == 0 {
                    self.tokenManager.clearTokens()
                }
            }
            
            DispatchQueue.main.async {
                expectation.fulfill()
            }
        }
        
        // Then - Should not crash
        wait(for: [expectation], timeout: 10.0)
        
        // Verify final state is consistent
        let finalAccess = tokenManager.getAccessToken()
        let finalRefresh = tokenManager.getRefreshToken()
        let hasValid = tokenManager.hasValidToken()
        
        // Either both tokens exist or neither exists
        if finalAccess != nil {
            XCTAssertNotNil(finalRefresh)
            XCTAssertTrue(hasValid)
        } else {
            XCTAssertNil(finalRefresh)
            XCTAssertFalse(hasValid)
        }
    }
    
    // MARK: - Performance Tests
    
    func test_saveTokensPerformance_measuresExecutionTime() {
        let accessToken = "performance_test_access_token"
        let refreshToken = "performance_test_refresh_token"
        
        measure {
            for _ in 0..<100 {
                tokenManager.saveTokens(accessToken: accessToken, refreshToken: refreshToken)
            }
        }
    }
    
    func test_getTokensPerformance_measuresRetrievalTime() {
        // Given
        tokenManager.saveTokens(accessToken: "performance_access", refreshToken: "performance_refresh")
        
        measure {
            for _ in 0..<1000 {
                _ = tokenManager.getAccessToken()
                _ = tokenManager.getRefreshToken()
                _ = tokenManager.hasValidToken()
            }
        }
    }
}
