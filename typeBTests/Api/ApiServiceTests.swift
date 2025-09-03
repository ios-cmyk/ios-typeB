@testable import typeB
import XCTest

final class ApiServiceTests: XCTestCase {
    override func setUp() {
        super.setUp()
        BaseApiService.clearAllTokens()
    }
    
    override func tearDown() {
        BaseApiService.clearAllTokens()
        super.tearDown()
    }
    
    // MARK: - URL Building Tests
    
    func test_buildURL_withBasicEndpoint_buildsCorrectURL() throws {
        let endpoint = Endpoint<LoginDTO>(
            url: "/auth/login",
            method: .POST,
            isProtected: false
        )
        
        let url = try ApiService.buildURL(endpoint: endpoint)
        
        XCTAssertTrue(url.absoluteString.contains("/auth/login"))
    }
    
    func test_buildURL_withQueryParameters_appendsParams() throws {
        let endpoint = Endpoint<EmptyDTO>(
            url: "/posts",
            method: .GET,
            isProtected: false
        )
        endpoint.queryParameter = [
            QParam(key: "limit", value: "10"),
            QParam(key: "skip", value: "0")
        ]
        
        let url = try ApiService.buildURL(endpoint: endpoint)
        
        XCTAssertTrue(url.absoluteString.contains("limit=10"))
        XCTAssertTrue(url.absoluteString.contains("skip=0"))
    }
    
    func test_buildURL_withSpecialCharactersInQuery_encodesCorrectly() throws {
        let endpoint = Endpoint<EmptyDTO>(
            url: "/search",
            method: .GET,
            isProtected: false
        )
        endpoint.queryParameter = [
            QParam(key: "q", value: "test query with spaces")
        ]
        
        let url = try ApiService.buildURL(endpoint: endpoint)
        
        XCTAssertTrue(url.absoluteString.contains("q=test%20query%20with%20spaces"))
    }
    
    // MARK: - Request Building Tests
    
    func test_buildRequest_withGETMethod_setsCorrectHeaders() async throws {
        let endpoint = Endpoint<EmptyDTO>(
            url: "/posts",
            method: .GET,
            isProtected: false
        )
        let url = URL(string: "https://dummyjson.com/posts")!
        
        let request = try await ApiService.buildRequest(endpoint: endpoint, url: url)
        
        XCTAssertEqual(request.httpMethod, "GET")
        XCTAssertEqual(request.value(forHTTPHeaderField: "Accept"), "application/json")
        XCTAssertEqual(request.value(forHTTPHeaderField: "Content-Type"), "application/json")
        XCTAssertNil(request.httpBody)
    }
    
    func test_buildRequest_withPOSTAndDTO_includesBodyAndHeaders() async throws {
        let dto = LoginDTO(username: "testuser", password: "testpass")
        let endpoint = Endpoint<LoginDTO>(
            url: "/auth/login",
            method: .POST,
            isProtected: false
        )
        endpoint.dto = dto
        let url = URL(string: "https://dummyjson.com/auth/login")!
        
        let request = try await ApiService.buildRequest(endpoint: endpoint, url: url)
        
        XCTAssertEqual(request.httpMethod, "POST")
        XCTAssertEqual(request.value(forHTTPHeaderField: "Content-Type"), "application/json")
        XCTAssertNotNil(request.httpBody)
        
        if let body = request.httpBody {
            let json = try JSONSerialization.jsonObject(with: body) as? [String: Any]
            XCTAssertEqual(json?["username"] as? String, "testuser")
            XCTAssertEqual(json?["password"] as? String, "testpass")
        }
    }
    
