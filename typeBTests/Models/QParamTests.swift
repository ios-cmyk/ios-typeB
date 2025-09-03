//
//  QParamTests.swift
//  typeB
//
//  Created by Vehan Hemsara on 02/09/2025.
//

@testable import typeB
import XCTest

class QParamTests: XCTestCase {
    func test_toMap_withValidKeyAndValue_returnsCorrectDictionary() {
        let param = QParam(key: "id", value: "123")
        let map = param.toMap()
        XCTAssertEqual(map["id"], "123")
    }

    func test_toMap_withEmptyKey_returnsDictionaryWithEmptyKey() {
        let param = QParam(key: "", value: "value")
        let map = param.toMap()
        XCTAssertEqual(map[""], "value")
    }

    func test_toMap_withEmptyValue_returnsDictionaryWithEmptyValue() {
        let param = QParam(key: "token", value: "")
        let map = param.toMap()
        XCTAssertEqual(map["token"], "")
    }
}
