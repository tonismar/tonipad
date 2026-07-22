import SwiftUI

struct MainView: View {
    @ObservedObject var appState: AppState

    var body: some View {
        VStack(spacing: 0) {
            if !appState.documents.isEmpty {
                TabBarView(appState: appState)
            }

            if appState.showFindBar {
                FindReplaceView(appState: appState)
            }

            if let doc = appState.activeDocument {
                EditorView(appState: appState, document: doc)
            } else {
                WelcomeView(appState: appState)
            }

            StatusBarView(appState: appState)
        }
        .frame(minWidth: 600, minHeight: 400)
    }
}

struct WelcomeView: View {
    @ObservedObject var appState: AppState

    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "doc.text")
                .font(.system(size: 64))
                .foregroundColor(.secondary)

            Text("ToniPad")
                .font(.system(size: 32, weight: .light))

            Text("A simple text editor for macOS")
                .foregroundColor(.secondary)

            HStack(spacing: 16) {
                Button("New File") {
                    appState.newDocument()
                }
                .keyboardShortcut("n", modifiers: .command)

                Button("Open File") {
                    if let url = FileService.showOpenPanel() {
                        _ = appState.openDocument(url)
                    }
                }
                .keyboardShortcut("o", modifiers: .command)
            }
            .padding(.top, 10)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(nsColor: .windowBackgroundColor))
    }
}
