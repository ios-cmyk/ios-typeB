//
//  MockDTO.swift
//  typeB
//
//  Created by Vehan Hemsara on 02/09/2025.
//

@testable import typeB
import XCTest

struct MockDTO: DTO {
    let name: String
    let value: Int
    
    func toMap() -> [String: Any] {
        return [
            "name": name,
            "value": value
        ]
    }
}

class EndpointTests: XCTestCase {
    private let testURL = "/api/users"
    private let testBaseURL = "https://api.example.com"
    private let testDescription = "Get users endpoint"
    private let testTokenKey = "Bearer"
    private let mockDTO = MockDTO(name: "test", value: 42)
    
    // MARK: - Initialization Tests
    
    func test_endpointInit_withRequiredParameters_createsEndpointSuccessfully() {
        // Given & When
        let endpoint = Endpoint<MockDTO>(
            url: testURL,
            method: .GET
        )
        
        // Then
        XCTAssertEqual(endpoint.url, testURL)
        XCTAssertEqual(endpoint.method, .GET)
        XCTAssertNil(endpoint.description)
        XCTAssertNil(endpoint.baseURL)
        XCTAssertNil(endpoint.tokenKey)
        XCTAssertTrue(endpoint.isProtected)
        XCTAssertFalse(endpoint.dtoNullable)
        XCTAssertFalse(endpoint.forceBody)
        XCTAssertNil(endpoint.queryParameter)
        XCTAssertNil(endpoint.dto)
    }
    
    func test_endpointInit_withAllParameters_createsEndpointSuccessfully() {
        // Given
        let queryParams = [QParam(key: "page", value: "1")]
        
        // When
        let endpoint = Endpoint<MockDTO>(
            url: testURL,
            method: .POST,
            description: testDescription,
            baseURL: testBaseURL,
            tokenKey: testTokenKey,
            isProtected: false,
            dtoNullable: true,
            forceBody: true,
            queryParameter: queryParams,
            dto: mockDTO
        )
        
        // Then
        XCTAssertEqual(endpoint.url, testURL)
        XCTAssertEqual(endpoint.method, .POST)
        XCTAssertEqual(endpoint.description, testDescription)
        XCTAssertEqual(endpoint.baseURL, testBaseURL)
        XCTAssertEqual(endpoint.tokenKey, testTokenKey)
        XCTAssertFalse(endpoint.isProtected)
        XCTAssertTrue(endpoint.dtoNullable)
        XCTAssertTrue(endpoint.forceBody)
        XCTAssertEqual(endpoint.queryParameter?.count, 1)
        XCTAssertEqual(endpoint.queryParameter?.first?.key, "page")
        XCTAssertNotNil(endpoint.dto)
    }
    
    // MARK: - Copy Methods Tests
    
    func test_copyWithURL_withNewURL_returnsNewEndpointWithCombinedURL() {
        // Given
        let originalEndpoint = Endpoint<MockDTO>(
            url: testURL,
            method: .GET,
            description: testDescription,
            isProtected: false
        )
        originalEndpoint.dto = mockDTO
        originalEndpoint.queryParameter = [QParam(key: "test", value: "value")]
        
        // When
        let newEndpoint = originalEndpoint.copyWithURL("/123")
        
        // Then
        XCTAssertEqual(newEndpoint.url, testURL + "/123")
        XCTAssertEqual(newEndpoint.method, .GET)
        XCTAssertEqual(newEndpoint.description, testDescription)
        XCTAssertFalse(newEndpoint.isProtected)
        XCTAssertNotNil(newEndpoint.dto)
        XCTAssertEqual(newEndpoint.queryParameter?.count, 1)
    }
    
    func test_copyWithURL_withEmptyURL_returnsEndpointWithSameURL() {
        // Given
        let originalEndpoint = Endpoint<MockDTO>(
            url: testURL,
            method: .GET
        )
        
        // When
        let newEndpoint = originalEndpoint.copyWithURL("")
        
        // Then
        XCTAssertEqual(newEndpoint.url, testURL)
    }
    
    func test_copyWithDTO_withNewDTO_returnsNewEndpointWithNewDTO() {
        // Given
        let originalEndpoint = Endpoint<MockDTO>(
            url: testURL,
            method: .POST,
            dto: mockDTO
        )
        let newMockDTO = MockDTO(name: "newTest", value: 100)
        
        // When
        let newEndpoint = originalEndpoint.copyWithDTO(newMockDTO)
        
        // Then
        XCTAssertEqual(newEndpoint.url, testURL)
        XCTAssertEqual(newEndpoint.method, .POST)
        XCTAssertEqual(newEndpoint.dto?.name, "newTest")
        XCTAssertEqual(newEndpoint.dto?.value, 100)
    }
    
