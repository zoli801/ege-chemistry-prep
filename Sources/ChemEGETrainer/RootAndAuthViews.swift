import SwiftUI

struct RootView: View {
    @EnvironmentObject private var auth: AuthManager
    @AppStorage("isDarkTheme") private var isDarkTheme = false

    var body: some View {
        ZStack {
            AnimatedChemistryBackground()

            if auth.activeUser == nil {
                AuthView()
                    .transition(.opacity.combined(with: .scale(scale: 0.98)))
            } else {
                DashboardView()
                    .transition(.opacity)
            }

            if auth.activeUser == nil {
                VStack {
                    HStack {
                        Spacer()
                        Button {
                            isDarkTheme.toggle()
                        } label: {
                            Image(systemName: isDarkTheme ? "sun.max.fill" : "moon.fill")
                                .font(.system(size: 14, weight: .bold))
                                .frame(width: 34, height: 34)
                        }
                        .buttonStyle(SecondaryButtonStyle())
                        .help(isDarkTheme ? "Светлая тема" : "Темная тема")
                    }
                    Spacer()
                }
                .padding(18)
            }
        }
        .animation(.easeInOut(duration: 0.25), value: auth.activeUser?.id)
        .alert(
            "Внимание",
            isPresented: Binding(
                get: { auth.errorMessage != nil },
                set: { if !$0 { auth.errorMessage = nil } }
            )
        ) {
            Button("Ок") { auth.errorMessage = nil }
        } message: {
            Text(auth.errorMessage ?? "")
        }
    }
}

struct AuthView: View {
    @EnvironmentObject private var auth: AuthManager

    @State private var isRegistering = true
    @State private var email = ""
    @State private var nickname = ""
    @State private var password = ""

    var body: some View {
        VStack(spacing: 20) {
            VStack(spacing: 8) {
                Text("Химия ЕГЭ")
                    .font(.system(size: 44, weight: .black, design: .rounded))
                    .foregroundStyle(.ink)
            }

            GlassPanel(padding: 22) {
                VStack(spacing: 16) {
                    Picker("", selection: $isRegistering) {
                        Text("Регистрация").tag(true)
                        Text("Вход").tag(false)
                    }
                    .pickerStyle(.segmented)

                    VStack(spacing: 10) {
                        TextField("Почта", text: $email)
                            .textFieldStyle(.roundedBorder)
                        if isRegistering {
                            TextField("Ник", text: $nickname)
                                .textFieldStyle(.roundedBorder)
                        }
                        SecureField("Пароль", text: $password)
                            .textFieldStyle(.roundedBorder)
                    }

                    if isRegistering {
                        PasswordHint(password: password)
                    }

                    Button {
                        submit()
                    } label: {
                        Text(isRegistering ? "Создать аккаунт" : "Войти")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(PrimaryButtonStyle(tint: isRegistering ? .greenAccent : .cyanAccent))
                    .keyboardShortcut(.defaultAction)
                }
                .frame(width: 360)
            }
        }
        .padding()
    }

    private func submit() {
        if isRegistering {
            _ = auth.register(email: email, nickname: nickname, password: password)
        } else {
            _ = auth.login(email: email, password: password)
        }
    }
}

struct PasswordHint: View {
    let password: String

    var body: some View {
        HStack(spacing: 8) {
            Circle()
                .fill(PasswordHasher.validateStrength(password) == nil ? Color.greenAccent : Color.coralAccent)
                .frame(width: 8, height: 8)
            Text(PasswordHasher.validateStrength(password) ?? "Пароль выглядит крепко.")
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(.muted)
            Spacer()
        }
        .padding(.vertical, 2)
    }
}
