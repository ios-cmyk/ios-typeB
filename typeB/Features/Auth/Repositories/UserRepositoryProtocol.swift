//
//  UserRepositoryProtocol.swift
//  typeB
//
//  Created by Vehan Hemsara on 02/09/2025.
//

import Foundation

protocol UserRepositoryProtocol {
    func login(email: String, password: String) async throws -> LoginResponse
    func fetchCurrentUser() async throws -> User
}
