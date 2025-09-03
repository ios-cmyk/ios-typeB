//
//  AvatarSize.swift
//  typeB
//
//  Created by Vehan Hemsara on 31/08/2025.
//

import PhotosUI
import SwiftUI

// MARK: - Avatar Size Enum

enum AvatarSize {
    case small
    case medium
    case large
    case extraLarge
    
    var dimension: CGFloat {
        switch self {
        case .small:
            return 40
        case .medium:
            return 60
        case .large:
            return 80
        case .extraLarge:
            return 120
        }
    }
    
    var fontSize: CGFloat {
        switch self {
        case .small:
            return 16
        case .medium:
            return 24
        case .large:
            return 32
        case .extraLarge:
            return 48
        }
    }
    
    var iconSize: CGFloat {
        switch self {
        case .small:
            return 12
        case .medium:
            return 16
        case .large:
            return 14
        case .extraLarge:
            return 24
        }
    }
    
    var cameraSize: CGFloat {
        return dimension * 0.45
    }
    
    var cameraOffset: CGFloat {
        return dimension * 0.01
    }
}

// MARK: - Avatar Edit Action Enum

enum AvatarEditAction {
    case camera
    case gallery
    case remove
}

// MARK: - Custom Avatar Component

struct CustomAvatar: View {
    // MARK: - Properties

    let imageURL: String?
    let placeholder: String?
    let size: AvatarSize
    let backgroundColor: Color
    let isEditable: Bool
    let onEdit: ((AvatarEditAction) -> Void)?
    
    // MARK: - Private State

    @State private var showingImagePicker = false
    @State private var showingCamera = false
    @State private var showingActionSheet = false
    @State private var selectedItem: PhotosPickerItem?
    @State private var isImageLoading = false
    
    // MARK: - Computed Properties

    private var initials: String {
        guard let placeholder = placeholder, !placeholder.isEmpty else { return "" }
        let components = placeholder.components(separatedBy: .whitespacesAndNewlines)
        let filteredComponents = components.filter { !$0.isEmpty }
        
        if filteredComponents.count >= 2 {
            let first = String(filteredComponents[0].prefix(1))
            let second = String(filteredComponents[1].prefix(1))
            return "\(first)\(second)".uppercased()
        } else if let first = filteredComponents.first {
            return String(first.prefix(2)).uppercased()
        }
        return ""
    }
    
    private var shouldShowUserIcon: Bool {
        imageURL == nil && (placeholder?.isEmpty ?? true)
    }
    
    // MARK: - Initializer

    init(
        imageURL: String? = nil,
        placeholder: String? = nil,
        size: AvatarSize = .medium,
        backgroundColor: Color = .primary1,
        isEditable: Bool = false,
        onEdit: ((AvatarEditAction) -> Void)? = nil
    ) {
        self.imageURL = imageURL
        self.placeholder = placeholder
        self.size = size
        self.backgroundColor = backgroundColor
        self.isEditable = isEditable
        self.onEdit = onEdit
    }
    
    // MARK: - Body

    var body: some View {
        ZStack {
            avatarContent
            
            if isEditable {
                cameraButton
            }
        }
        .confirmationDialog("Change Avatar", isPresented: $showingActionSheet) {
            actionSheetButtons
        }
        .photosPicker(
            isPresented: $showingImagePicker,
            selection: $selectedItem,
            matching: .images
        )
        .fullScreenCover(isPresented: $showingCamera) {
            ImagePicker(sourceType: .camera) { image in
                handleImageSelection(image: image)
            }
        }
        .onChange(of: selectedItem) { _, newValue in
            handlePhotosPickerSelection(newValue)
        }
    }
    
    // MARK: - Avatar Content

    private var avatarContent: some View {
        ZStack {
            Circle()
                .fill(backgroundColor)
                .frame(width: size.dimension, height: size.dimension)
            
            if let imageURL = imageURL {
                asyncImageView(url: imageURL)
            } else if !initials.isEmpty {
                initialsView
            } else {
                userIconView
            }
        }
        .overlay(
            Circle()
                .stroke(Color.appWhite, lineWidth: 2)
        )
    }
    
    // MARK: - Async Image View

    private func asyncImageView(url: String) -> some View {
        AsyncImage(url: URL(string: url)) { image in
            image
                .resizable()
                .aspectRatio(contentMode: .fill)
                .frame(width: size.dimension, height: size.dimension)
                .clipShape(Circle())
        } placeholder: {
            ZStack {
                Circle()
                    .fill(backgroundColor.opacity(0.3))
                    .frame(width: size.dimension, height: size.dimension)
                
                ProgressView()
                    .scaleEffect(0.8)
                    .tint(.appWhite)
            }
        }
    }
    
