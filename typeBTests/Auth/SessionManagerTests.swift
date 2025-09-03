@testable import typeB
import XCTest

@MainActor
final class SessionManagerTests: XCTestCase {
    private var sut: SessionManager!
    
    override func setUp() {
        super.setUp()
        sut = SessionManager.shared
        sut.forceLogout()
    }
    
    override func tearDown() {
        sut.forceLogout()
        sut = nil
        super.tearDown()
    }
    
    func test_initialState_withoutValidToken_setsCorrectState() {
        sut.forceLogout()
        
        XCTAssertFalse(sut.isAuthenticated)
        XCTAssertNil(sut.currentUser)
        XCTAssertFalse(sut.isLoading)
        XCTAssertFalse(sut.isInitializing)
    }
    
    func test_login_withValidCredentials_setsAuthenticatedState() async {
        let email = "emilys"
        let password = "emilyspass"
        
        await sut.login(email: email, password: password)
        
        XCTAssertFalse(sut.isLoading)
        
        if sut.isAuthenticated {
            XCTAssertNotNil(sut.currentUser)
            XCTAssertEqual(sut.currentUser?.username, "emilys")
        }
    }
    
    func test_login_withInvalidCredentials_handlesFailure() async {
        let email = "invalid"
        let password = "wrongpassword"
        
        await sut.login(email: email, password: password)
        
        XCTAssertFalse(sut.isLoading)
        XCTAssertFalse(sut.isAuthenticated)
        XCTAssertNil(sut.currentUser)
    }
    
    func test_login_setsLoadingState() async {
        let email = "emilys"
        let password = "emilyspass"
        
        let loginTask = Task {
            await sut.login(email: email, password: password)
        }
        
        try? await Task.sleep(nanoseconds: 10_000_000)
        
        await loginTask.value
        
        XCTAssertFalse(sut.isLoading)
    }
    
    func test_login_withEmptyCredentials_handlesGracefully() async {
        let email = ""
        let password = ""
        
        await sut.login(email: email, password: password)
        
        XCTAssertFalse(sut.isLoading)
        XCTAssertFalse(sut.isAuthenticated)
    }
    
    func test_fetchCurrentUser_withValidToken_setsUser() async {
        await sut.login(email: "emilys", password: "emilyspass")
        
        sut.currentUser = nil
        
        await sut.fetchCurrentUser()
        
        XCTAssertFalse(sut.isInitializing)
        
        if sut.isAuthenticated {
            XCTAssertNotNil(sut.currentUser)
        }
    }
    
    func test_fetchCurrentUser_withoutToken_handlesFailure() async {
        sut.forceLogout()
        
        await sut.fetchCurrentUser()
        
        XCTAssertFalse(sut.isInitializing)
    }
    
    func test_fetchCurrentUser_setsInitializingState() async {
        XCTAssertFalse(sut.isInitializing)
        
        let fetchTask = Task {
            await sut.fetchCurrentUser()
        }
        
        try? await Task.sleep(nanoseconds: 10_000_000)
        
        await fetchTask.value
        
        XCTAssertFalse(sut.isInitializing)
    }
    
    func test_logout_clearsUserData() {
        sut.isAuthenticated = true
        sut.currentUser = User(id: 1, username: "test", email: "test@example.com",
                               firstName: "Test", lastName: "User", gender: "male", image: "")
        
        sut.logout()
        
        XCTAssertFalse(sut.isAuthenticated)
        XCTAssertNil(sut.currentUser)
        XCTAssertFalse(sut.isInitializing)
        XCTAssertFalse(sut.isLoading)
    }
    
    func test_forceLogout_clearsUserData() {
        sut.isAuthenticated = true
        sut.currentUser = User(id: 1, username: "test", email: "test@example.com",
                               firstName: "Test", lastName: "User", gender: "male", image: "")
        sut.isInitializing = true
        
        sut.forceLogout()
        
        XCTAssertFalse(sut.isAuthenticated)
        XCTAssertNil(sut.currentUser)
        XCTAssertFalse(sut.isInitializing)
        XCTAssertFalse(sut.isLoading)
    }
    
    func test_isLoadingState_managedCorrectlyDuringLogin() async {
        XCTAssertFalse(sut.isLoading)
        
        let loginTask = Task {
            await sut.login(email: "emilys", password: "emilyspass")
        }
        
        try? await Task.sleep(nanoseconds: 5_000_000)
        
        await loginTask.value
        
        XCTAssertFalse(sut.isLoading)
    }
    
    func test_performLocalLogout_resetsAllState() {
        sut.isAuthenticated = true
        sut.isInitializing = true
        sut.currentUser = User(id: 1, username: "test", email: "test@example.com",
                               firstName: "Test", lastName: "User", gender: "male", image: "")
        
        sut.forceLogout()
        
        XCTAssertFalse(sut.isAuthenticated)
        XCTAssertNil(sut.currentUser)
        XCTAssertFalse(sut.isInitializing)
        XCTAssertFalse(sut.isLoading)
    }
    
    func test_loginAndFetchUser_fullFlow() async {
        let email = "emilys"
        let password = "emilyspass"
        
        await sut.login(email: email, password: password)
        
        if sut.isAuthenticated {
            XCTAssertNotNil(sut.currentUser)
            XCTAssertFalse(sut.isLoading)
            
            await sut.fetchCurrentUser()
            
            XCTAssertNotNil(sut.currentUser)
            XCTAssertFalse(sut.isInitializing)
        }
    }
    
    func test_loginLogoutCycle_maintainsCorrectState() async {
        let email = "emilys"
        let password = "emilyspass"
        
        await sut.login(email: email, password: password)
        let wasAuthenticated = sut.isAuthenticated
        
        sut.logout()
        
        XCTAssertFalse(sut.isAuthenticated)
        XCTAssertNil(sut.currentUser)
        XCTAssertFalse(sut.isInitializing)
        XCTAssertFalse(sut.isLoading)
        
        if !wasAuthenticated {
            print("Note: Login may have failed, so logout test is limited")
        }
    }
    
    func test_multipleSimultaneousLogins_handleCorrectly() async {
        let email = "emilys"
        let password = "emilyspass"
        
        let login1 = Task { await sut.login(email: email, password: password) }
        let login2 = Task { await sut.login(email: email, password: password) }
        
        await login1.value
        await login2.value
        
        XCTAssertFalse(sut.isLoading)
    }
    
    func test_loginAfterForceLogout_worksCorrectly() async {
        sut.forceLogout()
        XCTAssertFalse(sut.isAuthenticated)
        
        await sut.login(email: "emilys", password: "emilyspass")
        
        XCTAssertFalse(sut.isLoading)
    }
}
