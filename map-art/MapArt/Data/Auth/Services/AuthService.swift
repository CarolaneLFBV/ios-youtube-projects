import AuthenticationServices
import SwiftUI

@Observable @MainActor
final class AuthService {
    var isAuthenticated = false
    var currentUser: AppUser?
    var isLoading = true

    init() {
        Task { await checkAuth() }
    }

    func checkAuth() async {
        guard KeychainService.getToken() != nil else {
            isLoading = false
            return
        }
        do {
            let user: AppUser = try await APIClient.shared.get(path: "/auth/me")
            currentUser = user
            isAuthenticated = true
        } catch {
            KeychainService.deleteToken()
        }
        isLoading = false
    }

    // MARK: - Sign In with Apple

    struct AuthResponse: Codable, Sendable {
        var token: String
        var user: AppUser
    }

    struct AppleSignInBody: Codable, Sendable {
        var identityToken: String
        var userId: String
        var email: String?
        var fullName: String?
    }

    func signIn(with authorization: ASAuthorization) async throws {
        guard let credential = authorization.credential as? ASAuthorizationAppleIDCredential,
              let tokenData = credential.identityToken,
              let identityToken = String(data: tokenData, encoding: .utf8) else { return }

        let fullName = [credential.fullName?.givenName, credential.fullName?.familyName]
            .compactMap { $0 }.joined(separator: " ")

        let body = AppleSignInBody(
            identityToken: identityToken, userId: credential.user,
            email: credential.email, fullName: fullName.isEmpty ? nil : fullName
        )
        let response: AuthResponse = try await APIClient.shared.post(path: "/auth/apple", body: body)
        KeychainService.saveToken(response.token)
        currentUser = response.user
        isAuthenticated = true
    }

    func signOut() {
        KeychainService.deleteToken()
        currentUser = nil
        isAuthenticated = false
    }
}
