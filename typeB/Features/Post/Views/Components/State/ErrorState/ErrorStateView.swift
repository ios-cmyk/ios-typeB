//
//  ErrorStateView.swift
//  typeB
//
//  Created by Vehan Hemsara on 02/09/2025.
//

import SwiftUI

struct ErrorStateView: View {
    let message: String
    let onRetry: () -> Void
    
    var body: some View {
        VStack(spacing: 24) {
            ZStack {
                Circle()
                
                    .frame(width: 80, height: 80)
                
                Image(systemName: "exclamationmark.triangle")
                    .font(.system(size: 32))
            }
            
            VStack(spacing: 12) {
                Text("Something went wrong")
                    .lexendSemiBold(20)
                    .foregroundColor(AppColorPalette.Neutral.onSurface)
                
                Text(message)
                    .lexendRegular(14)
                    .foregroundColor(AppColorPalette.Neutral.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
            }
            
            Button(action: onRetry) {
                HStack(spacing: 8) {
                    Image(systemName: "arrow.clockwise")
                    Text("Try Again")
                }
                .lexendMedium(16)
                .foregroundColor(.white)
                .padding(.horizontal, 24)
                .padding(.vertical, 12)
                .background(AppColorPalette.Primary.main)
                .cornerRadius(12)
            }
        }
        .padding()
    }
}
