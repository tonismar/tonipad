import SwiftUI

struct EditorView: View {
    @ObservedObject var appState: AppState
    @ObservedObject var document: Document
    @State private var searchText: String = ""
    @State private var goToLineNumber: String = ""
    @State private var showGoToLine: Bool = false

    var body: some View {
        HStack(spacing: 0) {
            if appState.showLineNumbers {
                LineNumbersView(
                    lineCount: lineCount,
                    lineHeight: appState.fontSize * 1.5
                )
                .frame(width: 50)
            }

            TextEditorRepresentable(
                text: $document.content,
                font: appState.activeNSFont,
                isEditable: true,
                wordWrap: appState.wordWrap,
                tabSize: appState.tabSize,
                fileType: fileType,
                onTextChange: { _ in
                    document.isModified = true
                    appState.contentChanged = Date()
                },
                onCursorChange: { line, col in
                    document.cursorLine = line
                    document.cursorColumn = col
                }
            )
        }
        .background(Color(nsColor: .textBackgroundColor))
        .onReceive(NotificationCenter.default.publisher(for: .saveDocument)) { notification in
            if let doc = notification.object as? Document, doc.id == document.id {
                saveDocument(doc)
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: .saveDocumentAs)) { notification in
            if let doc = notification.object as? Document, doc.id == document.id {
                saveDocumentAs(doc)
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: .goToLine)) { _ in
            showGoToLine = true
        }
        .sheet(isPresented: $showGoToLine) {
            GoToLineSheet(lineNumber: $goToLineNumber, isPresented: $showGoToLine) { line in
                NotificationCenter.default.post(name: .goToLineNotification, object: line)
            }
        }
    }

    private var fileType: FileType {
        if let url = document.fileURL {
            return FileType.from(url: url)
        }
        return .text
    }

    private var lineCount: Int {
        document.content.components(separatedBy: .newlines).count
    }

    private func saveDocument(_ doc: Document) {
        _ = FileService.saveDocument(doc, appState: appState)
    }

    private func saveDocumentAs(_ doc: Document) {
        _ = FileService.saveDocumentAs(doc, appState: appState)
    }
}

extension Notification.Name {
    static let goToLineNotification = Notification.Name("goToLineNotification")
}

struct GoToLineSheet: View {
    @Binding var lineNumber: String
    @Binding var isPresented: Bool
    let onGoTo: (Int) -> Void

    var body: some View {
        VStack(spacing: 16) {
            Text("Go to Line")
                .font(.headline)

            TextField("Line number", text: $lineNumber)
                .textFieldStyle(.roundedBorder)
                .frame(width: 200)
                .onSubmit {
                    if let line = Int(lineNumber), line > 0 {
                        onGoTo(line)
                        isPresented = false
                    }
                }

            HStack {
                Button("Cancel") {
                    isPresented = false
                }
                .keyboardShortcut(.cancelAction)

                Button("Go") {
                    if let line = Int(lineNumber), line > 0 {
                        onGoTo(line)
                        isPresented = false
                    }
                }
                .keyboardShortcut(.defaultAction)
            }
        }
        .padding(20)
        .frame(width: 280)
    }
}
