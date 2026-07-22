import SwiftUI
import AppKit

struct TextEditorRepresentable: NSViewRepresentable {
    @Binding var text: String
    let font: NSFont
    let isEditable: Bool
    let wordWrap: Bool
    let tabSize: Int
    let onTextChange: (String) -> Void
    let onCursorChange: (Int, Int) -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    func makeNSView(context: Context) -> NSScrollView {
        let scrollView = NSTextView.scrollableTextView()
        let textView = scrollView.documentView as! NSTextView

        textView.font = font
        textView.isEditable = isEditable
        textView.isRichText = false
        textView.allowsUndo = true
        textView.autoresizingMask = [.width, .height]
        textView.textContainerInset = NSSize(width: 2, height: 8)
        textView.textContainer?.lineFragmentPadding = 0
        textView.delegate = context.coordinator
        textView.backgroundColor = NSColor.textBackgroundColor
        textView.textColor = NSColor.labelColor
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

        textView.string = text

        NotificationCenter.default.addObserver(
            context.coordinator,
            selector: #selector(Coordinator.handleGoToLine(_:)),
            name: .goToLineNotification,
            object: nil
        )

        return scrollView
    }

    func updateNSView(_ nsView: NSScrollView, context: Context) {
        let textView = nsView.documentView as! NSTextView
        let coordinator = context.coordinator

        coordinator.parent = self
        textView.font = font
        coordinator.currentTabSize = tabSize

        textView.backgroundColor = NSColor.textBackgroundColor
        textView.textColor = NSColor.labelColor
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
            textView.string = text
            coordinator.isUpdating = false
            let nsLength = (text as NSString).length
            if savedRange.location <= nsLength {
                textView.selectedRange = savedRange
            }
        }
    }

    class Coordinator: NSObject, NSTextViewDelegate {
        var parent: TextEditorRepresentable
        var isUpdating = false
        var currentTabSize = 4

        init(_ parent: TextEditorRepresentable) {
            self.parent = parent
            self.currentTabSize = parent.tabSize
        }

        func textDidChange(_ notification: Notification) {
            guard let textView = notification.object as? NSTextView else { return }
            guard !isUpdating else { return }

            let currentText = textView.string
            parent.text = currentText
            parent.onTextChange(currentText)
            updateCursorInfo(textView)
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
            let textView = scrollView.documentView as! NSTextView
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
