//
//  ContentView.swift
//  ChooseYourStrawHat
//
//  Created by Trey Jennings on 9/11/25.
//

import SwiftUI

enum Route: Hashable { case onboarding }

struct ContentView: View {
    @State private var sway = false
    @State private var fontSize: CGFloat = 72
    @State private var useAltGradient = false

    var body: some View {
        NavigationStack {
            ZStack {
                // Background
                Image("backGround")
                    .resizable()
                    .scaledToFill()
                    .scaleEffect(1.06)
                    .offset(x: sway ? 18 : -18)
                    .animation(
                        .easeInOut(duration: 4).repeatForever(
                            autoreverses: true
                        ),
                        value: sway
                    )
                    .ignoresSafeArea()

                // One geometry block drives vertical placement & spacing
                GeometryReader { geo in
                    let top = geo.safeAreaInsets.top
                    let y = top + geo.size.height * 0.18  // ≈ top third; tweak 0.18–0.22

                    VStack(spacing: 16) {
                        // Title
                        Text("One Piece")
                            .font(.system(size: fontSize, weight: .bold))
                            .foregroundStyle(
                                LinearGradient(
                                    colors: useAltGradient
                                        ? [.purple, .pink] : [.white, .red],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .shadow(
                                color: .black.opacity(0.35),
                                radius: 10,
                                y: 2
                            )
                            .multilineTextAlignment(.center)
                            .minimumScaleFactor(0.6)

                        // Subtitle
                        Text("Choose your Straw Hat and set sail.")
                            .font(.headline)
                            .foregroundColor(.white.opacity(0.95))
                            .frame(maxWidth: 360)
                            .multilineTextAlignment(.center)
                            .padding(.top, 2)

                        // Button
                        NavigationLink(value: Route.onboarding) {
                            Text("Start Adventure")
                                .font(.headline.bold())
                                .foregroundColor(.white)
                                .padding(.vertical, 14)
                                .padding(.horizontal, 28)
                                .background(Capsule().fill(Color.red))
                                .shadow(
                                    color: .black.opacity(0.25),
                                    radius: 10,
                                    y: 4
                                )
                        }
                        .buttonStyle(.plain)
                        .padding(.top, 6)
                    }
                    .frame(maxWidth: .infinity, alignment: .top)
                    .padding(.top, y)
                    .padding(.horizontal, 24)
                }
            }
            .onAppear { sway = true }
            .navigationDestination(for: Route.self) { route in
                switch route {
                case .onboarding:
                    OnboardingView()  // your next screen
                }
            }
        }
    }
}

// Shared animated background
struct SwayBackground: View {
    @State private var sway = false
    var body: some View {
        Image("backGround")
            .resizable()
            .scaledToFill()
            .scaleEffect(1.06)
            .offset(x: sway ? 18 : -18)
            .animation(
                .easeInOut(duration: 4).repeatForever(autoreverses: true),
                value: sway
            )
            .ignoresSafeArea()
            .onAppear { sway = true }
    }
}

// Onboarding with centered Login → Selection flow
struct OnboardingView: View {
    @State private var step = 0

    // login state
    @State private var username = ""
    @State private var password = ""
    @FocusState private var focusedField: Field?
    enum Field { case user, pass }

    var body: some View {
        ZStack {
            SwayBackground()

            TabView(selection: $step) {
                loginPage.tag(0)
                CharacterSelectionView(username: username).tag(1)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
        }
        .navigationBarBackButtonHidden(true)
    }

    // MARK: - Centered Login Page
    private var loginPage: some View {
        VStack(spacing: 18) {
            Text("Log In")
                .font(.title.bold())
                .foregroundColor(.white)
                .shadow(radius: 6)

            VStack(spacing: 12) {
                TextField("Username", text: $username)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled(true)
                    .textContentType(.username)
                    .submitLabel(.next)
                    .padding(.vertical, 14)
                    .padding(.horizontal, 20)
                    .frame(maxWidth: 320)  // numeric, centered width
                    .background(
                        .ultraThinMaterial,
                        in: RoundedRectangle(cornerRadius: 14)
                    )
                    .focused($focusedField, equals: .user)
                    .onSubmit { focusedField = .pass }

                SecureField("Password", text: $password)
                    .textContentType(.password)
                    .submitLabel(.go)
                    .padding(.vertical, 14)
                    .padding(.horizontal, 20)
                    .frame(maxWidth: 320)
                    .background(
                        .ultraThinMaterial,
                        in: RoundedRectangle(cornerRadius: 14)
                    )
                    .focused($focusedField, equals: .pass)
                    .onSubmit { advanceIfValid() }
            }

            Button(action: advanceIfValid) {
                Text("Continue")
                    .font(.headline.bold())
                    .foregroundColor(.white)
                    .padding(.vertical, 12)
                    .padding(.horizontal, 28)
                    .background(Capsule().fill(Color.red))
                    .shadow(color: .black.opacity(0.25), radius: 10, y: 4)
            }
            .disabled(!isValid)
            .opacity(isValid ? 1 : 0.6)
        }
        // Center the whole form vertically + horizontally
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(.horizontal, 24)
        .multilineTextAlignment(.center)
    }

    // MARK: - Helpers
    private var isValid: Bool {
        !username.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && !password.isEmpty && password.count >= 4
    }

    private func advanceIfValid() {
        guard isValid else {
            if username.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            {
                focusedField = .user
            } else {
                focusedField = .pass
            }
            return
        }
        withAnimation(.easeInOut) { step = 1 }
    }
}

struct CharacterSelectionView: View {
    let username: String

    @State private var pickedIndex = 0
    @State private var didSelect = false

    // Images in Assets: luffyImage, zoroImage, namiImage, sanjiImage, usoppImage
    private let crew: [(name: String, image: String)] = [
        ("Luffy", "luffyImage"),
        ("Zoro", "zoroImage"),
        ("Nami", "namiImage"),
        ("Sanji", "sanjiImage"),
        ("Usopp", "usoppImage"),
    ]

    var body: some View {
        ZStack {
            SwayBackground()

            VStack(spacing: 16) {
                // Header
                VStack(spacing: 6) {
                    Text("Welcome, \(username.isEmpty ? "Pirate" : username)")
                        .font(.title2.bold())
                        .foregroundColor(.red)
                        .shadow(radius: 6)

                    Text("Choose Your Straw Hat")
                        .font(.headline)
                        .foregroundColor(.red.opacity(0.9))
                }
                .multilineTextAlignment(.center)
                .padding(.top, 24)

                // Swipeable carousel (fully transparent container)
                TabView(selection: $pickedIndex) {
                    ForEach(crew.indices, id: \.self) { i in
                        VStack(spacing: 10) {
                            Image(crew[i].image)
                                .resizable()
                                .scaledToFit()
                                .frame(maxHeight: 320)
                                .shadow(
                                    color: .black.opacity(0.35),
                                    radius: 12,
                                    y: 4
                                )

                        }
                        .padding(.horizontal, 24)
                        .tag(i)
                        .background(Color.clear)  // page content transparent
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .always))
                .background(Color.clear)  // TabView background transparent
                .frame(height: 390)

                // Select button
                Button {
                    didSelect = true
                    UIImpactFeedbackGenerator(style: .soft).impactOccurred()
                } label: {
                    Text("Select \(crew[pickedIndex].name)")
                        .font(.headline.bold())
                        .foregroundColor(.white)
                        .padding(.vertical, 12)
                        .padding(.horizontal, 24)
                        .background(Capsule().fill(Color.red))
                        .shadow(color: .black.opacity(0.25), radius: 10, y: 4)
                }

                if didSelect {
                    Text("Welcome to the New World.")
                        .font(.headline)
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.white, .red],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .transition(.opacity)
                        .padding(.top, 6)
                }

                Spacer()
            }
            .padding(.horizontal, 16)
        }
        .navigationBarBackButtonHidden(true)
    }
}

#Preview {
    ContentView()
}