    func test_buildRequest_withFormEncoding_setsCorrectContentTypeAndBody() async throws {
        let dto = LoginDTO(username: "testuser", password: "testpass")
        let endpoint = Endpoint<LoginDTO>(
            url: "/auth/login",
            method: .POST,
            isProtected: false
        )
        endpoint.dto = dto
        let url = URL(string: "https://dummyjson.com/auth/login")!
        
        let request = try await ApiService.buildRequest(endpoint: endpoint, url: url, isFormUrlEncoded: true)
        
        XCTAssertEqual(request.value(forHTTPHeaderField: "Content-Type"), "application/x-www-form-urlencoded")
        
        if let body = request.httpBody, let bodyString = String(data: body, encoding: .utf8) {
            XCTAssertTrue(bodyString.contains("username=testuser"))
            XCTAssertTrue(bodyString.contains("password=testpass"))
        }
    }
    
    func test_buildRequest_withProtectedEndpoint_includesAuthorizationHeader() async throws {
        BaseApiService.saveAuthToken("test_token_123")
        
        let endpoint = Endpoint<EmptyDTO>(
            url: "/auth/me",
            method: .GET,
            isProtected: true
        )
        let url = URL(string: "https://dummyjson.com/auth/me")!
        
        let request = try await ApiService.buildRequest(endpoint: endpoint, url: url)
        
        XCTAssertEqual(request.value(forHTTPHeaderField: "Authorization"), "Bearer test_token_123")
    }
    
    func test_handleResponse_with201Status_returnsSuccessResponse() throws {
        let httpResponse = HTTPURLResponse(
            url: URL(string: "https://api.example.com")!,
            statusCode: 201,
            httpVersion: nil,
            headerFields: nil
        )!
        let endpoint = Endpoint<EmptyDTO>(
            url: "/test",
            method: .POST,
            isProtected: false
        )
        
        let result = try ApiService.handleResponse(data: Data(), response: httpResponse, endpoint: endpoint)
        
        XCTAssertTrue(result.success)
        XCTAssertEqual(result.status, .success)
    }
    
    func test_handleResponse_with401Status_throwsUnauthorizedError() throws {
        let httpResponse = HTTPURLResponse(
            url: URL(string: "https://api.example.com")!,
            statusCode: 401,
            httpVersion: nil,
            headerFields: nil
        )!
        let endpoint = Endpoint<EmptyDTO>(
            url: "/protected",
            method: .GET,
            isProtected: true
        )
        
        XCTAssertThrowsError(try ApiService.handleResponse(data: Data(), response: httpResponse, endpoint: endpoint)) { error in
            let apiError = error as! ApiError
            XCTAssertEqual(apiError.status, .unauthorized)
            XCTAssertEqual(apiError.message, "Invalid Credentials")
        }
    }
    
    func test_handleResponse_with400Status_throwsBadRequestError() throws {
        let errorResponse = ["message": "Bad Request"]
        let jsonData = try JSONSerialization.data(withJSONObject: errorResponse)
        let httpResponse = HTTPURLResponse(
            url: URL(string: "https://api.example.com")!,
            statusCode: 400,
            httpVersion: nil,
            headerFields: nil
        )!
        let endpoint = Endpoint<EmptyDTO>(
            url: "/test",
            method: .POST,
            isProtected: false
        )
        
        XCTAssertThrowsError(try ApiService.handleResponse(data: jsonData, response: httpResponse, endpoint: endpoint)) { error in
            let apiError = error as! ApiError
            XCTAssertEqual(apiError.message, "Bad Request")
        }
    }
    
    func test_handleResponse_with500Status_throwsServerError() throws {
        let httpResponse = HTTPURLResponse(
            url: URL(string: "https://api.example.com")!,
            statusCode: 500,
            httpVersion: nil,
            headerFields: nil
        )!
        let endpoint = Endpoint<EmptyDTO>(
            url: "/test",
            method: .GET,
            isProtected: false
        )
        
        XCTAssertThrowsError(try ApiService.handleResponse(data: Data(), response: httpResponse, endpoint: endpoint)) { error in
            let apiError = error as! ApiError
            XCTAssertEqual(apiError.status, .serverError)
            XCTAssertEqual(apiError.message, "Internal Server Error")
        }
    }
    
