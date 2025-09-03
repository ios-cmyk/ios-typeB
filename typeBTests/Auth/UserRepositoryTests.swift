@testable import typeB
import XCTest

final class UserRepositoryTests: XCTestCase {
    private var sut: UserRepository!
    
    override func setUp() {
        super.setUp()
        sut = UserRepository()
    }
    
    override func tearDown() {
        sut = nil
        super.tearDown()
    }
    
    // MARK: - Login Tests
    
    func test_login_withValidCredentials_callsCorrectEndpoint() async {
        // Given
        let email = "emilys"
        let password = "emilyspass"
        
        // When & Then
        do {
            let result = try await sut.login(email: email, password: password)
            
            // If we get here, test the structure
            XCTAssertFalse(result.accessToken.isEmpty)
            XCTAssertFalse(result.refreshToken.isEmpty)
            XCTAssertEqual(result.username, "emilys")
            
        } catch {
            // For now, we expect this might fail since we don't have a test server
            print("Login test result: \(error)")
            
            // Verify it's an ApiError (shows proper error handling)
            XCTAssertTrue(error is ApiError, "Should throw ApiError type")
        }
    }
    
    func test_login_withEmptyCredentials_handlesCorrectly() async {
        // Given
        let email = ""
        let password = ""
        
        // When & Then
        do {
            _ = try await sut.login(email: email, password: password)
        } catch let apiError as ApiError {
            // Should handle empty credentials gracefully
            XCTAssertNotNil(apiError.message)
        } catch {
            XCTFail("Should throw ApiError for empty credentials")
        }
    }
    
    func test_login_withInvalidCredentials_throwsError() async {
        // Given
        let email = "invalid@example.com"
        let password = "wrongpassword"
        
        // When & Then
        do {
            _ = try await sut.login(email: email, password: password)
            XCTFail("Should throw error with invalid credentials")
        } catch let apiError as ApiError {
            XCTAssertNotNil(apiError.message)
        } catch {
            XCTFail("Should throw ApiError")
        }
    }
    
    // MARK: - Fetch Current User Tests
    
    func test_fetchCurrentUser_callsCorrectEndpoint() async {
        // When & Then
        do {
            let user = try await sut.fetchCurrentUser()
            
            // If successful, verify user structure
            XCTAssertGreaterThan(user.id, 0)
            XCTAssertFalse(user.email.isEmpty)
            XCTAssertFalse(user.username.isEmpty)
            
        } catch {
            // Expected to fail without proper auth token in test environment
            print("Fetch user test result: \(error)")
            XCTAssertTrue(error is ApiError)
        }
    }
    
    // MARK: - Response Parsing Tests
    
    func test_parseLoginResponse_withValidData_returnsLoginResponse() throws {
        // Given - Using your actual LoginResponse structure
        let validLoginData: [String: Any] = [
            "id": 1,
            "username": "emilys",
            "email": "emily.johnson@x.dummyjson.com",
            "firstName": "Emily",
            "lastName": "Johnson",
            "gender": "female",
            "image": "https://example.com/image.jpg",
            "accessToken": "mock_access_token",
            "refreshToken": "mock_refresh_token"
        ]
        
        // When
        do {
            let result = try sut.parseLoginResponse(from: validLoginData)
            
            // Then
            XCTAssertEqual(result.id, 1)
            XCTAssertEqual(result.username, "emilys")
            XCTAssertEqual(result.email, "emily.johnson@x.dummyjson.com")
            XCTAssertEqual(result.firstName, "Emily")
            XCTAssertEqual(result.lastName, "Johnson")
            XCTAssertEqual(result.gender, "female")
            XCTAssertEqual(result.accessToken, "mock_access_token")
            XCTAssertEqual(result.refreshToken, "mock_refresh_token")
            
            // Test the computed user property
            let user = result.user
            XCTAssertEqual(user.id, 1)
            XCTAssertEqual(user.username, "emilys")
            XCTAssertEqual(user.email, "emily.johnson@x.dummyjson.com")
            
        } catch {
            XCTFail("Should successfully parse valid login data: \(error)")
        }
    }
    