    // MARK: - Initials View

    private var initialsView: some View {
        Text(initials)
            .font(.system(size: size.fontSize, weight: .semibold))
            .foregroundColor(.appWhite)
    }
    
    // MARK: - User Icon View

    private var userIconView: some View {
        Image(systemName: "person.fill")
            .font(.system(size: size.fontSize, weight: .medium))
            .foregroundColor(.appWhite)
    }
    
    // MARK: - Camera Button

    private var cameraButton: some View {
        VStack {
            Spacer()
            HStack {
                Spacer()
                Button(action: {
                    showingActionSheet = true
                }) {
                    ZStack {
                        Circle()
                            .fill(Color.secondary)
                            .frame(width: size.cameraSize, height: size.cameraSize)
                        
                        Image(systemName: "camera.fill")
                            .font(.system(size: size.iconSize, weight: .medium))
                            .foregroundColor(.appWhite)
                    }
                }
                .offset(x: -size.cameraOffset, y: -size.cameraOffset)
            }
        }
        .frame(width: size.dimension, height: size.dimension)
    }
    
    // MARK: - Action Sheet Buttons

    @ViewBuilder
    private var actionSheetButtons: some View {
        Button("Take Photo") {
            showingCamera = true
        }
        
        Button("Choose from Gallery") {
            showingImagePicker = true
        }
        
        if imageURL != nil {
            Button("Remove Photo", role: .destructive) {
                onEdit?(.remove)
            }
        }
        
        Button("Cancel", role: .cancel) {}
    }
    
    // MARK: - Helper Methods

    private func handlePhotosPickerSelection(_ item: PhotosPickerItem?) {
        guard let item = item else { return }
        
        item.loadTransferable(type: Data.self) { result in
            DispatchQueue.main.async {
                switch result {
                case .success(let data):
                    if let data = data, let uiImage = UIImage(data: data) {
                        handleImageSelection(image: uiImage)
                    }
                case .failure(let error):
                    print("Error loading image: \(error)")
                }
            }
        }
    }
    
    private func handleImageSelection(image: UIImage) {
        // In a real app, you would upload the image and get a URL
        // For now, we'll just call the onEdit callback
        onEdit?(.gallery)
    }
}

// MARK: - Convenience Initializers

extension CustomAvatar {
    // User avatar with name
    static func user(
        name: String,
        imageURL: String? = nil,
        size: AvatarSize = .medium,
        backgroundColor: Color = .primary1,
        isEditable: Bool = false,
        onEdit: ((AvatarEditAction) -> Void)? = nil
    ) -> CustomAvatar {
        CustomAvatar(
            imageURL: imageURL,
            placeholder: name,
            size: size,
            backgroundColor: backgroundColor,
            isEditable: isEditable,
            onEdit: onEdit
        )
    }
    
    // Profile avatar (usually editable)
    static func profile(
        name: String? = nil,
        imageURL: String? = nil,
        size: AvatarSize = .large,
        backgroundColor: Color = .primary1,
        onEdit: ((AvatarEditAction) -> Void)? = nil
    ) -> CustomAvatar {
        CustomAvatar(
            imageURL: imageURL,
            placeholder: name,
            size: size,
            backgroundColor: backgroundColor,
            isEditable: true,
            onEdit: onEdit
        )
    }
    
    // Simple avatar with initials
    static func initials(
        _ name: String,
        size: AvatarSize = .medium,
        backgroundColor: Color = .primary1
    ) -> CustomAvatar {
        CustomAvatar(
            placeholder: name,
            size: size,
            backgroundColor: backgroundColor
        )
    }
}

// MARK: - ImagePicker (Camera Support)

struct ImagePicker: UIViewControllerRepresentable {
    let sourceType: UIImagePickerController.SourceType
    let onImageSelected: (UIImage) -> Void
    
    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = sourceType
        picker.delegate = context.coordinator
        picker.allowsEditing = true
        return picker
    }
    
    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let parent: ImagePicker
        
        init(_ parent: ImagePicker) {
            self.parent = parent
        }
        
        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
            if let editedImage = info[.editedImage] as? UIImage {
                parent.onImageSelected(editedImage)
            } else if let originalImage = info[.originalImage] as? UIImage {
                parent.onImageSelected(originalImage)
            }
        }
        
        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {}
    }
}

// MARK: - Preview

