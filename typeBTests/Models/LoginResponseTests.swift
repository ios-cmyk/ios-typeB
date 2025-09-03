//
//  LoginResponseTests.swift
//  typeB
//
//  Created by Vehan Hemsara on 02/09/2025.
//

@testable import typeB
import XCTest

class LoginResponseTests: XCTestCase {
    private let validLoginResponseData = [
        "accessToken": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9",
        "refreshToken": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.refresh",
        "id": 1,
        "username": "johndoe",
        "email": "john@example.com",
        "firstName": "John",
        "lastName": "Doe",
        "gender": "male",
        "image": "https://example.com/avatar.jpg"
    ] as [String: Any]
    
    private let incompleteLoginResponseData = [
        "accessToken": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9",
        "username": "johndoe",
        "email": "john@example.com"
        
    ] as [String: Any]
    
    // MARK: - Initialization and Properties Tests
    
    func test_loginResponseInit_withValidData_createsLoginResponseSuccessfully() {
        // Given
        let loginResponse = LoginResponse(
            accessToken: "access123",
            refreshToken: "refresh456",
            id: 1,
            username: "johndoe",
            email: "john@example.com",
            firstName: "John",
            lastName: "Doe",
            gender: "male",
            image: "https://example.com/avatar.jpg"
        )
        
        // Then
        XCTAssertEqual(loginResponse.accessToken, "access123")
        XCTAssertEqual(loginResponse.refreshToken, "refresh456")
        XCTAssertEqual(loginResponse.id, 1)
        XCTAssertEqual(loginResponse.username, "johndoe")
        XCTAssertEqual(loginResponse.email, "john@example.com")
        XCTAssertEqual(loginResponse.firstName, "John")
        XCTAssertEqual(loginResponse.lastName, "Doe")
        XCTAssertEqual(loginResponse.gender, "male")
        XCTAssertEqual(loginResponse.image, "https://example.com/avatar.jpg")
    }
    
    func test_loginResponseInit_withEmptyStrings_createsLoginResponseWithEmptyValues() {
        // Given
        let loginResponse = LoginResponse(
            accessToken: "",
            refreshToken: "",
            id: 0,
            username: "",
            email: "",
            firstName: "",
            lastName: "",
            gender: "",
            image: ""
        )
        
        // Then
        XCTAssertEqual(loginResponse.accessToken, "")
        XCTAssertEqual(loginResponse.refreshToken, "")
        XCTAssertEqual(loginResponse.id, 0)
        XCTAssertEqual(loginResponse.username, "")
        XCTAssertEqual(loginResponse.email, "")
        XCTAssertEqual(loginResponse.firstName, "")
        XCTAssertEqual(loginResponse.lastName, "")
        XCTAssertEqual(loginResponse.gender, "")
        XCTAssertEqual(loginResponse.image, "")
    }
    
    // MARK: - User Property Tests
    
    func test_userProperty_withValidLoginResponse_returnsCorrectUser() {
        // Given
        let loginResponse = LoginResponse(
            accessToken: "access123",
            refreshToken: "refresh456",
            id: 1,
            username: "johndoe",
            email: "john@example.com",
            firstName: "John",
            lastName: "Doe",
            gender: "male",
            image: "https://example.com/avatar.jpg"
        )
        
        // When
        let user = loginResponse.user
        
        // Then
        XCTAssertEqual(user.id, loginResponse.id)
        XCTAssertEqual(user.username, loginResponse.username)
        XCTAssertEqual(user.email, loginResponse.email)
        XCTAssertEqual(user.firstName, loginResponse.firstName)
        XCTAssertEqual(user.lastName, loginResponse.lastName)
        XCTAssertEqual(user.gender, loginResponse.gender)
        XCTAssertEqual(user.image, loginResponse.image)
    }
    
    func test_userProperty_withEmptyValues_returnsUserWithEmptyValues() {
        // Given
        let loginResponse = LoginResponse(
            accessToken: "",
            refreshToken: "",
            id: 0,
            username: "",
            email: "",
            firstName: "",
            lastName: "",
            gender: "",
            image: ""
        )
        
        // When
        let user = loginResponse.user
        
        // Then
        XCTAssertEqual(user.id, 0)
        XCTAssertEqual(user.username, "")
        XCTAssertEqual(user.email, "")
        XCTAssertEqual(user.firstName, "")
        XCTAssertEqual(user.lastName, "")
        XCTAssertEqual(user.gender, "")
        XCTAssertEqual(user.image, "")
    }
    
    // MARK: - Decodable Tests
    
    func test_loginResponseDecode_withValidJSON_decodesSuccessfully() throws {
        // Given
        let jsonData = try JSONSerialization.data(withJSONObject: validLoginResponseData)
        
        // When
        let loginResponse = try JSONDecoder().decode(LoginResponse.self, from: jsonData)
        
        // Then
        XCTAssertEqual(loginResponse.accessToken, "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9")
        XCTAssertEqual(loginResponse.refreshToken, "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.refresh")
        XCTAssertEqual(loginResponse.id, 1)
        XCTAssertEqual(loginResponse.username, "johndoe")
        XCTAssertEqual(loginResponse.email, "john@example.com")
        XCTAssertEqual(loginResponse.firstName, "John")
        XCTAssertEqual(loginResponse.lastName, "Doe")
        XCTAssertEqual(loginResponse.gender, "male")
        XCTAssertEqual(loginResponse.image, "https://example.com/avatar.jpg")
    }
    