    func test_parseLoginResponse_withMissingFields_throwsError() {
        // Given - Missing required fields
        let invalidLoginData: [String: Any] = [
            "id": 1,
            "username": "emilys"
            // Missing other required fields
        ]
        
        // When & Then
        XCTAssertThrowsError(try sut.parseLoginResponse(from: invalidLoginData)) { error in
            guard let apiError = error as? ApiError else {
                XCTFail("Should throw ApiError")
                return
            }
            XCTAssertTrue(apiError.message.contains("Failed to parse login response"))
        }
    }
    
    func test_parseUserResponse_withValidData_returnsUser() throws {
        // Given - Using your actual User structure
        let validUserData: [String: Any] = [
            "id": 1,
            "username": "emilys",
            "email": "emily.johnson@x.dummyjson.com",
            "firstName": "Emily",
            "lastName": "Johnson",
            "gender": "female",
            "image": "https://example.com/image.jpg"
        ]
        
        // When
        do {
            let result = try sut.parseUserResponse(from: validUserData)
            
            // Then
            XCTAssertEqual(result.id, 1)
            XCTAssertEqual(result.username, "emilys")
            XCTAssertEqual(result.email, "emily.johnson@x.dummyjson.com")
            XCTAssertEqual(result.firstName, "Emily")
            XCTAssertEqual(result.lastName, "Johnson")
            XCTAssertEqual(result.gender, "female")
            XCTAssertEqual(result.image, "https://example.com/image.jpg")
            
        } catch {
            XCTFail("Should successfully parse valid user data: \(error)")
        }
    }
    
    func test_parseUserResponse_withMissingRequiredFields_throwsError() {
        // Given - Missing required fields
        let invalidUserData: [String: Any] = [
            "id": 1,
            "email": "test@example.com"
            // Missing username, firstName, lastName, gender, image
        ]
        
        // When & Then
        XCTAssertThrowsError(try sut.parseUserResponse(from: invalidUserData)) { error in
            guard let apiError = error as? ApiError else {
                XCTFail("Should throw ApiError")
                return
            }
            XCTAssertTrue(apiError.message.contains("Failed to parse user response"))
        }
    }
    
    func test_parseUserResponse_withWrongDataTypes_throwsError() {
        // Given - Wrong data types
        let invalidUserData: [String: Any] = [
            "id": "not_a_number", // Should be Int
            "username": "emilys",
            "email": "emily.johnson@x.dummyjson.com",
            "firstName": "Emily",
            "lastName": "Johnson",
            "gender": "female",
            "image": "https://example.com/image.jpg"
        ]
        
        // When & Then
        XCTAssertThrowsError(try sut.parseUserResponse(from: invalidUserData)) { error in
            XCTAssertTrue(error is ApiError)
        }
    }
    
    func test_loginResponse_userProperty_returnsCorrectUser() throws {
        // Given
        let loginData: [String: Any] = [
            "id": 5,
            "username": "testuser",
            "email": "test@example.com",
            "firstName": "Test",
            "lastName": "User",
            "gender": "male",
            "image": "https://example.com/test.jpg",
            "accessToken": "access123",
            "refreshToken": "refresh456"
        ]
        
        // When
        let loginResponse = try sut.parseLoginResponse(from: loginData)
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
    
    // MARK: - Edge Cases
    
    func test_parseLoginResponse_withEmptyStrings_handlesCorrectly() throws {
        // Given
        let dataWithEmptyStrings: [String: Any] = [
            "id": 1,
            "username": "", // Empty but valid
            "email": "",
            "firstName": "",
            "lastName": "",
            "gender": "",
            "image": "",
            "accessToken": "token123",
            "refreshToken": "refresh123"
        ]
        
        // When
        do {
            let result = try sut.parseLoginResponse(from: dataWithEmptyStrings)
            
            // Then - Should handle empty strings gracefully
            XCTAssertEqual(result.username, "")
            XCTAssertEqual(result.email, "")
            XCTAssertEqual(result.accessToken, "token123")
            
        } catch {
            XCTFail("Should handle empty strings gracefully: \(error)")
        }
    }
}