#if DEBUG
struct CustomAvatar_Previews: PreviewProvider {
    static var previews: some View {
        PreviewContainer()
            .padding()
            .background(Color.surface)
            .previewDisplayName("Custom Avatars")
    }
}

private struct PreviewContainer: View {
    @State private var profileImageURL: String? = nil
    
    var body: some View {
        ScrollView {
            VStack(spacing: 32) {
                // Header
                Text("Avatar Components")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.onSurface)
                
                // Sizes
                sectionView("Avatar Sizes") {
                    HStack(spacing: 16) {
                        CustomAvatar.initials("John Doe", size: .small)
                        CustomAvatar.initials("Jane Smith", size: .medium)
                        CustomAvatar.initials("Bob Wilson", size: .large)
                        CustomAvatar.initials("Alice Brown", size: .extraLarge)
                    }
                }
                
                // With Images
                sectionView("With Images") {
                    HStack(spacing: 16) {
                        CustomAvatar(
                            imageURL: "https://picsum.photos/100/100?random=1",
                            size: .medium
                        )
                        
                        CustomAvatar(
                            imageURL: "https://picsum.photos/100/100?random=2",
                            size: .large
                        )
                        
                        CustomAvatar(
                            imageURL: "https://picsum.photos/100/100?random=3",
                            size: .extraLarge
                        )
                    }
                }
                
                // Initials with Different Colors
                sectionView("Custom Colors") {
                    HStack(spacing: 16) {
                        CustomAvatar.initials("EH", backgroundColor: .success)
                        CustomAvatar.initials("AB", backgroundColor: .warning)
                        CustomAvatar.initials("CD", backgroundColor: .critical)
                        CustomAvatar.initials("XY", backgroundColor: .secondary)
                    }
                }
                
                // Placeholder Cases
                sectionView("Different States") {
                    VStack(spacing: 16) {
                        HStack(spacing: 16) {
                            // With full name
                            CustomAvatar.user(name: "Emily Johnson")
                            
                            // With single name
                            CustomAvatar.user(name: "Alexander")
                            
                            // Empty (shows user icon)
                            CustomAvatar()
                            
                            // With image URL and name fallback
                            CustomAvatar.user(
                                name: "Sarah Connor",
                                imageURL: "invalid-url-will-show-initials"
                            )
                        }
                        
                        Text("Full name • Single name • Empty • Invalid URL")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                
                // Editable Avatar
                sectionView("Editable Profile Avatar") {
                    VStack(spacing: 16) {
                        CustomAvatar.profile(
                            name: "Current User",
                            imageURL: profileImageURL,
                            onEdit: { action in
                                handleAvatarEdit(action)
                            }
                        )
                        
                        Text("Tap camera icon to edit")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        // Demo buttons
                        HStack(spacing: 12) {
                            Button("Set Image") {
                                profileImageURL = "https://picsum.photos/200/200?random=\(Int.random(in: 1...100))"
                            }
                            .font(.caption)
                            
                            Button("Remove Image") {
                                profileImageURL = nil
                            }
                            .font(.caption)
                        }
                    }
                }
                
                // Different Sizes Comparison
                sectionView("Size Comparison") {
                    VStack(spacing: 20) {
                        ForEach([AvatarSize.small, .medium, .large, .extraLarge], id: \.self) { size in
                            HStack {
                                CustomAvatar.user(
                                    name: "Test User",
                                    size: size,
                                    isEditable: true,
                                    onEdit: { _ in }
                                )
                                
                                Text("\(String(describing: size).capitalized) (\(Int(size.dimension))pt)")
                                    .font(.system(size: 14))
                                    .foregroundColor(.secondary)
                                
                                Spacer()
                            }
                        }
                    }
                }
            }
        }
    }
    
    // MARK: - Section Helper

    private func sectionView<Content: View>(
        _ title: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(title)
                .font(.headline)
                .foregroundColor(.onSurface)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            content()
        }
    }
    
    // MARK: - Avatar Edit Handler

    private func handleAvatarEdit(_ action: AvatarEditAction) {
        switch action {
        case .camera:
            print("Camera selected")
            // Simulate camera action
            DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
                profileImageURL = "https://picsum.photos/200/200?random=\(Int.random(in: 1...100))"
            }
            
        case .gallery:
            print("Gallery selected")
            // Simulate gallery selection
            DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
                profileImageURL = "https://picsum.photos/200/200?random=\(Int.random(in: 1...100))"
            }
            
        case .remove:
            print("Remove selected")
            profileImageURL = nil
        }
    }
}
#endif
