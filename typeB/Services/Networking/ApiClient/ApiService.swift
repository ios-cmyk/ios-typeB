import Foundation
import SwiftUI

// MARK: - Main API Service

class ApiService: BaseApiService {
    private static let session: URLSession = {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 30.0 // Increased timeout
        config.timeoutIntervalForResource = 30.0 // Increased timeout
        return URLSession(configuration: config)
    }()
    
    // Send a regular HTTP request with token refresh logic
    static func sendRequest<T: DTO>(endpoint: Endpoint<T>, isFormUrlEncoded: Bool = false) async throws -> ApiResponse {
        do {
            return try await executeRequest(endpoint: endpoint, isFormUrlEncoded: isFormUrlEncoded)
        } catch let error as ApiError {
            if error.status == .unauthorized && endpoint.isProtected {
                // Try to refresh token and retry the request once
                do {
                    try await BaseApiService.refreshToken()
                    // Retry the request with new token
                    return try await executeRequest(endpoint: endpoint, isFormUrlEncoded: isFormUrlEncoded)
                } catch {
                    // If refresh fails, rethrow the original unauthorized error
                    throw error
                }
            } else {
                // For other errors, just rethrow
                throw error
            }
        }
    }
    
    // Extracted the request execution logic to a separate method for reusability
    private static func executeRequest<T: DTO>(endpoint: Endpoint<T>, isFormUrlEncoded: Bool) async throws -> ApiResponse {
        do {
            let url = try buildURL(endpoint: endpoint)
            let request = try await buildRequest(endpoint: endpoint, url: url, isFormUrlEncoded: isFormUrlEncoded)
            
            if EndPoints.showApiLogs {
                logRequest(url: url.absoluteString, data: endpoint.dto?.toMap(), method: endpoint.getHTTPMethod())
            }
            
            print("🟡 Making network request to: \(url.absoluteString)")
            let (data, response) = try await session.data(for: request)
            print("🟢 Network request completed successfully")
            
            guard let httpResponse = response as? HTTPURLResponse else {
                print("🔴 Invalid response type")
                throw ApiError(message: "Invalid response type")
            }
            
            print("🟡 HTTP Status Code: \(httpResponse.statusCode)")
            
            if EndPoints.showApiLogs {
                logResponse(url: url.absoluteString, statusCode: httpResponse.statusCode, data: data)
            }
            
            return try handleResponse(data: data, response: httpResponse, endpoint: endpoint)
            
        } catch let error as ApiError {
            print("🔴 ApiError caught: \(error.message)")
            throw error
        } catch {
            print("🔴 Raw error caught: \(error)")
            print("🔴 Error type: \(type(of: error))")
            print("🔴 Error description: \(error.localizedDescription)")
            
            if let urlError = error as? URLError {
                print("🔴 URLError code: \(urlError.code.rawValue)")
                print("🔴 URLError description: \(urlError.localizedDescription)")
                throw handleURLError(urlError)
            }
            print("🔴 Unknown error occurred: \(error)")
            throw ApiError(message: "Something went wrong: \(error.localizedDescription)")
        }
    }
    
    // Build URL with query parameters
    static func buildURL<T: DTO>(endpoint: Endpoint<T>) throws -> URL {
        var urlString = "\(EndPoints.baseURL)\(endpoint.url)"
        
        // Handle query parameters
        if let queryParams = endpoint.queryParameter, !queryParams.isEmpty {
            var urlComponents = URLComponents(string: urlString)
            var queryItems: [URLQueryItem] = []
            
            for param in queryParams {
                queryItems.append(URLQueryItem(name: param.key, value: param.value))
            }
            
            urlComponents?.queryItems = queryItems
            urlString = urlComponents?.string ?? urlString
        }
        
        print("🟡 Final URL: \(urlString)")
        
        guard let url = URL(string: urlString) else {
            print("🔴 Invalid URL: \(urlString)")
            throw ApiError(message: "Invalid URL: \(urlString)")
        }
        
        return url
    }
    
    // Build URLRequest with form-url-encoded support
    static func buildRequest<T: DTO>(endpoint: Endpoint<T>, url: URL, isFormUrlEncoded: Bool = false) async throws -> URLRequest {
        var request = URLRequest(url: url)
        request.httpMethod = endpoint.getHTTPMethod()
        
        // Get headers
        let headers = await getHeaders(endpoint.isProtected, endpoint.tokenKey, isFormUrlEncoded)
        for (key, value) in headers {
            request.setValue(value, forHTTPHeaderField: key)
        }
        
        print("🟡 Request headers: \(headers)")
        
        // Check DTO requirements
        try endpoint.checkDTO()
        
        // Add body for non-GET requests
        if endpoint.method != .GET {
            if let dto = endpoint.dto {
                let bodyMap = dto.toMap()
                
                if isFormUrlEncoded {
                    // Form URL encoded body
                    let formBody = bodyMap.compactMap { key, value in
                        guard let encodedKey = key.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
                              let encodedValue = String(describing: value).addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed)
                        else {
                            return nil
                        }
                        return "\(encodedKey)=\(encodedValue)"
                    }.joined(separator: "&")
                    
                    request.httpBody = formBody.data(using: .utf8)
                    request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
                } else {
                    // JSON body
                    let jsonData = try JSONSerialization.data(withJSONObject: bodyMap)
                    request.httpBody = jsonData
                }
            }
        }
        
