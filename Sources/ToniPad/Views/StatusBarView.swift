import SwiftUI

struct StatusBarView: View {
    @ObservedObject var appState: AppState

    var body: some View {
        HStack(spacing: 16) {
            if appState.activeDocument != nil {
                Text(appState.cursorPosition)
                    .font(.system(size: 11, design: .monospaced))
                    .foregroundColor(.secondary)
            }

            if let doc = appState.activeDocument {
                Text("\(lineCount) lines")
                    .font(.system(size: 11, design: .monospaced))
                    .foregroundColor(.secondary)

                Text("\(doc.content.count) chars")
                    .font(.system(size: 11, design: .monospaced))
                    .foregroundColor(.secondary)
            }

            Spacer()

            if let doc = appState.activeDocument {
                Text(doc.fileURL?.lastPathComponent ?? "Untitled")
                    .font(.system(size: 11, design: .monospaced))
                    .foregroundColor(.secondary)
                    .lineLimit(1)
                    .truncationMode(.head)
                    .frame(maxWidth: 300)
            }

            Text("UTF-8")
                .font(.system(size: 11, design: .monospaced))
                .foregroundColor(.secondary)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 4)
        .background(Color(nsColor: .controlBackgroundColor))
        .overlay(
            Divider(), alignment: .top
        )
    }

    private var lineCount: Int {
        guard let doc = appState.activeDocument else { return 0 }
        return doc.content.components(separatedBy: .newlines).count
    }
}
