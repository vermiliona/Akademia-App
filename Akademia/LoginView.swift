import SwiftUI

private enum AuthFlowState: Equatable {
    case login
    case password
    case loading
    case authenticated
}

private enum AuthField {
    case login
    case password
}

struct LoginView: View {
    @State private var login = ""
    @State private var password = ""
    @State private var flowState: AuthFlowState = .login
    @State private var isPasswordVisible = false
    @State private var accentPulsing = false
    @State private var accentLoadingOffset: CGFloat = 0
    @State private var accentLoopOffset: CGFloat = 0
    @State private var summaryVisible = false
    @State private var isStreakPresented = false
    @State private var hasPresentedStreakAfterLogin = false
    @State private var screenHeight: CGFloat = 874
    @State private var loadingTask: Task<Void, Never>?
    @FocusState private var focusedField: AuthField?

    private let inputBackground = Color(red: 0.471, green: 0.471, blue: 0.502, opacity: 0.16)
    private let inputRadius: CGFloat = 26
    private let fieldHeight: CGFloat = 52
    private let loadingDelayNanoseconds: UInt64 = 1_125_000_000
    private let loadingExitDuration: Double = 0.38
    private let authenticatedRevealDelay: Double = 0.32

    var body: some View {
        ZStack {
            if flowState == .authenticated {
                SummaryView(onSignOut: signOut)
                    .opacity(summaryVisible ? 1 : 0)
                    .offset(y: summaryVisible ? 0 : 12)
            } else {
                authScreen
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.45), value: flowState == .authenticated)
        .onDisappear {
            loadingTask?.cancel()
            loadingTask = nil
        }
        .fullScreenCover(isPresented: $isStreakPresented) {
            DaysStreakView()
                .interactiveDismissDisabled(true)
        }
    }

    // MARK: - Auth screen

