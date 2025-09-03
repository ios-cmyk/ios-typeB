//
//  Environment.swift
//  typeB
//
//  Created by Vehan Hemsara on 31/08/2025.
//

import Foundation

// MARK: - Environment Configuration

enum Environment {
    case STG, PROD, DEV
}

// MARK: - HTTP Method Enum

enum HTTPMethod: String, CaseIterable {
    case GET
    case POST
    case PATCH
    case DELETE
    case PUT
}

// MARK: - Error Models

enum ErrorStatus {
    case success
    case unauthorized
    case noInternet
    case timeout
    case serverError
    case unknown
    case notFound
    case badRequest
}

enum RequestStatus {
    case success
    case failure
    case loading
}

struct ApiError: Error {
    let message: String
    let status: ErrorStatus
    let data: [String: Any]?

    init(message: String, status: ErrorStatus = .unknown, data: [String: Any]? = nil) {
        self.message = message
        self.status = status
        self.data = data
    }
}

struct ApiResponse {
    let success: Bool
    let status: RequestStatus
    let data: [String: Any]?

    init(success: Bool, status: RequestStatus, data: [String: Any]? = nil) {
        self.success = success
        self.status = status
        self.data = data
    }
}

// MARK: - Protocol Definitions

protocol DTO {
    func toMap() -> [String: Any]
}

// MARK: - Supporting Models

struct QParam {
    let key: String
    let value: String

    func toMap() -> [String: String] {
        return [key: value]
    }
}

// MARK: - Error Helper

class ErrorMessageHelper {
    static func getMessage(_ errorCode: String) -> String {
        // Add your error code mapping here
        switch errorCode {
        case "UNAUTHORIZED":
            return "You are not authorized to perform this action"
        case "INVALID_CREDENTIALS":
            return "Invalid username or password"
        case "NETWORK_ERROR":
            return "Network connection failed"
        default:
            return "An unexpected error occurred"
        }
    }

    static func fromCode(_ statusCode: Int) -> ErrorStatus {
        switch statusCode {
        case 200...299:
            return .success
        case 401:
            return .unauthorized
        case 408:
            return .timeout
        case 500...599:
            return .serverError
        default:
            return .unknown
        }
    }
}