        return request
    }
    
    // Handle HTTP response
    static func handleResponse<T: DTO>(data: Data, response: HTTPURLResponse, endpoint: Endpoint<T>) throws -> ApiResponse {
        let statusCode = response.statusCode
        print("🟡 Processing response with status code: \(statusCode)")
        
        // Parse response data
        var responseData: [String: Any]?
        if !data.isEmpty {
            do {
                if let json = try JSONSerialization.jsonObject(with: data) as? [String: Any] {
                    responseData = json
                } else if let jsonArray = try JSONSerialization.jsonObject(with: data) as? [Any] {
                    responseData = ["data": jsonArray]
                }
            } catch {
                print("🟡 JSON parsing failed, treating as raw data")
                // If JSON parsing fails, treat as success if status code is good
                if statusCode >= 200 && statusCode < 300 {
                    responseData = [:]
                }
            }
        }
        
        // Success response
        if statusCode >= 200 && statusCode < 300 {
            print("🟢 Success response with status: \(statusCode)")
            return ApiResponse(
                success: true,
                status: .success,
                data: responseData ?? [:]
            )
        }
        
        // Handle 401 by throwing ApiError - will be caught in the main sendRequest method
        if statusCode == 401 {
            print("🔴 Unauthorized response (401)")
            throw ApiError(
                message: "Invalid Credentials",
                status: .unauthorized
            )
        }
        
        // Error response
        let errorMessage = extractErrorMessage(from: responseData, statusCode: statusCode)
        print("🔴 Error response: \(errorMessage)")
        throw ApiError(
            message: errorMessage,
            status: ErrorMessageHelper.fromCode(statusCode),
            data: responseData
        )
    }
    
    // Extract error message from response
    static func extractErrorMessage(from data: [String: Any]?, statusCode: Int) -> String {
        if let data = data {
            if let errorCode = data["error_code"] as? String {
                return ErrorMessageHelper.getMessage(errorCode)
            }
            
            if let message = data["Message"] as? String {
                return message
            }
            
            if let message = data["message"] as? String {
                return message
            }
            
            if let error = data["error"] as? String {
                return error
            }
        }
        
        return getDefaultErrorMessage(for: statusCode)
    }
    
    // Get default error message for status codes
    static func getDefaultErrorMessage(for statusCode: Int) -> String {
        switch statusCode {
        case 400:
            return "Bad Request"
        case 401:
            return "Unauthorized"
        case 403:
            return "Forbidden"
        case 404:
            return "Not Found"
        case 500:
            return "Internal Server Error"
        default:
            return "Unknown error"
        }
    }
    
    // Handle URLError with better debugging
    static func handleURLError(_ error: URLError) -> ApiError {
        print("🔴 URLError details:")
        print("   Code: \(error.code.rawValue)")
        print("   Description: \(error.localizedDescription)")
        print("   Failure URL: \(error.failureURLString ?? "N/A")")
        
        switch error.code {
        case .notConnectedToInternet:
            return ApiError(
                message: "No internet connection",
                status: .noInternet
            )
        case .networkConnectionLost:
            return ApiError(
                message: "Network connection lost",
                status: .noInternet
            )
        case .timedOut:
            return ApiError(
                message: "The request timed out",
                status: .timeout
            )
        case .cannotFindHost:
            return ApiError(
                message: "Cannot find host",
                status: .unknown
            )
        case .cannotConnectToHost:
            return ApiError(
                message: "Cannot connect to host",
                status: .unknown
            )
        case .dnsLookupFailed:
            return ApiError(
                message: "DNS lookup failed",
                status: .unknown
            )
        case .unsupportedURL:
            return ApiError(
                message: "Unsupported URL",
                status: .unknown
            )
        default:
            return ApiError(
                message: "Network error: \(error.localizedDescription)",
                status: .unknown
            )
        }
    }
    
    // MARK: - Logging Methods

    private static func logRequest(url: String, data: [String: Any]?, method: String) {
        print("""
        ════════════════════════════════════════════════════════════════════════════════════════════════
              API REQUEST           🐶
        ════════════════════════════════════════════════════════════════════════════════════════════════
              URL       :- \(url)
              Method    :- \(method)
              Data      :- \(data ?? [:])


        ════════════════════════════════════════════════════════════════════════════════════════════════
        """)
    }
    
    private static func logResponse(url: String, statusCode: Int, data: Data) {
        let responseString = String(data: data, encoding: .utf8) ?? "Unable to decode response"
        print("""
        ════════════════════════════════════════════════════════════════════════════════════════════════
              API RESPONSE    🐶
        ════════════════════════════════════════════════════════════════════════════════════════════════
              URL       :- \(url)
              StatusCode:- \(statusCode)
              Response  :-

        \(responseString)

        ════════════════════════════════════════════════════════════════════════════════════════════════
        """)
    }
}
