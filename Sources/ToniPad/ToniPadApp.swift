import SwiftUI

@main
struct ToniPadApp: App {
    @StateObject private var appState = AppState()
    @Environment(\.scenePhase) private var scenePhase

    init() {
        setupAppearance()
    }

    var body: some Scene {
        WindowGroup {
            ContentView(appState: appState)
                .frame(minWidth: 700, minHeight: 500)
                .onAppear {
                    SessionManager.shared.loadSession(appState: appState)
                    SessionManager.shared.startAutoSave(appState: appState)
                }
                .onChange(of: scenePhase) { phase in
                    if phase == .background {
                        SessionManager.shared.saveSession(appState: appState)
                    }
                }
        }
        .commands {
            CommandGroup(replacing: .newItem) {
                Button("New") {
                    appState.newDocument()
                }
                .keyboardShortcut("n", modifiers: .command)
            }

            CommandGroup(before: .saveItem) {
                Button("Save") {
                    saveCurrentDocument()
                }
                .keyboardShortcut("s", modifiers: .command)

                Button("Save As...") {
                    saveCurrentDocumentAs()
                }
                .keyboardShortcut("s", modifiers: [.command, .shift])

                Button("Close") {
                    closeCurrentDocument()
                }
                .keyboardShortcut("w", modifiers: .command)

                Divider()

                Button("Open...") {
                    if let url = FileService.showOpenPanel() {
                        _ = appState.openDocument(url)
                    }
                }
                .keyboardShortcut("o", modifiers: .command)
            }

            CommandGroup(after: .pasteboard) {
                Divider()

                Button("Find...") {
                    appState.showFindBar.toggle()
                }
                .keyboardShortcut("f", modifiers: .command)

                Button("Replace...") {
                    appState.showFindBar = true
                }
                .keyboardShortcut("h", modifiers: .command)

                Divider()

                Button("Go to Line...") {
                    NotificationCenter.default.post(name: .goToLine, object: nil)
                }
                .keyboardShortcut("g", modifiers: .command)
            }

            CommandGroup(replacing: .toolbar) {
                Divider()

                Toggle("Line Numbers", isOn: $appState.showLineNumbers)
                    .keyboardShortcut("l", modifiers: [.command, .shift])
                    .onChange(of: appState.showLineNumbers) { _ in
                        appState.saveSettings()
                    }

                Toggle("Word Wrap", isOn: $appState.wordWrap)
                    .keyboardShortcut("u", modifiers: [.command, .shift])
                    .onChange(of: appState.wordWrap) { _ in
                        appState.saveSettings()
                    }

                Divider()

                Menu("Tab Size") {
                    Button("2 Spaces") {
                        appState.tabSize = 2
                        appState.saveSettings()
                    }

                    Button("4 Spaces") {
                        appState.tabSize = 4
                        appState.saveSettings()
                    }

                    Button("8 Spaces") {
                        appState.tabSize = 8
                        appState.saveSettings()
                    }

                    Divider()

                    Text("Current: \(appState.tabSize) spaces")
                        .foregroundColor(.secondary)
                }

                Divider()

                Menu("Theme") {
                    ForEach(ThemeMode.allCases, id: \.self) { mode in
                        Button(mode.displayName) {
                            appState.themeMode = mode
                            appState.saveSettings()
                        }
                    }
                }

                Divider()

                Button("Choose Font...") {
                    showFontPicker()
                }
                .keyboardShortcut("t", modifiers: [.command, .shift])
            }

            CommandGroup(replacing: .appInfo) {
                Button("About ToniPad") {
                    showAbout()
                }
            }
        }
    }

    private func setupAppearance() {
        if let font = NSFont(name: "Menlo", size: 14) {
            NSFont.systemFont(ofSize: 14)
            _ = font
        }
    }

    private func saveCurrentDocument() {
        guard let doc = appState.activeDocument else { return }
        _ = FileService.saveDocument(doc, appState: appState)
    }

    private func saveCurrentDocumentAs() {
        guard let doc = appState.activeDocument else { return }
        _ = FileService.saveDocumentAs(doc, appState: appState)
    }

    private func closeCurrentDocument() {
        guard let doc = appState.activeDocument else { return }
        FileService.closeDocument(doc, appState: appState)
    }

    private func showFontPicker() {
        FontManager.shared.showFontPicker(currentFont: appState.activeNSFont) { font in
            appState.fontName = font.familyName ?? "Menlo"
            appState.fontSize = font.pointSize
            appState.saveSettings()
        }
    }

    private func showAbout() {
        let alert = NSAlert()
        alert.messageText = "ToniPad"
        alert.informativeText = """
            A simple text editor for macOS
            Version 1.0.0

            Created by ToniSmar
            tonismar@gmail.com

            Licensed under the MIT License.
            """
        alert.alertStyle = .informational
        alert.addButton(withTitle: "OK")
        alert.runModal()
    }
}

struct ContentView: View {
    @ObservedObject var appState: AppState

    var body: some View {
        MainView(appState: appState)
            .preferredColorScheme(appState.themeMode.colorScheme)
    }
}