    func test_handleResponse_withJSONArray_wrapsInDataKey() throws {
        let jsonArray = [["id": 1], ["id": 2]]
        let jsonData = try JSONSerialization.data(withJSONObject: jsonArray)
        let httpResponse = HTTPURLResponse(
            url: URL(string: "https://api.example.com")!,
            statusCode: 200,
            httpVersion: nil,
            headerFields: nil
        )!
        let endpoint = Endpoint<EmptyDTO>(
            url: "/test",
            method: .GET,
            isProtected: false
        )
        
        let result = try ApiService.handleResponse(data: jsonData, response: httpResponse, endpoint: endpoint)
        
        XCTAssertTrue(result.success)
        XCTAssertNotNil(result.data?["data"])
    }
    
    func test_handleResponse_withEmptyData_handlesGracefully() throws {
        let httpResponse = HTTPURLResponse(
            url: URL(string: "https://api.example.com")!,
            statusCode: 204,
            httpVersion: nil,
            headerFields: nil
        )!
        let endpoint = Endpoint<EmptyDTO>(
            url: "/test",
            method: .DELETE,
            isProtected: false
        )
        
        let result = try ApiService.handleResponse(data: Data(), response: httpResponse, endpoint: endpoint)
        
        XCTAssertTrue(result.success)
        XCTAssertEqual(result.status, .success)
    }
    
    func test_handleResponse_withInvalidJSON_handlesGracefully() throws {
        let invalidJSON = "not valid json".data(using: .utf8)!
        let httpResponse = HTTPURLResponse(
            url: URL(string: "https://api.example.com")!,
            statusCode: 200,
            httpVersion: nil,
            headerFields: nil
        )!
        let endpoint = Endpoint<EmptyDTO>(
            url: "/test",
            method: .GET,
            isProtected: false
        )
        
        let result = try ApiService.handleResponse(data: invalidJSON, response: httpResponse, endpoint: endpoint)
        
        XCTAssertTrue(result.success)
        XCTAssertEqual(result.status, .success)
    }
    
    // MARK: - Error Message Extraction Tests
    
    func test_extractErrorMessage_withErrorCode_usesErrorMessageHelper() {
        let responseData = ["error_code": "INVALID_CREDENTIALS"]
        
        let message = ApiService.extractErrorMessage(from: responseData, statusCode: 400)
        
        XCTAssertEqual(message, "Invalid username or password")
    }
    
    func test_extractErrorMessage_withMessageField_returnsMessage() {
        let responseData = ["message": "Custom error message"]
        
        let message = ApiService.extractErrorMessage(from: responseData, statusCode: 400)
        
        XCTAssertEqual(message, "Custom error message")
    }
    
    func test_extractErrorMessage_withCapitalMessageField_returnsMessage() {
        let responseData = ["Message": "API Error"]
        
        let message = ApiService.extractErrorMessage(from: responseData, statusCode: 500)
        
        XCTAssertEqual(message, "API Error")
    }
    
    func test_extractErrorMessage_withErrorField_returnsError() {
        let responseData = ["error": "Validation failed"]
        
        let message = ApiService.extractErrorMessage(from: responseData, statusCode: 400)
        
        XCTAssertEqual(message, "Validation failed")
    }
    
    func test_extractErrorMessage_withNoData_returnsDefaultMessage() {
        let message = ApiService.extractErrorMessage(from: nil, statusCode: 404)
        
        XCTAssertEqual(message, "Not Found")
    }
    
    // MARK: - Default Error Message Tests
    
