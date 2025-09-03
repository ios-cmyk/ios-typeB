//
//  SplashScreenView.swift
//  typeB
//
//  Created by Vehan Hemsara on 04/09/2025.
//

import SwiftUI

struct SplashScreenView: View {
    private let appName = "NewsBay"

    var body: some View {
        ZStack {
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(red: 0x12/255.0, green: 0x79/255.0, blue: 0x70/255.0), // #127970
                    Color(red: 0x41/255.0, green: 0xac/255.0, blue: 0x85/255.0) // #41AC85
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea(.all)

            VStack(spacing: 30) {
                Image("logo")
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 1000, height: 100)

                Text(appName)
                    .font(.system(size: 22, weight: .bold))
                    .foregroundColor(.white)

                VStack(spacing: 8) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.white.opacity(0.3))
                        .frame(width: 200, height: 4)
                        .overlay(
                            RoundedRectangle(cornerRadius: 4)
                                .fill(Color.white)
                                .frame(width: 60, height: 4)
                                .offset(x: -70)
                                .animation(
                                    Animation.easeInOut(duration: 1.2)
                                        .repeatForever(autoreverses: false),
                                    value: true
                                )
                        )
                        .clipped()
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
