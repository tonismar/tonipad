import Foundation
import SwiftUI
import Combine

enum ThemeMode: String, CaseIterable {
    case system
    case light
    case dark

    var displayName: String {
        switch self {
        case .system: return "System"
        case .light: return "Light"
        case .dark: return "Dark"
        }
    }

    var colorScheme: ColorScheme? {
        switch self {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }
}

final class AppState: ObservableObject {
    @Published var documents: [Document] = []
    @Published var activeDocumentID: UUID?
    @Published var showLineNumbers: Bool = true
    @Published var wordWrap: Bool = false
    @Published var fontName: String = "Menlo"
    @Published var fontSize: CGFloat = 14
    @Published var showFindBar: Bool = false
    @Published var searchText: String = ""
    @Published var replaceText: String = ""
    @Published var useRegex: Bool = false
    @Published var matchCase: Bool = false
    @Published var contentChanged = Date()
    @Published var tabSize: Int = 4
    @Published var themeMode: ThemeMode = .system

    var hasRestoredSession = false

    var activeDocument: Document? {
        get { documents.first { $0.id == activeDocumentID } }
        set {
            if let doc = newValue {
                activeDocumentID = doc.id
            }
        }
    }

    var activeFont: Font {
        Font.custom(fontName, size: fontSize)
    }

    var activeNSFont: NSFont {
        NSFont(name: fontName, size: fontSize) ?? NSFont.monospacedSystemFont(ofSize: fontSize, weight: .regular)
    }

    var lineCount: Int {
        guard let doc = activeDocument else { return 0 }
        return doc.content.components(separatedBy: .newlines).count
    }

    var cursorPosition: String {
        guard let doc = activeDocument else { return "Ln 1, Col 1" }
        return "Ln \(doc.cursorLine), Col \(doc.cursorColumn)"
    }

    init() {
        loadSettings()
    }

    func newDocument() {
        let doc = Document()
        documents.append(doc)
        activeDocumentID = doc.id
    }

    func openDocument(_ url: URL) -> Bool {
        let resolved = FileService.resolve(url)
        if let existing = documents.first(where: { $0.fileURL?.resolvingSymlinksInPath() == resolved }) {
            activeDocumentID = existing.id
            return true
        }

        guard let content = try? String(contentsOf: resolved, encoding: .utf8) else {
            return false
        }

        let doc = Document(content: content, fileName: resolved.lastPathComponent, fileURL: resolved)
        documents.append(doc)
        activeDocumentID = doc.id
        return true
    }

    func closeDocument(_ doc: Document) {
        guard let index = documents.firstIndex(where: { $0.id == doc.id }) else { return }
        documents.remove(at: index)

        if activeDocumentID == doc.id {
            if documents.isEmpty {
                activeDocumentID = nil
            } else {
                let newIndex = min(index, documents.count - 1)
                activeDocumentID = documents[newIndex].id
            }
        }
    }

    func closeAllDocuments() {
        documents.removeAll()
        activeDocumentID = nil
    }

    func saveDocument(_ doc: Document) -> Bool {
        guard let url = doc.fileURL else { return false }
        let resolved = FileService.resolve(url)
        do {
            try doc.content.write(to: resolved, atomically: true, encoding: .utf8)
            doc.isModified = false
            return true
        } catch {
            return false
        }
    }

    func saveDocumentAs(_ doc: Document, to url: URL) -> Bool {
        let resolved = FileService.resolve(url)
        do {
            try doc.content.write(to: resolved, atomically: true, encoding: .utf8)
            doc.fileURL = resolved
            doc.fileName = resolved.lastPathComponent
            doc.isModified = false
            return true
        } catch {
            return false
        }
    }

    func saveSettings() {
        let defaults = UserDefaults.standard
        defaults.set(showLineNumbers, forKey: "showLineNumbers")
        defaults.set(wordWrap, forKey: "wordWrap")
        defaults.set(fontName, forKey: "fontName")
        defaults.set(fontSize, forKey: "fontSize")
        defaults.set(tabSize, forKey: "tabSize")
        defaults.set(themeMode.rawValue, forKey: "themeMode")
    }

    func loadSettings() {
        let defaults = UserDefaults.standard
        showLineNumbers = defaults.bool(forKey: "showLineNumbers")
        if !defaults.bool(forKey: "hasLaunchedBefore") {
            showLineNumbers = true
            defaults.set(true, forKey: "showLineNumbers")
            defaults.set(false, forKey: "wordWrap")
            defaults.set("Menlo", forKey: "fontName")
            defaults.set(CGFloat(14), forKey: "fontSize")
            defaults.set(4, forKey: "tabSize")
            defaults.set(ThemeMode.system.rawValue, forKey: "themeMode")
            defaults.set(true, forKey: "hasLaunchedBefore")
        }
        wordWrap = defaults.bool(forKey: "wordWrap")
        fontName = defaults.string(forKey: "fontName") ?? "Menlo"
        fontSize = defaults.double(forKey: "fontSize") > 0 ? defaults.double(forKey: "fontSize") : 14
        tabSize = defaults.integer(forKey: "tabSize") > 0 ? defaults.integer(forKey: "tabSize") : 4
        if let savedTheme = defaults.string(forKey: "themeMode"),
           let mode = ThemeMode(rawValue: savedTheme) {
            themeMode = mode
        }
    }
}
