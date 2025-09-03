//
//  ApiResponseTests.swift
//  typeB
//
//  Created by Vehan Hemsara on 02/09/2025.
//

@testable import typeB
import XCTest

class ApiResponseTests: XCTestCase {
    func test_init_withSuccessTrue_setsCorrectValues() {
        let response = ApiResponse(success: true, status: .success, data: ["id": 1])
        XCTAssertTrue(response.success)
        XCTAssertEqual(response.status, .success)
        XCTAssertEqual(response.data?["id"] as? Int, 1)
    }

    func test_init_withSuccessFalse_setsCorrectValues() {
        let response = ApiResponse(success: false, status: .failure)
        XCTAssertFalse(response.success)
        XCTAssertEqual(response.status, .failure)
        XCTAssertNil(response.data)
    }

    func test_init_withEmptyData_returnsNilData() {
        let response = ApiResponse(success: true, status: .success, data: [:])
        XCTAssertEqual(response.data?.count, 0)
    }
}
