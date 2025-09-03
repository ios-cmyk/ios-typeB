//
//  Endpoint.swift
//  typeB
//
//  Created by Vehan Hemsara on 31/08/2025.
//

import Foundation

// MARK: - Endpoint Model

class Endpoint<T: DTO> {
    let url: String
    let method: HTTPMethod
    let description: String?
    let baseURL: String?
    let tokenKey: String?
    let isProtected: Bool
    let dtoNullable: Bool
    let forceBody: Bool
    
    var queryParameter: [QParam]?
    var dto: T?
    
    init(
        url: String,
        method: HTTPMethod,
        description: String? = nil,
        baseURL: String? = nil,
        tokenKey: String? = nil,
        isProtected: Bool = true,
        dtoNullable: Bool = false,
        forceBody: Bool = false,
        queryParameter: [QParam]? = nil,
        dto: T? = nil
    ) {
        self.url = url
        self.method = method
        self.description = description
        self.baseURL = baseURL
        self.tokenKey = tokenKey
        self.isProtected = isProtected
        self.dtoNullable = dtoNullable
        self.forceBody = forceBody
        self.queryParameter = queryParameter
        self.dto = dto
    }
    
    func copyWithURL(_ newUrl: String) -> Endpoint<T> {
        let endpoint = Endpoint<T>(
            url: self.url + newUrl,
            method: self.method,
            description: self.description,
            baseURL: self.baseURL,
            tokenKey: self.tokenKey,
            isProtected: self.isProtected,
            dtoNullable: self.dtoNullable,
            forceBody: self.forceBody
        )
        endpoint.queryParameter = self.queryParameter
        endpoint.dto = self.dto
        return endpoint
    }
    
    func copyWithDTO(_ newDto: T) -> Endpoint<T> {
        let endpoint = Endpoint<T>(
            url: self.url,
            method: self.method,
            description: self.description,
            baseURL: self.baseURL,
            tokenKey: self.tokenKey,
            isProtected: self.isProtected,
            dtoNullable: self.dtoNullable,
            forceBody: self.forceBody
        )
        endpoint.queryParameter = self.queryParameter
        endpoint.dto = newDto
        return endpoint
    }
    
    func setParams(_ params: [QParam]) {
        self.queryParameter = params
    }
    
    func getHTTPMethod() -> String {
        print("The http method was \(self.method)")
        return self.method.rawValue
    }
    
    func checkDTO() throws {
        if self.method == .POST, !self.dtoNullable, self.dto == nil {
            throw ApiError(message: "DTO is not set for the endpoint.")
        }
    }
}