    func test_copyWithDTO_preservesOtherProperties() {
        // Given
        let originalEndpoint = Endpoint<MockDTO>(
            url: testURL,
            method: .PUT,
            description: testDescription,
            baseURL: testBaseURL,
            isProtected: false
        )
        originalEndpoint.queryParameter = [QParam(key: "test", value: "value")]
        
        // When
        let newEndpoint = originalEndpoint.copyWithDTO(mockDTO)
        
        // Then
        XCTAssertEqual(newEndpoint.url, testURL)
        XCTAssertEqual(newEndpoint.method, .PUT)
        XCTAssertEqual(newEndpoint.description, testDescription)
        XCTAssertEqual(newEndpoint.baseURL, testBaseURL)
        XCTAssertFalse(newEndpoint.isProtected)
        XCTAssertEqual(newEndpoint.queryParameter?.count, 1)
    }
    
    // MARK: - Parameter Methods Tests
    
    func test_setParams_withValidParams_setsQueryParameters() {
        // Given
        let endpoint = Endpoint<MockDTO>(url: testURL, method: .GET)
        let params = [
            QParam(key: "page", value: "1"),
            QParam(key: "limit", value: "10")
        ]
        
        // When
        endpoint.setParams(params)
        
        // Then
        XCTAssertEqual(endpoint.queryParameter?.count, 2)
        XCTAssertEqual(endpoint.queryParameter?[0].key, "page")
        XCTAssertEqual(endpoint.queryParameter?[0].value, "1")
        XCTAssertEqual(endpoint.queryParameter?[1].key, "limit")
        XCTAssertEqual(endpoint.queryParameter?[1].value, "10")
    }
    
    func test_setParams_withEmptyParams_setsEmptyQueryParameters() {
        // Given
        let endpoint = Endpoint<MockDTO>(url: testURL, method: .GET)
        
        // When
        endpoint.setParams([])
        
        // Then
        XCTAssertEqual(endpoint.queryParameter?.count, 0)
    }
    
    func test_setParams_replacesExistingParams() {
        // Given
        let endpoint = Endpoint<MockDTO>(url: testURL, method: .GET)
        let initialParams = [QParam(key: "old", value: "value")]
        let newParams = [QParam(key: "new", value: "value")]
        endpoint.setParams(initialParams)
        
        // When
        endpoint.setParams(newParams)
        
        // Then
        XCTAssertEqual(endpoint.queryParameter?.count, 1)
        XCTAssertEqual(endpoint.queryParameter?.first?.key, "new")
    }
    
    // MARK: - HTTP Method Tests
    
    func test_getHTTPMethod_withGETMethod_returnsGETString() {
        // Given
        let endpoint = Endpoint<MockDTO>(url: testURL, method: .GET)
        
        // When
        let method = endpoint.getHTTPMethod()
        
        // Then
        XCTAssertEqual(method, HTTPMethod.GET.rawValue)
    }
    
    func test_getHTTPMethod_withPOSTMethod_returnsPOSTString() {
        // Given
        let endpoint = Endpoint<MockDTO>(url: testURL, method: .POST)
        
        // When
        let method = endpoint.getHTTPMethod()
        
        // Then
        XCTAssertEqual(method, HTTPMethod.POST.rawValue)
    }
    
    func test_getHTTPMethod_withPUTMethod_returnsPUTString() {
        // Given
        let endpoint = Endpoint<MockDTO>(url: testURL, method: .PUT)
        
        // When
        let method = endpoint.getHTTPMethod()
        
        // Then
        XCTAssertEqual(method, HTTPMethod.PUT.rawValue)
    }
    
    func test_getHTTPMethod_withDELETEMethod_returnsDELETEString() {
        // Given
        let endpoint = Endpoint<MockDTO>(url: testURL, method: .DELETE)
        
        // When
        let method = endpoint.getHTTPMethod()
        
        // Then
        XCTAssertEqual(method, HTTPMethod.DELETE.rawValue)
    }
    
    // MARK: - DTO Validation Tests
    
    func test_checkDTO_withPOSTMethodAndNullDTO_throwsApiError() {
        // Given
        let endpoint = Endpoint<MockDTO>(
            url: testURL,
            method: .POST,
            dtoNullable: false
        )
        
        // When & Then
        XCTAssertThrowsError(try endpoint.checkDTO()) { error in
            guard let apiError = error as? ApiError else {
                XCTFail("Expected ApiError")
                return
            }
            XCTAssertEqual(apiError.message, "DTO is not set for the endpoint.")
        }
    }
}
