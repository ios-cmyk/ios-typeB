//
//  HomeHeaderView.swift
//  typeB
//
//  Created by Vehan Hemsara on 02/09/2025.
//

import SwiftUI

struct HomeHeaderView: View {
    @EnvironmentObject var sessionManager: SessionManager
    
    var body: some View {
        HStack {
            Text(greetingText)
                .lexendSemiBold(25)
                .fontWeight(.bold)
                .foregroundColor(AppColorPalette.Neutral.onSurface)

            Spacer()

            CustomAvatar.user(
                name: userInitials,
                
                size: .small
            )
        }
        .padding(.horizontal, 16)
        .padding(.top, 8)
    }
    
    // MARK: - Computed Properties
    
    private var greetingText: String {
        let hour = Calendar.current.component(.hour, from: Date())
        
        switch hour {
        case 5..<12:
            return "Good Morning"
        case 12..<17:
            return "Good Afternoon"
        case 17..<22:
            return "Good Evening"
        default:
            return "Good Night"
        }
    }
    
    private var userInitials: String {
        guard let user = sessionManager.currentUser else {
            return "U"
        }
        
        let firstInitial = user.firstName.first?.uppercased() ?? ""
        let lastInitial = user.lastName.first?.uppercased() ?? ""
        
        if firstInitial.isEmpty && lastInitial.isEmpty {
            return "U"
        }
        
        return firstInitial + lastInitial
    }
}

#Preview {
    HomeHeaderView()
        .environmentObject(SessionManager.shared)
}
