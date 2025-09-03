import Foundation

// MARK: - Base API Service

class BaseApiService {
    static func getHeaders(_ isProtected: Bool, _ tokenKey: String?, _ isFormUrlEncoded: Bool = false) async -> [String: String] {
        var headers = [
            "Accept": "application/json"
        ]
        
        if !isFormUrlEncoded {
            headers["Content-Type"] = "application/json"
        }
        
        if isProtected {
            if let token = await getAuthToken(tokenKey: tokenKey) {
                headers["Authorization"] = "Bearer \(token)"
            }
        }
        
        return headers
    }
    
    private static func getAuthToken(tokenKey: String?) async -> String? {
        // Implement your token retrieval logic here
        // This could be from UserDefaults, Keychain, or other secure storage
        
        if let customTokenKey = tokenKey {
            return UserDefaults.standard.string(forKey: customTokenKey)
        }
        
        // Default token key
        return UserDefaults.standard.string(forKey: "auth_token")
    }
    
    // Token refresh logic
    static func refreshToken() async throws {
        guard let refreshToken = getRefreshToken() else {
            throw ApiError(
                message: "No refresh token available",
                status: .unauthorized
            )
        }
        
        // Create refresh endpoint
        let refreshEndpoint = Endpoint<RefreshTokenDTO>(
            url: "/auth/refresh", // Update with your actual refresh endpoint
            method: .POST,
            isProtected: false
        )
        
        let refreshDto = RefreshTokenDTO(refreshToken: refreshToken)
        let endpointWithDto = refreshEndpoint.copyWithDTO(refreshDto)
        
        do {
            let response = try await performTokenRefresh(endpoint: endpointWithDto)
            
            if let data = response.data,
               let newToken = data["access_token"] as? String
            {
                saveAuthToken(newToken)
                
                // Save new refresh token if provided
                if let newRefreshToken = data["refresh_token"] as? String {
                    saveRefreshToken(newRefreshToken)
                }
            } else {
                throw ApiError(
                    message: "Invalid token refresh response",
                    status: .unauthorized
                )
            }
            
        } catch {
            // Clear tokens if refresh fails
            clearAuthToken()
            clearRefreshToken()
            throw ApiError(
                message: "Token refresh failed",
                status: .unauthorized
            )
        }
    }
    
    // Separate method to avoid recursion in token refresh
    private static func performTokenRefresh<T: DTO>(endpoint: Endpoint<T>) async throws -> ApiResponse {
        let url = try buildRefreshURL(endpoint: endpoint)
        let request = try buildRefreshRequest(endpoint: endpoint, url: url)
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw ApiError(message: "Invalid response type")
        }
        
        if httpResponse.statusCode >= 200 && httpResponse.statusCode < 300 {
            var responseData: [String: Any]?
            if !data.isEmpty {
                responseData = try JSONSerialization.jsonObject(with: data) as? [String: Any]
            }
            
            return ApiResponse(
                success: true,
                status: .success,
                data: responseData ?? [:]
            )
        } else {
            throw ApiError(
                message: "Token refresh failed",
                status: .unauthorized
            )
        }
    }
    
    private static func buildRefreshURL<T: DTO>(endpoint: Endpoint<T>) throws -> URL {
        let urlString = "\(EndPoints.baseURL)\(endpoint.url)"
        guard let url = URL(string: urlString) else {
            throw ApiError(message: "Invalid URL: \(urlString)")
        }
        return url
    }
    
    private static func buildRefreshRequest<T: DTO>(endpoint: Endpoint<T>, url: URL) throws -> URLRequest {
        var request = URLRequest(url: url)
        request.httpMethod = endpoint.getHTTPMethod()
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        
        if let dto = endpoint.dto {
            let jsonData = try JSONSerialization.data(withJSONObject: dto.toMap())
            request.httpBody = jsonData
        }
        
        return request
    }
    
    // Helper method to store auth token
    static func saveAuthToken(_ token: String, tokenKey: String? = nil) {
        let key = tokenKey ?? "auth_token"
        UserDefaults.standard.set(token, forKey: key)
    }
    
    // Helper method to clear auth token
    static func clearAuthToken(tokenKey: String? = nil) {
        let key = tokenKey ?? "auth_token"
        UserDefaults.standard.removeObject(forKey: key)
    }
    
    // Helper methods for refresh token
    static func saveRefreshToken(_ token: String) {
        UserDefaults.standard.set(token, forKey: "refresh_token")
    }
    
    static func getRefreshToken() -> String? {
        return UserDefaults.standard.string(forKey: "refresh_token")
    }
    
    static func clearRefreshToken() {
        UserDefaults.standard.removeObject(forKey: "refresh_token")
    }
    
    // Helper method to clear all tokens
    static func clearAllTokens() {
        clearAuthToken()
        clearRefreshToken()
    }
    
    // Check if user is authenticated
    static func isAuthenticated() -> Bool {
        return UserDefaults.standard.string(forKey: "auth_token") != nil
    }
    
    // Get current auth token (synchronous)
    static func getCurrentToken() -> String? {
        return UserDefaults.standard.string(forKey: "auth_token")
    }
}

// MARK: - Refresh Token DTO

struct RefreshTokenDTO: DTO {
    let refreshToken: String
    
    func toMap() -> [String: Any] {
        return [
            "refresh_token": refreshToken
        ]
    }
}
