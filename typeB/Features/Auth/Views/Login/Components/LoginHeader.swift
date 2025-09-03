//
//  LoginHeader.swift
//  typeB
//
//  Created by Vehan Hemsara on 31/08/2025.
//

import SwiftUI

// MARK: - Login Header Component

struct LoginHeader: View {
    // MARK: - Properties
    
    let appName: String
    let welcomeMessage: String
    let showStatusBar: Bool
    let backgroundColor: Color
    
    // MARK: - Initializer
    
    init(
        appName: String = "NewsBay",
        welcomeMessage: String = "Welcome Back",
        showStatusBar: Bool = true,
        backgroundColor: Color = .primary1
    ) {
        self.appName = appName
        self.welcomeMessage = welcomeMessage
        self.showStatusBar = showStatusBar
        self.backgroundColor = backgroundColor
    }
    
    // MARK: - Body
    
    var body: some View {
        ZStack {
            // Gradient Background
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(red: 0x12/255.0, green: 0x79/255.0, blue: 0x70/255.0), // #127970
                    Color(red: 0x41/255.0, green: 0xac/255.0, blue: 0x85/255.0) // #41AC85
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea(.all, edges: .top)
            
            VStack {
                Spacer()
                
                Image("logo")
                Text(appName)
                    .h1()
                    .foregroundColor(.white)
                    .padding(.bottom, 30)
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: UIScreen.main.bounds.height * 0.4)
    }
    
    private var welcomeMessageView: some View {
        Text(welcomeMessage)
            .font(.system(size: 28, weight: .bold))
            .foregroundColor(.onSurface)
            .multilineTextAlignment(.center)
    }
}

// MARK: - Preview

#if DEBUG
struct LoginHeader_Previews: PreviewProvider {
    static var previews: some View {
        VStack(spacing: 0) {
            LoginHeader()
            
            Color.appWhite
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .ignoresSafeArea()
        .previewDisplayName("Login Header")
    }
}
#endif
