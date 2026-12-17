import SwiftUI

@main
struct MorseCodeKeyboardApp: App {
    var body: some Scene {
        WindowGroup {
            KeyboardSetupView()
        }
    }
}

private struct KeyboardSetupView: View {
    @Environment(\.openURL) private var openURL
    @State private var hapticsEnabled = KeyboardPreferences.hapticsEnabled
    @State private var errorMessage: String?

    var body: some View {
        NavigationStack {
            Form {
                VStack(spacing: 10) {
                    Image("Brand")
                        .resizable()
                        .frame(width: 100, height: 100)
                        .shadow(color: .black.opacity(0.14), radius: 4, y: 3)
                        .accessibilityHidden(true)
                    Text("Morse Code Keyboard")
                        .font(.largeTitle.bold())
                        .accessibilityAddTraits(.isHeader)
                    Text("Tap for a dot. Hold for a dash.")
                        .foregroundStyle(.secondary)
                }
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)
                .padding(.top, 12)
                .listRowBackground(Color.clear)

                Section {
                    Button {
                        openURL(URL(string: UIApplication.openSettingsURLString)!) { accepted in
                            if !accepted {
                                errorMessage = "In Settings, go to General → Keyboard → Keyboards → Add New Keyboard and choose Morse Code Keyboard."
                            }
                        }
                    } label: {
                        HStack {
                            Image(systemName: "gearshape")
                            Text("Open Settings").foregroundStyle(Color.primary)
                            Spacer()
                            Image(systemName: "arrow.up.right").foregroundStyle(Color.secondary)
                        }
                    }
                } header: {
                    Text("Setup")
                } footer: {
                    Text("General → Keyboard → Keyboards → Add New Keyboard → Morse Code Keyboard.\n\nHold the globe key to switch to Morse Code.")
                }

                Section {
                    Toggle("Haptics", isOn: Binding(get: { hapticsEnabled }, set: { enabled in
                        if KeyboardPreferences.setHaptics(enabled) {
                            hapticsEnabled = enabled
                        } else {
                            errorMessage = "Couldn’t save your haptics preference. Try again."
                        }
                    }))
                } header: {
                    Text("Feedback")
                } footer: {
                    Text("Feel a light tap for dots and a stronger tap for dashes. Requires Full Access.")
                }

                Section {
                    NavigationLink("Privacy") {
                        Form {
                            Section("Typing") {
                                Text("The keyboard converts taps and holds into letters on your device. It sends letters to the app you’re using and keeps no typing history.")
                            }
                            Section("Full Access") {
                                Text("Full Access lets the keyboard use haptics. iOS also permits network access, but Morse Code Keyboard works offline and sends no data over the internet.")
                                Text("You can turn off Full Access in Settings and keep typing.")
                            }
                            Section("Preferences") {
                                Text("The app and keyboard share your haptics preference through the Keychain on this device.")
                            }
                            Section {
                                Link("Privacy Policy", destination: URL(string: "https://github.com/tvr-works/morse-code-keyboard/blob/main/PRIVACY.md")!)
                                Link("Support", destination: URL(string: "https://github.com/tvr-works/morse-code-keyboard/blob/main/SUPPORT.md")!)
                            }
                        }
                        .navigationTitle("Privacy")
                    }
                } footer: {
                    Text("Typing stays on your device.")
                }
            }
            .toolbar(.hidden, for: .navigationBar)
            .alert("Morse Code Keyboard", isPresented: Binding(
                get: { errorMessage != nil },
                set: { if !$0 { errorMessage = nil } }
            )) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(errorMessage ?? "")
            }
        }
    }
}

#Preview {
    KeyboardSetupView()
}
