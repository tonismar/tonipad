import SwiftUI

struct TabBarView: View {
    @ObservedObject var appState: AppState

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 0) {
                ForEach(appState.documents) { doc in
                    TabItemView(
                        document: doc,
                        isActive: doc.id == appState.activeDocumentID,
                        onSelect: {
                            appState.activeDocumentID = doc.id
                        },
                        onClose: {
                            FileService.closeDocument(doc, appState: appState)
                        },
                        onCloseAll: {
                            FileService.closeAllDocuments(appState: appState)
                        }
                    )
                }
            }
            .padding(.horizontal, 4)
        }
        .frame(height: 32)
        .background(Color(nsColor: .controlBackgroundColor))
        .overlay(
            Divider(), alignment: .bottom
        )
    }
}

struct TabItemView: View {
    @ObservedObject var document: Document
    let isActive: Bool
    let onSelect: () -> Void
    let onClose: () -> Void
    let onCloseAll: () -> Void

    @State private var isHovering = false

    var body: some View {
        HStack(spacing: 6) {
            Text(document.displayName)
                .font(.system(size: 12))
                .lineLimit(1)
                .truncationMode(.middle)
                .frame(maxWidth: 160)
                .foregroundColor(isActive ? .primary : .secondary)

            if document.isModified {
                Circle()
                    .fill(Color.orange)
                    .frame(width: 6, height: 6)
            }

            if isHovering || isActive {
                Button(action: onClose) {
                    Image(systemName: "xmark")
                        .font(.system(size: 8, weight: .medium))
                        .foregroundColor(.secondary)
                }
                .buttonStyle(.plain)
                .frame(width: 16, height: 16)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 4)
        .background(
            RoundedRectangle(cornerRadius: 6)
                .fill(isActive ? Color.accentColor.opacity(0.15) : Color.clear)
        )
        .onHover { hovering in
            isHovering = hovering
        }
        .onTapGesture(perform: onSelect)
        .contextMenu {
            Button("Save") {
                NotificationCenter.default.post(name: .saveDocument, object: document)
            }
            .keyboardShortcut("s", modifiers: .command)

            Button("Save As...") {
                NotificationCenter.default.post(name: .saveDocumentAs, object: document)
            }
            .keyboardShortcut("s", modifiers: [.command, .shift])

            Divider()

            Button("Close") {
                onClose()
            }
            .keyboardShortcut("w", modifiers: .command)

            Button("Close All") {
                onCloseAll()
            }
        }
    }
}

extension Notification.Name {
    static let saveDocument = Notification.Name("saveDocument")
    static let saveDocumentAs = Notification.Name("saveDocumentAs")
    static let closeAllDocuments = Notification.Name("closeAllDocuments")
    static let openDocument = Notification.Name("openDocument")
    static let newDocument = Notification.Name("newDocument")
    static let toggleFindBar = Notification.Name("toggleFindBar")
    static let showFontPicker = Notification.Name("showFontPicker")
    static let toggleLineNumbers = Notification.Name("toggleLineNumbers")
    static let toggleWordWrap = Notification.Name("toggleWordWrap")
    static let goToLine = Notification.Name("goToLine")
}
