//
//  LoginDTO.swift
//  typeB
//
//  Created by Vehan Hemsara on 04/09/2025.
//

import Foundation

struct LoginDTO: DTO {
    let username: String
    let password: String

    init(username: String, password: String, expiresInMins: Int = 30) {
        self.username = username
        self.password = password
    }

    func toMap() -> [String: Any] {
        return [
            "username": username,
            "password": password
        ]
    }
}
