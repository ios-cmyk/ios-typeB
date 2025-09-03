import Foundation

struct AppConfiguration {
    static let shared = AppConfiguration()
    
    private init() {}
    
    var baseURL: String {
        guard let url = Bundle.main.object(forInfoDictionaryKey: "APIBaseURL") as? String else {
            fatalError("APIBaseURL not found in Info.plist")
        }
        return url
    }
    
    var paginationLimit: Int {
        guard let limitString = Bundle.main.object(forInfoDictionaryKey: "PaginationLimit") as? String,
              let limit = Int(limitString)
        else {
            return 10 // fallback default
        }
        return limit
    }
    
    var searchDebounceDelay: Int {
        guard let delayString = Bundle.main.object(forInfoDictionaryKey: "SearchDebounceDelay") as? String,
              let delay = Int(delayString)
        else {
            return 300 // fallback default
        }
        return delay
    }
    
    var showApiLogs: Bool {
        guard let logsString = Bundle.main.object(forInfoDictionaryKey: "ShowAPILogs") as? String else {
            return false // fallback default
        }
        return logsString.lowercased() == "true"
    }
}
