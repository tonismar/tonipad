import SwiftUI

struct FindReplaceView: View {
    @ObservedObject var appState: AppState
    @State private var replaceVisible: Bool = false
    @State private var matchCount: Int = 0
    @State private var currentMatch: Int = 0

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.secondary)

                TextField("Find", text: $appState.searchText)
                    .textFieldStyle(.plain)
                    .font(.system(size: 13))
                    .onSubmit { findNext() }

                if !appState.searchText.isEmpty {
                    Text("\(currentMatch)/\(matchCount)")
                        .font(.system(size: 11))
                        .foregroundColor(.secondary)
                }

                Button(action: findPrevious) {
                    Image(systemName: "chevron.up")
                        .font(.system(size: 10))
                }
                .buttonStyle(.plain)
                .disabled(appState.searchText.isEmpty)

                Button(action: findNext) {
                    Image(systemName: "chevron.down")
                        .font(.system(size: 10))
                }
                .buttonStyle(.plain)
                .disabled(appState.searchText.isEmpty)

                Divider()
                    .frame(height: 16)

                Button(action: { appState.matchCase.toggle() }) {
                    Text("Aa")
                        .font(.system(size: 11, weight: appState.matchCase ? .bold : .medium))
                        .foregroundColor(appState.matchCase ? .accentColor : .secondary)
                }
                .buttonStyle(.plain)
                .help("Match Case")

                Button(action: { appState.useRegex.toggle() }) {
                    Text(".*")
                        .font(.system(size: 11, weight: appState.useRegex ? .bold : .medium))
                        .foregroundColor(appState.useRegex ? .accentColor : .secondary)
                }
                .buttonStyle(.plain)
                .help("Use Regular Expression")

                Button(action: { replaceVisible.toggle() }) {
                    Image(systemName: "arrow.triangle.2.circlepath")
                        .font(.system(size: 11))
                }
                .buttonStyle(.plain)
                .help("Toggle Replace")

                Spacer()

                Button(action: { appState.showFindBar = false }) {
                    Image(systemName: "xmark")
                        .font(.system(size: 10))
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)

            if replaceVisible {
                HStack(spacing: 8) {
                    Image(systemName: "arrow.right")
                        .foregroundColor(.secondary)
                        .frame(width: 16)

                    TextField("Replace", text: $appState.replaceText)
                        .textFieldStyle(.plain)
                        .font(.system(size: 13))

                    Button("Replace") {
                        replaceCurrent()
                    }
                    .buttonStyle(.plain)
                    .font(.system(size: 12))
                    .disabled(appState.searchText.isEmpty)

                    Button("Replace All") {
                        replaceAll()
                    }
                    .buttonStyle(.plain)
                    .font(.system(size: 12))
                    .disabled(appState.searchText.isEmpty)

                    Spacer()
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
            }
        }
        .background(Color(nsColor: .controlBackgroundColor))
        .overlay(
            Divider(), alignment: .bottom
        )
    }

    private func findNext() {
        NotificationCenter.default.post(
            name: .findNext,
            object: FindDirection(direction: .forward, text: appState.searchText, useRegex: appState.useRegex, matchCase: appState.matchCase)
        )
    }

    private func findPrevious() {
        NotificationCenter.default.post(
            name: .findPrevious,
            object: FindDirection(direction: .backward, text: appState.searchText, useRegex: appState.useRegex, matchCase: appState.matchCase)
        )
    }

    private func replaceCurrent() {
        NotificationCenter.default.post(
            name: .replaceCurrent,
            object: ReplaceInfo(searchText: sanitizeRegex(appState.searchText), replaceText: appState.replaceText, useRegex: appState.useRegex, matchCase: appState.matchCase)
        )
    }

    private func replaceAll() {
        NotificationCenter.default.post(
            name: .replaceAll,
            object: ReplaceInfo(searchText: sanitizeRegex(appState.searchText), replaceText: appState.replaceText, useRegex: appState.useRegex, matchCase: appState.matchCase)
        )
    }

    private func sanitizeRegex(_ pattern: String) -> String {
        guard appState.useRegex else { return pattern }
        guard (try? NSRegularExpression(pattern: pattern)) != nil else { return NSRegularExpression.escapedPattern(for: pattern) }
        if pattern.count > 500 { return NSRegularExpression.escapedPattern(for: pattern) }
        return pattern
    }
}

struct FindDirection {
    enum Direction { case forward, backward }
    let direction: Direction
    let text: String
    let useRegex: Bool
    let matchCase: Bool
}

struct ReplaceInfo {
    let searchText: String
    let replaceText: String
    let useRegex: Bool
    let matchCase: Bool
}

extension Notification.Name {
    static let findNext = Notification.Name("findNext")
    static let findPrevious = Notification.Name("findPrevious")
    static let replaceCurrent = Notification.Name("replaceCurrent")
    static let replaceAll = Notification.Name("replaceAll")
}
