import SwiftUI

struct SuccessToast: View {
    let message: String
    let icon: String
    var onDismiss: (() -> Void)?

    @State private var appeared = false
    @State private var dismissed = false

    var body: some View {
        VStack(spacing: Padding.large) {
            // Icône animée
            ZStack {
                Circle()
                    .fill(Color(hex: "E8F5E9"))
                    .frame(width: 64, height: 64)

                Image(systemName: icon)
                    .font(.system(size: 28, weight: .semibold))
                    .foregroundStyle(Color(hex: "4CAF50"))
                    .scaleEffect(appeared ? 1 : 0.3)
                    .opacity(appeared ? 1 : 0)
            }

            Text(message)
                .font(.headline)
                .multilineTextAlignment(.center)
                .opacity(appeared ? 1 : 0)
                .offset(y: appeared ? 0 : 10)
        }
        .padding(.vertical, Padding.extraLarge * 1.5)
        .padding(.horizontal, Padding.extraLarge)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: CornerRadius.xlarge)
                .fill(.ultraThickMaterial)
        )
        .padding(.horizontal, Padding.screenHorizontal)
        .onAppear {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
                appeared = true
            }
            // Auto-dismiss après 1.5s
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                withAnimation(.easeOut(duration: 0.3)) {
                    dismissed = true
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                    onDismiss?()
                }
            }
        }
        .opacity(dismissed ? 0 : 1)
        .offset(y: dismissed ? 20 : 0)
    }
}

// MARK: - View Modifier

extension View {
    func successToast(isPresented: Binding<Bool>, message: String, icon: String = "checkmark.circle.fill", onDismiss: (() -> Void)? = nil) -> some View {
        self.overlay(alignment: .bottom) {
            if isPresented.wrappedValue {
                SuccessToast(message: message, icon: icon) {
                    isPresented.wrappedValue = false
                    onDismiss?()
                }
                .transition(.move(edge: .bottom).combined(with: .opacity))
                .padding(.bottom, Padding.section)
            }
        }
        .animation(.spring(response: 0.4, dampingFraction: 0.8), value: isPresented.wrappedValue)
    }
}