    private var authScreen: some View {
        ZStack {
            Color(.systemBackground).ignoresSafeArea()

            GeometryReader { geo in
                RoundedRectangle(cornerRadius: 1000)
                    .fill(Color(red: 0.745, green: 0, blue: 0.243).opacity(accentOpacity))
                    .frame(width: accentWidth, height: accentHeight)
                    .blur(radius: 200)
                    .scaleEffect(accentPulsing ? 1.12 : 1.0)
                    .offset(y: accentLoadingOffset + accentLoopOffset)
                    .position(x: geo.size.width / 2, y: accentY(in: geo.size.height))
                    .animation(.easeInOut(duration: 2.5).repeatForever(autoreverses: true), value: accentPulsing)
                    .animation(.easeInOut(duration: 0.6), value: flowState)
                    .onAppear { screenHeight = geo.size.height }
            }
            .ignoresSafeArea()

            VStack(spacing: 10) {
                VStack(spacing: 16) {
                    Spacer()

                    Image("LogoAkademia")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 270, height: 120)
                        .opacity(formOpacity)
                        .animation(.easeInOut(duration: 0.35), value: flowState)

                    inputGroup
                        .opacity(formOpacity)
                        .offset(y: flowState == .loading ? -12 : 0)
                        .animation(.easeInOut(duration: 0.35), value: flowState)

                    Spacer()
                }

                Button { advance() } label: {
                    Text("Войти")
                        .font(.system(size: 17, weight: .medium))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity, minHeight: fieldHeight)
                        .background {
                            Capsule()
                                .fill(Color(red: 1.0, green: 0.176, blue: 0.333))
                        }
                }
                .buttonStyle(.plain)
                .shadow(color: .black.opacity(0.12), radius: 8, x: 0, y: 1)
                .shadow(color: .black.opacity(0.10), radius: 2, x: 0, y: 0)
                .opacity(formOpacity)
                .animation(.easeInOut(duration: 0.35), value: flowState)
                .disabled(flowState == .loading)

                Button {} label: {
                    HStack(alignment: .center, spacing: 4) {
                        Text("Восстановить пароль")
                            .font(.system(size: 17, weight: .medium))
                            .foregroundStyle(Color(red: 0.102, green: 0.102, blue: 0.102))
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 6)
                    .frame(maxWidth: .infinity, minHeight: fieldHeight, maxHeight: fieldHeight, alignment: .center)
                }
                .glassEffect(.regular.interactive(), in: .capsule)
                .opacity(formOpacity)
                .animation(.easeInOut(duration: 0.35), value: flowState)
                .disabled(flowState == .loading)
            }
            .padding(.horizontal, 34)
            .padding(.bottom, 36)
        }
        .onAppear { focusedField = .login }
    }

    // MARK: - BG Accent helpers

    private var accentOpacity: Double {
        switch flowState {
        case .login, .password: return 0.2
        case .loading: return 0.3
        case .authenticated: return 0.5
        }
    }

    private var accentWidth: CGFloat {
        flowState == .authenticated ? 600 : 600
    }

    private var accentHeight: CGFloat {
        flowState == .loading ? 320 : 260
    }

    private func accentY(in height: CGFloat) -> CGFloat {
        switch flowState {
        case .login, .password, .loading: return height - 20
        case .authenticated: return 30
        }
    }

    // Distance blob travels upward during loading: bottom -> summary header glow.
    private func loadingTravelDistance(for height: CGFloat) -> CGFloat {
        return (height - 20) - (-10)
    }

    // MARK: - Form opacity

    private var formOpacity: Double {
        flowState == .loading ? 0 : 1.0
    }

    // MARK: - Input group

    @ViewBuilder
    private var inputGroup: some View {
        VStack(spacing: 0) {
            loginRow

            if flowState == .password || flowState == .loading {
                VStack(spacing: 0) {
                    Rectangle()
                        .fill(Color(UIColor.opaqueSeparator))
                        .frame(height: 0.5)
                        .padding(.horizontal, 16)

                    passwordRow
                }
                .transition(.opacity)
            }
        }
        .background(
            RoundedRectangle(cornerRadius: inputRadius)
                .fill(inputBackground)
        )
    }

    // MARK: - Login row

    private var loginRow: some View {
        TextField("Почта или Номер телефона", text: $login)
            .font(.system(size: 17, weight: .medium))
            .foregroundStyle(Color(UIColor.label))
            .autocorrectionDisabled()
            .textInputAutocapitalization(.never)
            .keyboardType(.emailAddress)
            .submitLabel(flowState == .login ? .continue : .next)
            .focused($focusedField, equals: .login)
            .onSubmit { advance() }
            .padding(.horizontal, 16)
            .frame(maxWidth: .infinity, minHeight: fieldHeight)
    }

    // MARK: - Password row

    private var passwordRow: some View {
        HStack(spacing: 0) {
            Group {
                if isPasswordVisible {
                    TextField("Пароль", text: $password)
                        .focused($focusedField, equals: .password)
                } else {
                    SecureField("Пароль", text: $password)
                        .focused($focusedField, equals: .password)
                }
            }
            .font(.system(size: 17, weight: .medium))
            .foregroundStyle(Color(UIColor.label))
            .submitLabel(.go)
            .onSubmit { signIn() }
            .padding(.leading, 16)

            Button {
                isPasswordVisible.toggle()
                DispatchQueue.main.async { focusedField = .password }
            } label: {
                Image(systemName: isPasswordVisible ? "eye.slash" : "eye")
                    .foregroundStyle(Color(UIColor.tertiaryLabel))
                    .frame(width: 44, height: fieldHeight)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(isPasswordVisible ? "Hide password" : "Show password")
            .padding(.trailing, 4)
        }
        .frame(maxWidth: .infinity, minHeight: fieldHeight)
    }

    // MARK: - Actions

    private func advance() {
        guard !login.trimmingCharacters(in: .whitespaces).isEmpty else { return }
        if flowState == .login {
            withAnimation(.easeInOut(duration: 0.28)) {
                flowState = .password
            }
            focusedField = .password
        } else {
            signIn()
        }
    }

    private func signIn() {
        guard flowState != .loading else { return }
        loadingTask?.cancel()
        focusedField = nil
        summaryVisible = false
        accentLoadingOffset = 0
        accentLoopOffset = 0
        accentPulsing = false

        withAnimation(.easeInOut(duration: 0.2)) {
            flowState = .loading
        }

        loadingTask = Task {
            do {
                try await Task.sleep(nanoseconds: 220_000_000)
                try Task.checkCancellation()
                await MainActor.run {
                    withAnimation(.easeInOut(duration: 0.45).repeatForever(autoreverses: true)) {
                        accentLoopOffset = -82
                    }
                    withAnimation(.easeInOut(duration: 0.55).repeatForever(autoreverses: true)) {
                        accentPulsing = true
                    }
                }

                try await Task.sleep(nanoseconds: loadingDelayNanoseconds - 220_000_000)
                try Task.checkCancellation()
            } catch {
                return
            }

            await MainActor.run {
                let travel = loadingTravelDistance(for: screenHeight)
                withAnimation(.easeInOut(duration: loadingExitDuration)) {
                    accentPulsing = false
                    accentLoopOffset = 0
                    accentLoadingOffset = -travel
                }
            }

            do {
                try await Task.sleep(nanoseconds: UInt64(authenticatedRevealDelay * 1_000_000_000))
                try Task.checkCancellation()
            } catch {
                return
            }

            await MainActor.run {
                loadingTask = nil
                if flowState == .loading {
                    flowState = .authenticated
                    withAnimation(.easeInOut(duration: 0.2)) {
                        summaryVisible = true
                    }
                    if !hasPresentedStreakAfterLogin {
                        hasPresentedStreakAfterLogin = true
                        isStreakPresented = true
                    }
                }
            }
        }
    }

    private func signOut() {
        loadingTask?.cancel()
        loadingTask = nil
        focusedField = nil
        login = ""
        password = ""
        isPasswordVisible = false
        hasPresentedStreakAfterLogin = false
        isStreakPresented = false
        accentPulsing = false
        accentLoadingOffset = 0
        accentLoopOffset = 0
        summaryVisible = false

        withAnimation(.easeInOut(duration: 0.35)) {
            flowState = .login
        }

        DispatchQueue.main.async {
            focusedField = .login
        }
    }
}

#Preview {
    LoginView()
}
