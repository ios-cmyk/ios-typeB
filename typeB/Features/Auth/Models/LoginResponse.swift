//
//  LoginResponse.swift
//  typeB
//
//  Created by Vehan Hemsara on 02/09/2025.
//

import SwiftUI

struct LoginResponse: Decodable {
    let accessToken: String
    let refreshToken: String
    let id: Int
    let username: String
    let email: String
    let firstName: String
    let lastName: String
    let gender: String
    let image: String

    var user: User {
        User(id: id, username: username, email: email,
             firstName: firstName, lastName: lastName,
             gender: gender, image: image)
    }
}