    func test_loginResponseDecode_withInvalidJSON_throwsDecodingError() {
        // Given
        let jsonData = try! JSONSerialization.data(withJSONObject: incompleteLoginResponseData)
        
        // When & Then
        XCTAssertThrowsError(try JSONDecoder().decode(LoginResponse.self, from: jsonData)) { error in
            XCTAssertTrue(error is DecodingError)
        }
    }
    
    func test_loginResponseDecode_withMalformedJSON_throwsDecodingError() {
        // Given
        let malformedJSON = "{ accessToken: invalid }".data(using: .utf8)!
        
        // When & Then
        XCTAssertThrowsError(try JSONDecoder().decode(LoginResponse.self, from: malformedJSON)) { error in
            XCTAssertTrue(error is DecodingError)
        }
    }
    
    func test_loginResponseDecode_withMissingAccessToken_throwsDecodingError() {
        // Given
        var testData = validLoginResponseData
        testData.removeValue(forKey: "accessToken")
        let jsonData = try! JSONSerialization.data(withJSONObject: testData)
        
        // When & Then
        XCTAssertThrowsError(try JSONDecoder().decode(LoginResponse.self, from: jsonData)) { error in
            XCTAssertTrue(error is DecodingError)
        }
    }
    
    func test_loginResponseDecode_withMissingRefreshToken_throwsDecodingError() {
        // Given
        var testData = validLoginResponseData
        testData.removeValue(forKey: "refreshToken")
        let jsonData = try! JSONSerialization.data(withJSONObject: testData)
        
        // When & Then
        XCTAssertThrowsError(try JSONDecoder().decode(LoginResponse.self, from: jsonData)) { error in
            XCTAssertTrue(error is DecodingError)
        }
    }
    
    // MARK: - Edge Cases
    
    func test_loginResponseDecode_withVeryLongTokens_decodesSuccessfully() throws {
        // Given
        let longToken = String(repeating: "a", count: 2000)
        var testData = validLoginResponseData
        testData["accessToken"] = longToken
        testData["refreshToken"] = longToken + ".refresh"
        let jsonData = try JSONSerialization.data(withJSONObject: testData)
        
        // When
        let loginResponse = try JSONDecoder().decode(LoginResponse.self, from: jsonData)
        
        // Then
        XCTAssertEqual(loginResponse.accessToken, longToken)
        XCTAssertEqual(loginResponse.refreshToken, longToken + ".refresh")
    }
    
    func test_loginResponseDecode_withNegativeId_decodesSuccessfully() throws {
        // Given
        var testData = validLoginResponseData
        testData["id"] = -1
        let jsonData = try JSONSerialization.data(withJSONObject: testData)
        
        // When
        let loginResponse = try JSONDecoder().decode(LoginResponse.self, from: jsonData)
        
        // Then
        XCTAssertEqual(loginResponse.id, -1)
    }
    
    func test_userProperty_multipleAccess_returnsSameValues() {
        // Given
        let loginResponse = LoginResponse(
            accessToken: "access123",
            refreshToken: "refresh456",
            id: 1,
            username: "johndoe",
            email: "john@example.com",
            firstName: "John",
            lastName: "Doe",
            gender: "male",
            image: "https://example.com/avatar.jpg"
        )
        
        // When
        let user1 = loginResponse.user
        let user2 = loginResponse.user
        
        // Then
        XCTAssertEqual(user1.id, user2.id)
        XCTAssertEqual(user1.username, user2.username)
        XCTAssertEqual(user1.email, user2.email)
        XCTAssertEqual(user1.firstName, user2.firstName)
        XCTAssertEqual(user1.lastName, user2.lastName)
        XCTAssertEqual(user1.gender, user2.gender)
        XCTAssertEqual(user1.image, user2.image)
    }
    
    func test_loginResponseAndUser_integration_worksCorrectly() throws {
        // Given
        let jsonData = try JSONSerialization.data(withJSONObject: validLoginResponseData)
        
        // When
        let loginResponse = try JSONDecoder().decode(LoginResponse.self, from: jsonData)
        let user = loginResponse.user
        
        // Then - Verify that user object matches original data
        XCTAssertEqual(user.id, 1)
        XCTAssertEqual(user.username, "johndoe")
        XCTAssertEqual(user.email, "john@example.com")
        XCTAssertEqual(user.firstName, "John")
        XCTAssertEqual(user.lastName, "Doe")
        XCTAssertEqual(user.gender, "male")
        XCTAssertEqual(user.image, "https://example.com/avatar.jpg")
        
        // Verify tokens are preserved in login response
        XCTAssertEqual(loginResponse.accessToken, "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9")
        XCTAssertEqual(loginResponse.refreshToken, "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.refresh")
    }
}