    func test_getDefaultErrorMessage_allStatusCodes() {
        XCTAssertEqual(ApiService.getDefaultErrorMessage(for: 400), "Bad Request")
        XCTAssertEqual(ApiService.getDefaultErrorMessage(for: 401), "Unauthorized")
        XCTAssertEqual(ApiService.getDefaultErrorMessage(for: 403), "Forbidden")
        XCTAssertEqual(ApiService.getDefaultErrorMessage(for: 404), "Not Found")
        XCTAssertEqual(ApiService.getDefaultErrorMessage(for: 500), "Internal Server Error")
        XCTAssertEqual(ApiService.getDefaultErrorMessage(for: 999), "Unknown error")
    }
    
    // MARK: - URL Error Handling Tests
    
    func test_handleURLError_notConnectedToInternet() {
        let urlError = URLError(.notConnectedToInternet)
        
        let apiError = ApiService.handleURLError(urlError)
        
        XCTAssertEqual(apiError.message, "No internet connection")
        XCTAssertEqual(apiError.status, .noInternet)
    }
    
    func test_handleURLError_networkConnectionLost() {
        let urlError = URLError(.networkConnectionLost)
        
        let apiError = ApiService.handleURLError(urlError)
        
        XCTAssertEqual(apiError.message, "Network connection lost")
        XCTAssertEqual(apiError.status, .noInternet)
    }
    
    func test_handleURLError_timedOut() {
        let urlError = URLError(.timedOut)
        
        let apiError = ApiService.handleURLError(urlError)
        
        XCTAssertEqual(apiError.message, "The request timed out")
        XCTAssertEqual(apiError.status, .timeout)
    }
    
    func test_handleURLError_cannotFindHost() {
        let urlError = URLError(.cannotFindHost)
        
        let apiError = ApiService.handleURLError(urlError)
        
        XCTAssertEqual(apiError.message, "Cannot find host")
        XCTAssertEqual(apiError.status, .unknown)
    }
    
    func test_handleURLError_cannotConnectToHost() {
        let urlError = URLError(.cannotConnectToHost)
        
        let apiError = ApiService.handleURLError(urlError)
        
        XCTAssertEqual(apiError.message, "Cannot connect to host")
        XCTAssertEqual(apiError.status, .unknown)
    }
    
    func test_handleURLError_dnsLookupFailed() {
        let urlError = URLError(.dnsLookupFailed)
        
        let apiError = ApiService.handleURLError(urlError)
        
        XCTAssertEqual(apiError.message, "DNS lookup failed")
        XCTAssertEqual(apiError.status, .unknown)
    }
    
    func test_handleURLError_unsupportedURL() {
        let urlError = URLError(.unsupportedURL)
        
        let apiError = ApiService.handleURLError(urlError)
        
        XCTAssertEqual(apiError.message, "Unsupported URL")
        XCTAssertEqual(apiError.status, .unknown)
    }
    
    func test_handleURLError_unknownError() {
        let urlError = URLError(.backgroundSessionWasDisconnected)
        
        let apiError = ApiService.handleURLError(urlError)
        
        XCTAssertTrue(apiError.message.contains("Network error:"))
        XCTAssertEqual(apiError.status, .unknown)
    }
    
    // MARK: - Endpoint Validation Tests
    
    func test_endpoint_checkDTO_withRequiredDTOMissing_throwsError() {
        let endpoint = Endpoint<LoginDTO>(
            url: "/auth/login",
            method: .POST,
            isProtected: false,
            dtoNullable: false
        )
        
        XCTAssertThrowsError(try endpoint.checkDTO()) { error in
            let apiError = error as! ApiError
            XCTAssertEqual(apiError.message, "DTO is not set for the endpoint.")
        }
    }
    
    func test_endpoint_checkDTO_withNullableDTO_doesNotThrow() {
        let endpoint = Endpoint<LoginDTO>(
            url: "/auth/logout",
            method: .POST,
            isProtected: false,
            dtoNullable: true
        )
        
        XCTAssertNoThrow(try endpoint.checkDTO())
    }
    
    func test_endpoint_checkDTO_withGETMethod_doesNotThrow() {
        let endpoint = Endpoint<EmptyDTO>(
            url: "/posts",
            method: .GET,
            isProtected: false
        )
        
        XCTAssertNoThrow(try endpoint.checkDTO())
    }
    
