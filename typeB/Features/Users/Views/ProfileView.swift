//
//  ProfileView.swift
//  typeB
//
//  Created by Vehan Hemsara on 31/08/2025.
//

import SwiftUI

struct ProfileView: View {
    @StateObject private var sessionManager = SessionManager.shared
    @State private var showingLogoutAlert = false
    
    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(spacing: 0) {
                    profileHeader
                    
                    profileInfo
                    
                    menuItems
                }
            }
        }
        .background(Color.white)
        .navigationBarHidden(true)
        .alert("Log Out", isPresented: $showingLogoutAlert) {
            Button("Cancel", role: .cancel) {}
            Button("Log Out", role: .destructive) {
                handleLogout()
            }
        } message: {
            Text("Are you sure you want to log out?")
        }
    }
    
    // MARK: - Profile Header

    private var profileHeader: some View {
        HStack {
            Button(action: {}) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(.black)
            }
            
            Spacer()
            
            Text("Profile")
                .navTitle()
                .foregroundColor(.black)
            
            Spacer()
            
            Button(action: {}) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(.clear)
            }
            .disabled(true)
        }
        .padding(.horizontal, 20)
        .padding(.top, 16)
        .padding(.bottom, 32)
    }
    
    // MARK: - Profile Info

    private var profileInfo: some View {
        VStack(spacing: 16) {
            if let user = sessionManager.currentUser {
                let fullName = "\(user.firstName) \(user.lastName)".trimmingCharacters(in: .whitespaces)
                let displayName = fullName.isEmpty ? user.email : fullName
                
                CustomAvatar.user(name: displayName, size: .large, isEditable: true)
                
                Text(displayName)
                    .h1()
                    .foregroundColor(.black)
            } else if sessionManager.isInitializing {
                ProgressView()
                    .scaleEffect(1.5)
                    .padding()
                
                Text("Loading...")
                    .h1()
                    .foregroundColor(.gray)
            } else {
                CustomAvatar.user(name: "User", size: .large, isEditable: true)
                
                Text("User")
                    .h1()
                    .foregroundColor(.black)
            }
        }
        .padding(.bottom, 48)
    }
    
    // MARK: - Menu Items

    private var menuItems: some View {
        VStack(spacing: 0) {
            ProfileMenuItem(
                icon: "gearshape",
                title: "Settings",
                action: { handleSettings() }
            )
            
            ProfileMenuItem(
                icon: "person.2",
                title: "My Friends",
                action: { handleMyFriends() }
            )
            
            ProfileMenuItem(
                icon: "heart",
                title: "My Favourite",
                action: { handleMyFavourite() }
            )
            
            ProfileMenuItem(
                icon: "star",
                title: "Latest Reviews",
                action: { handleLatestReviews() }
            )
            
            ProfileMenuItem(
                icon: "wifi",
                title: "Followers",
                action: { handleFollowers() }
            )
            
            Button(action: {
                showingLogoutAlert = true
            }) {
                HStack(spacing: 16) {
                    Image(systemName: "power")
                        .font(.system(size: 20))
                        .foregroundColor(.red)
                        .frame(width: 24, height: 24)
                    
                    Text("Log Out")
                        .bodyText()
                        .foregroundColor(.red)
                    
                    Spacer()
                }
                .padding(.horizontal, 24)
                .padding(.vertical, 20)
            }
        }
    }
    
    // MARK: - Action Handlers

    private func handleSettings() {
        print("Settings tapped")
    }
    
    private func handleMyFriends() {
        print("My Friends tapped")
    }
    
    private func handleMyFavourite() {
        print("My Favourite tapped")
    }
    
    private func handleLatestReviews() {
        print("Latest Reviews tapped")
    }
    
    private func handleFollowers() {
        print("Followers tapped")
    }
    
    private func handleLogout() {
        print("User logged out")
        
        sessionManager.logout()
    }
}

// MARK: - Profile Menu Item Component

struct ProfileMenuItem: View {
    let icon: String
    let title: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                Image(systemName: icon)
                    .font(.system(size: 20))
                    .foregroundColor(.gray)
                    .frame(width: 24, height: 24)
                
                Text(title)
                    .bodyText()
                    .foregroundColor(.black)
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.gray.opacity(0.6))
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 20)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

#Preview {
    ProfileView()
}
