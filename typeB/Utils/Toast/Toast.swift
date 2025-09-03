//
//  Toast.swift
//  typeB
//
//  Created by Vehan Hemsara on 02/09/2025.
//

import SwiftUI

// MARK: - Toast Model

struct Toast: Identifiable, Equatable {
    let id = UUID()
    let type: ToastType
    let title: String
    let message: String?
    let duration: TimeInterval
    
    init(type: ToastType, title: String, message: String? = nil, duration: TimeInterval = 3.0) {
        self.type = type
        self.title = title
        self.message = message
        self.duration = duration
    }
}

// MARK: - Toast Types

enum ToastType {
    case success
    case error
    case warning
    case info
    
    var color: Color {
        switch self {
        case .success:
            return .green
        case .error:
            return .red
        case .warning:
            return .orange
        case .info:
            return .blue
        }
    }
    
    var icon: String {
        switch self {
        case .success:
            return "checkmark.circle.fill"
        case .error:
            return "xmark.circle.fill"
        case .warning:
            return "exclamationmark.triangle.fill"
        case .info:
            return "info.circle.fill"
        }
    }
}

// MARK: - Toast View

struct ToastView: View {
    let toast: Toast
    let onDismiss: () -> Void
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            // Icon
            Image(systemName: toast.type.icon)
                .foregroundColor(toast.type.color)
                .font(.title2)
            
            // Content
            VStack(alignment: .leading, spacing: 4) {
                Text(toast.title)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.primary)
                
                if let message = toast.message {
                    Text(message)
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.leading)
                }
            }
            
            Spacer()
            
            // Dismiss button
            Button(action: onDismiss) {
                Image(systemName: "xmark")
                    .foregroundColor(.secondary)
                    .font(.caption)
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(.regularMaterial)
                .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 4)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(toast.type.color.opacity(0.3), lineWidth: 1)
        )
    }
}

// MARK: - Toast Manager

class ToastManager: ObservableObject {
    @Published var toast: Toast?
    private var workItem: DispatchWorkItem?
    
    func show(_ toast: Toast) {
        workItem?.cancel()
        
        withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
            self.toast = toast
        }
        
        let task = DispatchWorkItem { [weak self] in
            withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                self?.toast = nil
            }
        }
        
        workItem = task
        DispatchQueue.main.asyncAfter(deadline: .now() + toast.duration, execute: task)
    }
    
    func dismiss() {
        workItem?.cancel()
        withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
            toast = nil
        }
    }
    
    // Convenience methods
    func showSuccess(title: String, message: String? = nil, duration: TimeInterval = 3.0) {
        show(Toast(type: .success, title: title, message: message, duration: duration))
    }
    
    func showError(title: String, message: String? = nil, duration: TimeInterval = 4.0) {
        show(Toast(type: .error, title: title, message: message, duration: duration))
    }
    
    func showWarning(title: String, message: String? = nil, duration: TimeInterval = 3.5) {
        show(Toast(type: .warning, title: title, message: message, duration: duration))
    }
    
    func showInfo(title: String, message: String? = nil, duration: TimeInterval = 3.0) {
        show(Toast(type: .info, title: title, message: message, duration: duration))
    }
}

// MARK: - Toast Modifier

struct ToastModifier: ViewModifier {
    @StateObject private var toastManager = ToastManager()
    
    func body(content: Content) -> some View {
        content
            .overlay(alignment: .top) {
                if let toast = toastManager.toast {
                    ToastView(toast: toast) {
                        toastManager.dismiss()
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .transition(.asymmetric(
                        insertion: .move(edge: .top).combined(with: .opacity),
                        removal: .move(edge: .top).combined(with: .opacity)
                    ))
                    .zIndex(1000)
                }
            }
            .environmentObject(toastManager)
    }
}

// MARK: - View Extension

extension View {
    func withToast() -> some View {
        modifier(ToastModifier())
    }
}
