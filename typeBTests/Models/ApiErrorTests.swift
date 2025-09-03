//
//  ApiErrorTests.swift
//  typeB
//
//  Created by Vehan Hemsara on 02/09/2025.
//

@testable import typeB
import XCTest

class ApiErrorTests: XCTestCase {
    func test_init_withMessageAndStatus_setsCorrectProperties() {
        let error = ApiError(message: "Not Found", status: .notFound)
        XCTAssertEqual(error.message, "Not Found")
        XCTAssertEqual(error.status, .notFound)
        XCTAssertNil(error.data)
    }

    func test_init_withAdditionalData_preservesData() {
        let metadata: [String: Any] = ["field": "email"]
        let error = ApiError(message: "Validation Failed", status: .badRequest, data: metadata)
        XCTAssertEqual(error.message, "Validation Failed")
        XCTAssertEqual(error.status, .badRequest)
        XCTAssertEqual(error.data?["field"] as? String, "email")
    }

    func test_init_withDefaultStatus_usesUnknownStatus() {
        let error = ApiError(message: "Unexpected Error")
        XCTAssertEqual(error.status, .unknown)
    }
}