    func test_endpoint_checkDTO_withPOSTAndDTO_doesNotThrow() {
        let endpoint = Endpoint<LoginDTO>(
            url: "/auth/login",
            method: .POST,
            isProtected: false
        )
        endpoint.dto = LoginDTO(username: "test", password: "test")
        
        XCTAssertNoThrow(try endpoint.checkDTO())
    }
    
    // MARK: - Endpoint Copy Methods Tests
    
    func test_endpoint_copyWithDTO_preservesOriginalProperties() {
        let originalEndpoint = Endpoint<LoginDTO>(
            url: "/auth/login",
            method: .POST,
            description: "Login endpoint",
            isProtected: false
        )
        let dto = LoginDTO(username: "testuser", password: "testpass")
        
        let newEndpoint = originalEndpoint.copyWithDTO(dto)
        
        XCTAssertEqual(newEndpoint.url, originalEndpoint.url)
        XCTAssertEqual(newEndpoint.method, originalEndpoint.method)
        XCTAssertEqual(newEndpoint.description, originalEndpoint.description)
        XCTAssertEqual(newEndpoint.isProtected, originalEndpoint.isProtected)
        XCTAssertNotNil(newEndpoint.dto)
        XCTAssertEqual(newEndpoint.dto?.username, "testuser")
    }
    
    func test_endpoint_copyWithURL_appendsURL() {
        let originalEndpoint = Endpoint<EmptyDTO>(
            url: "/api/v1",
            method: .GET,
            isProtected: false
        )
        
        let newEndpoint = originalEndpoint.copyWithURL("/users")
        
        XCTAssertEqual(newEndpoint.url, "/api/v1/users")
        XCTAssertEqual(newEndpoint.method, originalEndpoint.method)
    }
    
    func test_endpoint_setParams_setsQueryParameters() {
        let endpoint = Endpoint<EmptyDTO>(
            url: "/search",
            method: .GET,
            isProtected: false
        )
        let params = [
            QParam(key: "q", value: "test"),
            QParam(key: "limit", value: "10")
        ]
        
        endpoint.setParams(params)
        
        XCTAssertEqual(endpoint.queryParameter?.count, 2)
        XCTAssertEqual(endpoint.queryParameter?[0].key, "q")
        XCTAssertEqual(endpoint.queryParameter?[1].key, "limit")
    }
    
    func test_endpoint_getHTTPMethod_returnsCorrectString() {
        let getEndpoint = Endpoint<EmptyDTO>(url: "/test", method: .GET, isProtected: false)
        let postEndpoint = Endpoint<LoginDTO>(url: "/test", method: .POST, isProtected: false)
        let putEndpoint = Endpoint<EmptyDTO>(url: "/test", method: .PUT, isProtected: false)
        let patchEndpoint = Endpoint<EmptyDTO>(url: "/test", method: .PATCH, isProtected: false)
        let deleteEndpoint = Endpoint<EmptyDTO>(url: "/test", method: .DELETE, isProtected: false)
        
        XCTAssertEqual(getEndpoint.getHTTPMethod(), "GET")
        XCTAssertEqual(postEndpoint.getHTTPMethod(), "POST")
        XCTAssertEqual(putEndpoint.getHTTPMethod(), "PUT")
        XCTAssertEqual(patchEndpoint.getHTTPMethod(), "PATCH")
        XCTAssertEqual(deleteEndpoint.getHTTPMethod(), "DELETE")
    }
}

// MARK: - Test DTOs

struct LoginDTO: DTO {
    let username: String
    let password: String
    
    func toMap() -> [String: Any] {
        return [
            "username": username,
            "password": password
        ]
    }
}

struct EmptyDTO: DTO {
    func toMap() -> [String: Any] {
        return [:]
    }
}
