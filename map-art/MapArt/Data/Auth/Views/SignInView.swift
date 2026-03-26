import SwiftUI
import AuthenticationServices

struct SignInView: View {
    @Environment(AuthService.self) private var authService

    var body: some View {
        VStack(spacing: Padding.extraLarge) {
            Spacer()
            VStack(spacing: Padding.component) {
                Image(systemName: "map.fill")
                    .font(.system(size: 64))
                    .foregroundStyle(.primary)
                Text("MapArt")
                    .font(.largeTitle.weight(.bold))
                Text("Tes souvenirs, en œuvres d'art")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Spacer()

            SignInWithAppleButton(.signIn) { request in
                request.requestedScopes = [.email, .fullName]
            } onCompletion: { result in
                switch result {
                case .success(let authorization):
                    Task {
                        do {
                            try await authService.signIn(with: authorization)
                        } catch {
                            print("❌ Sign in error: \(error)")
                        }
                    }
                case .failure: break
                }
            }
            .signInWithAppleButtonStyle(.black)
            .frame(height: 54)
            .clipShape(RoundedRectangle(cornerRadius: CornerRadius.medium))
            .padding(.horizontal, Padding.screenHorizontal)
            .padding(.bottom, Padding.section)
        }
    }
}
