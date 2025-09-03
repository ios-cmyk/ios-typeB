# typeB iOS App

A modern SwiftUI iOS application built with MVVM architecture, featuring user authentication, post management, and social features.

## Table of Contents

- [Project Overview](#project-overview)
- [Architecture](#architecture)
- [Project Structure](#project-structure)
- [API Service Architecture](#api-service-architecture)
- [Features](#features)
- [Configuration](#configuration)
- [Getting Started](#getting-started)
- [Testing](#testing)

## Project Overview

typeB is a SwiftUI-based iOS application that provides a social platform with authentication, post browsing, search functionality, and user management. The app follows clean architecture principles with MVVM pattern and includes comprehensive error handling and network management.

## Architecture

### MVVM (Model-View-ViewModel) Pattern

The application uses MVVM architecture with the following components:

- **Models**: Data structures and business logic (`Post`, `User`, `LoginResponse`)
- **Views**: SwiftUI views and UI components
- **ViewModels**: Business logic and state management (`AuthViewModel`, `PostViewModel`)
- **Repositories**: Data access layer with protocol-based design

### Key Architectural Features

- **Protocol-Oriented Programming**: Repository protocols for testability
- **Dependency Injection**: ViewModels accept repository protocols
- **Reactive Programming**: Combine framework for state management
- **Clean Separation**: Clear boundaries between layers

## Project Structure

```
typeB/
├── Configuration/                  # Build configurations
│   ├── Debug.xcconfig
│   ├── Release.xcconfig
│   └── Staging.xcconfig
├── typeB/
│   ├── Assets.xcassets/           # App assets and icons
│   ├── Config/                    # App configuration
│   │   └── BuildConfiguration.swift
│   ├── Core/                      # Core functionality
│   │   └── Session/
│   │       └── SessionManager.swift
│   ├── Features/                  # Feature modules
│   │   ├── Auth/                  # Authentication feature
│   │   │   ├── Models/
│   │   │   ├── Repositories/
│   │   │   ├── ViewModels/
│   │   │   └── Views/
│   │   ├── Post/                  # Posts feature
│   │   │   ├── Models/
│   │   │   ├── Repositories/
│   │   │   ├── ViewModels/
│   │   │   └── Views/
│   │   ├── Chat/                  # Chat feature
│   │   ├── News/                  # News feature
│   │   ├── TopRated/              # Top rated content
│   │   └── Users/                 # User management
│   ├── Services/                  # External services
│   │   ├── Networking/            # API service layer
│   │   └── Token/                 # Token management
│   ├── Resources/                 # App resources
│   │   ├── Colors/
│   │   └── Fonts/
│   └── Utils/                     # Utility components
│       ├── Components/
│       ├── Extensions/
│       └── Toast/
├── typeBTests/                    # Unit tests
└── typeBUITests/                  # UI tests
```

## API Service Architecture

### Core Components

#### 1. Endpoint System

The app uses a strongly-typed endpoint system:

```swift
class Endpoint<T: DTO> {
    let url: String
    let method: HTTPMethod
    let isProtected: Bool
    var queryParameter: [QParam]?
    var dto: T?
}
```

#### 2. DTO (Data Transfer Objects)

All API requests use DTOs that conform to the `DTO` protocol:

```swift
protocol DTO {
    func toMap() -> [String: Any]
}
```

#### 3. EndPoints Configuration

Central endpoint definitions with built-in configuration:

```swift
enum EndPoints {
    static let baseURL = AppConfiguration.shared.baseURL
    static let showApiLogs = AppConfiguration.shared.showApiLogs
    
    // Authentication
    static let loginEndpoint = Endpoint<LoginDTO>(
        url: "/auth/login",
        method: .POST,
        isProtected: false
    )
    
    // Posts with pagination support
    static func getPostsWithPagination(limit: Int, skip: Int) -> Endpoint<EmptyDTO>
    static func searchPosts(query: String, limit: Int, skip: Int) -> Endpoint<EmptyDTO>
}
```

#### 4. ApiService Features

The `ApiService` class provides:

- **Automatic Token Refresh**: Handles 401 responses and refreshes tokens
- **Comprehensive Error Handling**: Maps HTTP status codes to meaningful errors
- **Request/Response Logging**: Configurable API logging for debugging
- **Form URL Encoding**: Support for both JSON and form-encoded requests
- **Timeout Management**: Configurable request timeouts

```swift
class ApiService: BaseApiService {
    static func sendRequest<T: DTO>(endpoint: Endpoint<T>, isFormUrlEncoded: Bool = false) async throws -> ApiResponse
}
```

#### 5. Error Handling

Structured error handling with custom `ApiError`:

```swift
struct ApiError: Error {
    let message: String
    let status: ErrorStatus
    let data: [String: Any]?
}

enum ErrorStatus {
    case success, unauthorized, noInternet, timeout, serverError, unknown, notFound, badRequest
}
```

### Repository Pattern

Each feature implements the repository pattern:

```swift
protocol PostRepositoryProtocol {
    func fetchPosts(limit: Int, skip: Int) async throws -> PostsResponse
    func fetchPost(id: Int) async throws -> Post
    func searchPosts(query: String, limit: Int, skip: Int) async throws -> PostsResponse
}
```

## Features

### Authentication
- User login with JWT tokens
- Automatic token refresh
- Session management
- Protected route handling

### Posts Management
- Fetch posts with pagination
- Search functionality with debouncing
- Pull-to-refresh support
- Loading states and error handling
- Featured and recent posts sections

### UI Components
- Custom buttons, text fields, and checkboxes
- Avatar components
- Toast notifications
- Shimmer loading effects
- State management (loading, error, empty states)

### Navigation
- Tab-based navigation
- Home, Chat, News, Top Rated, Profile sections
- Custom tab bar with icons

## Configuration

### Build Configurations

The app supports multiple build configurations:

- **Debug**: Development environment
- **Staging**: Testing environment  
- **Release**: Production environment

### App Configuration

Centralized configuration through `AppConfiguration`:

```swift
class AppConfiguration {
    static let shared = AppConfiguration()
    
    var baseURL: String
    var showApiLogs: Bool
    var paginationLimit: Int
    var searchDebounceDelay: Int
}
```

### Environment Variables

Configuration is managed through `.xcconfig` files for different environments.

## Getting Started

### Prerequisites

- Xcode 15.0+
- iOS 15.0+
- Swift 5.9+

### Installation

1. Clone the repository
2. Open `typeB.xcodeproj` in Xcode
3. Select your target device/simulator
4. Build and run the project

### API Configuration

Update the base URL in your configuration files:

```swift
// In BuildConfiguration.swift
static let baseURL = "https://your-api-domain.com"
```

## Testing

The project includes comprehensive testing:

### Unit Tests (`typeBTests/`)

- **API Tests**: `ApiServiceTests.swift`
- **Authentication Tests**: `AuthViewModelTests.swift`, `UserRepositoryTests.swift`
- **Model Tests**: Various model validation tests
- **Post Tests**: `PostRepositoryTests.swift`, `PostViewModelTests.swift`
- **Session Tests**: `TokenManagerTests.swift`

### UI Tests (`typeBUITests/`)

- Integration tests for user flows
- UI component testing

### Running Tests

```bash
# Run all tests
cmd + U in Xcode

# Run specific test suite
xcodebuild test -scheme typeB -destination 'platform=iOS Simulator,name=iPhone 15'
```

## Key Implementation Details

### Network State Management

The app uses a comprehensive network state system:

```swift
enum NetworkState {
    case idle
    case loading
    case success
    case error(String)
}
```

### Pagination Support

Built-in pagination with state management:

```swift
struct PaginationState {
    var currentPage: Int = 0
    var totalItems: Int = 0
    var hasMorePages: Bool = true
    var isLoadingMore: Bool = false
}
```

### Search Debouncing

Efficient search with debouncing to prevent excessive API calls:

```swift
private func setupSearchDebouncing() {
    $searchText
        .debounce(for: .seconds(debounceDelay), scheduler: DispatchQueue.main)
        .sink { [weak self] _ in
            self?.triggerSearch()
        }
        .store(in: &cancellables)
}
```

### Token Management & Automatic Refresh

The app implements a sophisticated token management system with automatic refresh capabilities:

#### Automatic Token Refresh Flow

```swift
// In ApiService.sendRequest method
static func sendRequest<T: DTO>(endpoint: Endpoint<T>, isFormUrlEncoded: Bool = false) async throws -> ApiResponse {
    do {
        // First attempt: Execute request normally
        return try await executeRequest(endpoint: endpoint, isFormUrlEncoded: isFormUrlEncoded)
    } catch let error as ApiError {
        // Check if it's an unauthorized error on a protected endpoint
        if error.status == .unauthorized && endpoint.isProtected {
            do {
                // Attempt token refresh
                try await BaseApiService.refreshToken()
                // Retry the original request with new token
                return try await executeRequest(endpoint: endpoint, isFormUrlEncoded: isFormUrlEncoded)
            } catch {
                // If refresh fails, throw the original error
                throw error
            }
        } else {
            // For non-401 errors, rethrow immediately
            throw error
        }
    }
}
```

#### Token Management Features

- **Seamless Refresh**: Automatically detects 401 unauthorized responses
- **Single Retry**: Refreshes token once and retries the failed request
- **Protected Endpoints**: Only attempts refresh for endpoints marked as `isProtected: true`
- **Graceful Fallback**: If refresh fails, returns the original error to maintain user experience
- **Session Management**: Integrates with `SessionManager` for app-wide authentication state

#### TokenManager Implementation

The `TokenManager` provides secure token storage using iOS Keychain Services:

```swift
class TokenManager {
    static let shared = TokenManager()
    
    // Secure token storage using Keychain
    func saveTokens(accessToken: String, refreshToken: String) {
        saveToKeychain(key: accessTokenKey, value: accessToken)
        saveToKeychain(key: refreshTokenKey, value: refreshToken)
    }
    
    // Token retrieval
    func getAccessToken() -> String?
    func getRefreshToken() -> String?
    
    // Token management
    func clearTokens() // Removes tokens from Keychain
    func hasValidToken() -> Bool // Quick validation check
}
```

#### Keychain Security Features

- **Secure Storage**: Uses iOS Keychain Services for encrypted token storage
- **Bundle Identifier**: Scopes tokens to app bundle for security isolation
- **Automatic Cleanup**: Deletes existing tokens before saving new ones
- **Error Handling**: Comprehensive error logging for keychain operations
- **Data Protection**: Tokens are encrypted at rest using iOS security framework

#### Keychain Implementation Details

```swift
private func saveToKeychain(key: String, value: String) {
    let data = value.data(using: .utf8)!
    
    let query: [String: Any] = [
        kSecClass as String: kSecClassGenericPassword,
        kSecAttrService as String: service, // Bundle identifier
        kSecAttrAccount as String: key,
        kSecValueData as String: data
    ]
    
    // Delete existing item first, then add new
    SecItemDelete(query as CFDictionary)
    let status = SecItemAdd(query as CFDictionary, nil)
}
```

#### Security Best Practices

- **No UserDefaults**: Tokens never stored in plain text or UserDefaults
- **Keychain Isolation**: Each app instance has isolated token storage
- **Automatic Deletion**: Old tokens removed before new ones are saved
- **Memory Safety**: Tokens handled securely in memory

#### Benefits of This Approach

- **User Experience**: Users don't experience abrupt logouts due to expired tokens
- **Network Efficiency**: Only one additional network call when tokens expire
- **Security**: Automatic token refresh maintains security without compromising UX
- **Reliability**: Handles edge cases like concurrent requests and refresh failures

## Contributing

1. Follow the established MVVM architecture
2. Add comprehensive unit tests for new features
3. Use the existing error handling patterns
4. Follow SwiftUI best practices
5. Update documentation for new features

## Architecture Benefits

- **Testability**: Protocol-based repositories enable easy mocking
- **Maintainability**: Clear separation of concerns
- **Scalability**: Modular feature organization
- **Reusability**: Generic endpoint and DTO system
- **Reliability**: Comprehensive error handling and state management