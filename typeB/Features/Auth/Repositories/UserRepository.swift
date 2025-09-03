//
//  UserRepository.swift
//  typeB
//
//  Created by Vehan Hemsara on 02/09/2025.
//

import Foundation

class UserRepository: UserRepositoryProtocol {
    func login(email: String, password: String) async throws -> LoginResponse {
        let loginDTO = LoginDTO(username: email, password: password)
        let endpoint = EndPoints.loginEndpoint.copyWithDTO(loginDTO)
        
        do {
            let response = try await ApiService.sendRequest(endpoint: endpoint)
            
            guard let data = response.data else {
                throw ApiError(message: "No data received from server")
            }
            
            return try parseLoginResponse(from: data)
            
        } catch let apiError as ApiError {
            throw apiError
        } catch {
            throw ApiError(message: "Login failed: \(error.localizedDescription)")
        }
    }
    
    func fetchCurrentUser() async throws -> User {
        let endpoint = EndPoints.getCurrentUserEndpoint
        
        do {
            let response = try await ApiService.sendRequest(endpoint: endpoint)
            
            guard let data = response.data else {
                throw ApiError(message: "No data received from server")
            }
            
            return try parseUserResponse(from: data)
            
        } catch let apiError as ApiError {
            throw apiError
        } catch {
            throw ApiError(message: "Failed to fetch user: \(error.localizedDescription)")
        }
    }
    
    func parseLoginResponse(from data: [String: Any]) throws -> LoginResponse {
        do {
            let jsonData = try JSONSerialization.data(withJSONObject: data)
            let loginResponse = try JSONDecoder().decode(LoginResponse.self, from: jsonData)
            return loginResponse
        } catch {
            throw ApiError(message: "Failed to parse login response: \(error.localizedDescription)")
        }
    }
    
    func parseUserResponse(from data: [String: Any]) throws -> User {
        do {
            let jsonData = try JSONSerialization.data(withJSONObject: data)
            let user = try JSONDecoder().decode(User.self, from: jsonData)
            return user
        } catch {
            throw ApiError(message: "Failed to parse user response: \(error.localizedDescription)")
        }
    }
}
