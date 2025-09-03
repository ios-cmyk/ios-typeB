//
//  SignUpView.swift
//  typeB
//
//  Created by Vehan Hemsara on 02/09/2025.
//

import SwiftUI

struct SignUpView: View {
    @State private var showLogin = false

    var body: some View {
        NavigationStack {
            GeometryReader { _ in
                VStack(spacing: 0) {
                    LoginHeader()

                    ScrollView {
                        SignUpForm(
                            onGoogleSignUp: {
                                print("Google sign up tapped")
                            },
                            onLogin: {
                                print("Login tapped")
                                showLogin = true
                            }
                        )
                        .padding(.top, 32)
                    }
                }
            }
            .navigationDestination(isPresented: $showLogin) {
                LoginView()
                    .navigationBarBackButtonHidden(true)
            }
            .navigationBarHidden(true)
        }
        .ignoresSafeArea(.all, edges: .top)
    }
}

// MARK: - Previews

struct SignUpView_Previews: PreviewProvider {
    static var previews: some View {
        Group {
            SignUpView()
                .previewDisplayName("Default")
        }
    }
}
