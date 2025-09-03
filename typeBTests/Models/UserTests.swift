//
//  UserTests.swift
//  typeB
//
//  Created by Vehan Hemsara on 02/09/2025.
//

@testable import typeB
import XCTest

class UserTests: XCTestCase {
    // MARK: - Test Data

    private let validUserData = [
        "id": 1,
        "username": "johndoe",
        "email": "john@example.com",
        "firstName": "John",
        "lastName": "Doe",
        "gender": "male",
        "image": "https://example.com/avatar.jpg"
    ] as [String: Any]
    
    private let invalidUserData = [
        "username": "johndoe",
        "email": "john@example.com"
        
    ] as [String: Any]
    
    // MARK: - Initialization Tests
    
    func test_userInit_withValidData_createsUserSuccessfully() {
        // Given
        let user = User(
            id: 1,
            username: "johndoe",
            email: "john@example.com",
            firstName: "John",
            lastName: "Doe",
            gender: "male",
            image: "https://example.com/avatar.jpg"
        )
        
        // Then
        XCTAssertEqual(user.id, 1)
        XCTAssertEqual(user.username, "johndoe")
        XCTAssertEqual(user.email, "john@example.com")
        XCTAssertEqual(user.firstName, "John")
        XCTAssertEqual(user.lastName, "Doe")
        XCTAssertEqual(user.gender, "male")
        XCTAssertEqual(user.image, "https://example.com/avatar.jpg")
    }
    
    func test_userInit_withEmptyStrings_createsUserWithEmptyValues() {
        // Given
        let user = User(
            id: 0,
            username: "",
            email: "",
            firstName: "",
            lastName: "",
            gender: "",
            image: ""
        )
        
        // Then
        XCTAssertEqual(user.id, 0)
        XCTAssertEqual(user.username, "")
        XCTAssertEqual(user.email, "")
        XCTAssertEqual(user.firstName, "")
        XCTAssertEqual(user.lastName, "")
        XCTAssertEqual(user.gender, "")
        XCTAssertEqual(user.image, "")
    }
    
    // MARK: - Codable Tests
    
    func test_userDecode_withValidJSON_decodesSuccessfully() throws {
        // Given
        let jsonData = try JSONSerialization.data(withJSONObject: validUserData)
        
        // When
        let user = try JSONDecoder().decode(User.self, from: jsonData)
        
        // Then
        XCTAssertEqual(user.id, 1)
        XCTAssertEqual(user.username, "johndoe")
        XCTAssertEqual(user.email, "john@example.com")
        XCTAssertEqual(user.firstName, "John")
        XCTAssertEqual(user.lastName, "Doe")
        XCTAssertEqual(user.gender, "male")
        XCTAssertEqual(user.image, "https://example.com/avatar.jpg")
    }
    
    func test_userDecode_withInvalidJSON_throwsDecodingError() {
        // Given
        let jsonData = try! JSONSerialization.data(withJSONObject: invalidUserData)
        
        // When & Then
        XCTAssertThrowsError(try JSONDecoder().decode(User.self, from: jsonData)) { error in
            XCTAssertTrue(error is DecodingError)
        }
    }
    
    func test_userDecode_withMalformedJSON_throwsDecodingError() {
        // Given
        let malformedJSON = "{ invalid json }".data(using: .utf8)!
        
        // When & Then
        XCTAssertThrowsError(try JSONDecoder().decode(User.self, from: malformedJSON)) { error in
            XCTAssertTrue(error is DecodingError)
        }
    }
    
    func test_userEncode_withValidUser_encodesSuccessfully() throws {
        // Given
        let user = User(
            id: 1,
            username: "johndoe",
            email: "john@example.com",
            firstName: "John",
            lastName: "Doe",
            gender: "male",
            image: "https://example.com/avatar.jpg"
        )
        
        // When
        let encodedData = try JSONEncoder().encode(user)
        let decodedUser = try JSONDecoder().decode(User.self, from: encodedData)
        
        // Then
        XCTAssertEqual(user.id, decodedUser.id)
        XCTAssertEqual(user.username, decodedUser.username)
        XCTAssertEqual(user.email, decodedUser.email)
        XCTAssertEqual(user.firstName, decodedUser.firstName)
        XCTAssertEqual(user.lastName, decodedUser.lastName)
        XCTAssertEqual(user.gender, decodedUser.gender)
        XCTAssertEqual(user.image, decodedUser.image)
    }
    
    // MARK: - Edge Cases
    
    func test_userDecode_withNegativeId_decodesSuccessfully() throws {
        // Given
        var testData = validUserData
        testData["id"] = -1
        let jsonData = try JSONSerialization.data(withJSONObject: testData)
        
        // When
        let user = try JSONDecoder().decode(User.self, from: jsonData)
        
        // Then
        XCTAssertEqual(user.id, -1)
    }
    
    func test_userDecode_withVeryLongStrings_decodesSuccessfully() throws {
        // Given
        let longString = String(repeating: "a", count: 1000)
        var testData = validUserData
        testData["username"] = longString
        testData["email"] = longString + "@example.com"
        let jsonData = try JSONSerialization.data(withJSONObject: testData)
        
        // When
        let user = try JSONDecoder().decode(User.self, from: jsonData)
        
        // Then
        XCTAssertEqual(user.username, longString)
        XCTAssertEqual(user.email, longString + "@example.com")
    }
    
    func test_userDecode_withSpecialCharacters_decodesSuccessfully() throws {
        // Given
        var testData = validUserData
        testData["username"] = "user@#$%^&*()"
        testData["firstName"] = "José"
        testData["lastName"] = "O'Connor"
        let jsonData = try JSONSerialization.data(withJSONObject: testData)
        
        // When
        let user = try JSONDecoder().decode(User.self, from: jsonData)
        
        // Then
        XCTAssertEqual(user.username, "user@#$%^&*()")
        XCTAssertEqual(user.firstName, "José")
        XCTAssertEqual(user.lastName, "O'Connor")
    }
}
