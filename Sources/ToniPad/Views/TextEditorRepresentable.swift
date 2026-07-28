import SwiftUI
import AppKit

struct TextEditorRepresentable: NSViewRepresentable {
    @Binding var text: String
    let font: NSFont
    let isEditable: Bool
    let wordWrap: Bool
    let tabSize: Int
    let fileType: FileType
    let onTextChange: (String) -> Void
    let onCursorChange: (Int, Int) -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    func makeNSView(context: Context) -> NSScrollView {
        let scrollView = NSTextView.scrollableTextView()
        guard let textView = scrollView.documentView as? NSTextView else { return scrollView }

        textView.font = font
        textView.isEditable = isEditable
        textView.isRichText = true
        textView.allowsUndo = true
        textView.autoresizingMask = [.width, .height]
        textView.textContainerInset = NSSize(width: 2, height: 8)
        textView.textContainer?.lineFragmentPadding = 0
        textView.delegate = context.coordinator
        textView.backgroundColor = NSColor.textBackgroundColor
        textView.insertionPointColor = NSColor.labelColor
        textView.selectedTextAttributes = [
            .backgroundColor: NSColor.controlAccentColor.withAlphaComponent(0.3),
            .foregroundColor: NSColor.labelColor
        ]

        if wordWrap {
            textView.textContainer?.widthTracksTextView = true
            textView.isHorizontallyResizable = false
        } else {
            textView.textContainer?.widthTracksTextView = false
            textView.isHorizontallyResizable = true
            textView.textContainer?.containerSize = NSSize(width: CGFloat.greatestFiniteMagnitude, height: CGFloat.greatestFiniteMagnitude)
        }

        let highlighted = SyntaxHighlighter.highlight(text, font: font, fileType: fileType)
        textView.textStorage?.setAttributedString(highlighted)

        NotificationCenter.default.addObserver(
            context.coordinator,
            selector: #selector(Coordinator.handleGoToLine(_:)),
            name: .goToLineNotification,
            object: nil
        )

        return scrollView
    }

    func updateNSView(_ nsView: NSScrollView, context: Context) {
        guard let textView = nsView.documentView as? NSTextView else { return }
        let coordinator = context.coordinator

        coordinator.parent = self
        textView.font = font
        coordinator.currentTabSize = tabSize

        textView.backgroundColor = NSColor.textBackgroundColor
        textView.insertionPointColor = NSColor.labelColor
        textView.selectedTextAttributes = [
            .backgroundColor: NSColor.controlAccentColor.withAlphaComponent(0.3),
            .foregroundColor: NSColor.labelColor
        ]

        if wordWrap {
            textView.textContainer?.widthTracksTextView = true
            textView.isHorizontallyResizable = false
        } else {
            textView.textContainer?.widthTracksTextView = false
            textView.isHorizontallyResizable = true
            textView.textContainer?.containerSize = NSSize(width: CGFloat.greatestFiniteMagnitude, height: CGFloat.greatestFiniteMagnitude)
        }

        if !coordinator.isUpdating && textView.string != text && !textView.hasMarkedText() {
            let savedRange = textView.selectedRange
            coordinator.isUpdating = true
            let highlighted = SyntaxHighlighter.highlight(text, font: font, fileType: fileType)
            textView.textStorage?.setAttributedString(highlighted)
            coordinator.isUpdating = false
            let nsLength = (text as NSString).length
            if savedRange.location <= nsLength {
                textView.selectedRange = savedRange
            }
        } else if coordinator.lastFileType != fileType {
            let savedRange = textView.selectedRange
            coordinator.isUpdating = true
            let highlighted = SyntaxHighlighter.highlight(textView.string, font: font, fileType: fileType)
            textView.textStorage?.setAttributedString(highlighted)
            let nsLength = (textView.string as NSString).length
            if savedRange.location <= nsLength {
                textView.selectedRange = savedRange
            }
            coordinator.isUpdating = false
        }

        coordinator.lastFileType = fileType
    }

    class Coordinator: NSObject, NSTextViewDelegate {
        var parent: TextEditorRepresentable
        var isUpdating = false
        var currentTabSize = 4
        var lastFileType: FileType?

        init(_ parent: TextEditorRepresentable) {
            self.parent = parent
            self.currentTabSize = parent.tabSize
            self.lastFileType = parent.fileType
        }

        func textDidChange(_ notification: Notification) {
            guard let textView = notification.object as? NSTextView else { return }
            guard !isUpdating else { return }

            let currentText = textView.string
            let savedRange = textView.selectedRange
            parent.text = currentText
            parent.onTextChange(currentText)
            updateCursorInfo(textView)

            isUpdating = true
            let highlighted = SyntaxHighlighter.highlight(currentText, font: parent.font, fileType: parent.fileType)
            textView.textStorage?.setAttributedString(highlighted)
            let nsLength = (currentText as NSString).length
            if savedRange.location <= nsLength {
                textView.selectedRange = savedRange
            }
            isUpdating = false
        }

        func textView(_ textView: NSTextView, doCommandBy commandSelector: Selector) -> Bool {
            if commandSelector == #selector(NSResponder.insertTab(_:)) {
                let spaces = String(repeating: " ", count: currentTabSize)
                let range = textView.selectedRange
                textView.insertText(spaces, replacementRange: range)
                return true
            }
            return false
        }

        func textViewDidChangeSelection(_ notification: Notification) {
            guard let textView = notification.object as? NSTextView else { return }
            updateCursorInfo(textView)
        }

        private func updateCursorInfo(_ textView: NSTextView) {
            let range = textView.selectedRange
            let nsString = textView.string as NSString
            let lineRange = nsString.lineRange(for: NSRange(location: range.location, length: 0))
            let textBeforeCursor = nsString.substring(to: range.location)
            let lineNumber = textBeforeCursor.components(separatedBy: .newlines).count
            let column = range.location - lineRange.location + 1
            parent.onCursorChange(lineNumber, column)
        }

        @objc func handleGoToLine(_ notification: Notification) {
            guard let line = notification.object as? Int else { return }
            guard let scrollView = findTextViewScrollView() else { return }
            guard let textView = scrollView.documentView as? NSTextView else { return }
            let nsString = textView.string as NSString
            let lines = textView.string.components(separatedBy: .newlines)
            let targetLine = min(max(line, 1), lines.count)
            var location = 0
            for i in 0..<targetLine - 1 {
                location += (lines[i] as NSString).length + 1
            }
            location = min(location, nsString.length)
            let range = NSRange(location: location, length: 0)
            textView.selectedRange = range
            textView.scrollRangeToVisible(range)
        }

        private func findTextViewScrollView() -> NSScrollView? {
            guard let window = NSApp.keyWindow else { return nil }
            return window.contentViewController?.view.subviews.compactMap({ $0 as? NSScrollView }).first
        }
    }
}
