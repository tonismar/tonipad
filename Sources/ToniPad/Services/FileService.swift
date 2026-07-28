import Foundation
import AppKit
import UniformTypeIdentifiers

final class FileService {

    /// Resolves symlinks and standardizes a file URL before reading or writing.
    static func resolve(_ url: URL) -> URL {
        (try? url.resolvingSymlinksInPath()) ?? url.standardized
    }

    static func showOpenPanel() -> URL? {
        let panel = NSOpenPanel()
        panel.title = "Open File"
        panel.allowedContentTypes = [
            .text,
            .plainText,
            .sourceCode,
            .json,
            .xml,
            .html,
            .cSource,
            .objectiveCSource,
            .objectiveCPlusPlusSource,
            .shellScript,
        ]
        panel.allowsMultipleSelection = false
        panel.canChooseDirectories = false
        panel.canChooseFiles = true

        let result = panel.runModal()
        return result == .OK ? panel.url : nil
    }

    static func showSavePanel(suggestedName: String? = nil, fileType: FileType = .text) -> URL? {
        let panel = NSSavePanel()
        panel.title = "Save File"
        panel.allowedContentTypes = fileType.utTypes
        panel.nameFieldStringValue = suggestedName ?? fileType.defaultExtension
        panel.canCreateDirectories = true

        let result = panel.runModal()
        return result == .OK ? panel.url : nil
    }

    static func showTypedSavePanel(for document: Document) -> URL? {
        let panel = NSSavePanel()
        panel.title = "Save File"
        panel.canCreateDirectories = true

        let typePopUp = NSPopUpButton(frame: NSRect(x: 0, y: 0, width: 200, height: 25))
        for fileType in FileType.allCases {
            typePopUp.addItem(withTitle: fileType.name)
            typePopUp.lastItem?.representedObject = fileType
        }

        if let url = document.fileURL {
            let detectedType = FileType.from(url: url)
            for (index, item) in typePopUp.itemArray.enumerated() {
                if (item.representedObject as? FileType) == detectedType {
                    typePopUp.selectItem(at: index)
                    break
                }
            }
            panel.nameFieldStringValue = url.lastPathComponent
        } else {
            panel.nameFieldStringValue = "Untitled.txt"
        }

        let accessoryView = NSView(frame: NSRect(x: 0, y: 0, width: 250, height: 35))
        let label = NSTextField(labelWithString: "Format:")
        label.frame = NSRect(x: 0, y: 6, width: 50, height: 20)
        label.font = NSFont.systemFont(ofSize: 12)
        typePopUp.frame = NSRect(x: 55, y: 2, width: 190, height: 25)
        accessoryView.addSubview(label)
        accessoryView.addSubview(typePopUp)
        panel.accessoryView = accessoryView

        let result = panel.runModal()
        guard result == .OK, let url = panel.url else { return nil }

        let selectedType = typePopUp.selectedItem?.representedObject as? FileType ?? .text
        if url.pathExtension.isEmpty {
            return url.appendingPathExtension(selectedType.defaultExtension)
        }

        return url
    }

    static func saveDocument(_ document: Document, appState: AppState) -> Bool {
        if document.fileURL != nil {
            return appState.saveDocument(document)
        }

        guard let url = showTypedSavePanel(for: document) else { return false }
        return appState.saveDocumentAs(document, to: url)
    }

    static func saveDocumentAs(_ document: Document, appState: AppState) -> Bool {
        guard let url = showTypedSavePanel(for: document) else { return false }
        return appState.saveDocumentAs(document, to: url)
    }

    static func shouldCloseDocument(_ document: Document, appState: AppState) -> Bool {
        guard document.isModified else { return true }

        let alert = NSAlert()
        alert.messageText = "Do you want to save changes to \(document.displayName)?"
        alert.informativeText = "Your changes will be lost if you don't save them."
        alert.alertStyle = .warning
        alert.addButton(withTitle: "Save")
        alert.addButton(withTitle: "Cancel")
        alert.addButton(withTitle: "Don't Save")

        switch alert.runModal() {
        case .alertFirstButtonReturn:
            return saveDocument(document, appState: appState)
        case .alertThirdButtonReturn:
            return true
        default:
            return false
        }
    }

    static func closeDocument(_ document: Document, appState: AppState) {
        guard shouldCloseDocument(document, appState: appState) else { return }
        appState.closeDocument(document)
    }

    static func closeAllDocuments(appState: AppState) {
        for document in appState.documents {
            guard shouldCloseDocument(document, appState: appState) else { return }
            appState.closeDocument(document)
        }
    }

    static func readFile(at url: URL) -> String? {
        return try? String(contentsOf: resolve(url), encoding: .utf8)
    }

    static func writeFile(_ content: String, to url: URL) -> Bool {
        do {
            try content.write(to: resolve(url), atomically: true, encoding: .utf8)
            return true
        } catch {
            return false
        }
    }
}

enum FileType: CaseIterable {
    case text
    case swift
    case python
    case javascript
    case typescript
    case html
    case css
    case json
    case xml
    case c
    case cpp
    case java
    case ruby
    case php
    case shell
    case markdown
    case yaml
    case toml

    var name: String {
        switch self {
        case .text:       return "Plain Text"
        case .swift:      return "Swift"
        case .python:     return "Python"
        case .javascript: return "JavaScript"
        case .typescript: return "TypeScript"
        case .html:       return "HTML"
        case .css:        return "CSS"
        case .json:       return "JSON"
        case .xml:        return "XML"
        case .c:          return "C"
        case .cpp:        return "C++"
        case .java:       return "Java"
        case .ruby:       return "Ruby"
        case .php:        return "PHP"
        case .shell:      return "Shell Script"
        case .markdown:   return "Markdown"
        case .yaml:       return "YAML"
        case .toml:       return "TOML"
        }
    }

    var defaultExtension: String {
        switch self {
        case .text:       return "txt"
        case .swift:      return "swift"
        case .python:     return "py"
        case .javascript: return "js"
        case .typescript: return "ts"
        case .html:       return "html"
        case .css:        return "css"
        case .json:       return "json"
        case .xml:        return "xml"
        case .c:          return "c"
        case .cpp:        return "cpp"
        case .java:       return "java"
        case .ruby:       return "rb"
        case .php:        return "php"
        case .shell:      return "sh"
        case .markdown:   return "md"
        case .yaml:       return "yaml"
        case .toml:       return "toml"
        }
    }

    var utTypes: [UTType] {
        switch self {
        case .text:       return [.text, .plainText]
        case .swift:      return [UTType("public.swift-source") ?? .sourceCode]
        case .python:     return [UTType("public.python-script") ?? .text]
        case .javascript: return [.javaScript]
        case .typescript: return [UTType("public.javascript") ?? .text]
        case .html:       return [.html]
        case .css:        return [UTType("public.css") ?? .text]
        case .json:       return [.json]
        case .xml:        return [.xml]
        case .c:          return [.cSource]
        case .cpp:        return [.cPlusPlusSource]
        case .java:       return [UTType("public.java-source") ?? .text]
        case .ruby:       return [UTType("public.ruby-script") ?? .text]
        case .php:        return [UTType("public.php-script") ?? .text]
        case .shell:      return [.shellScript]
        case .markdown:   return [UTType("net.daringfireball.markdown") ?? .plainText]
        case .yaml:       return [UTType("public.yaml") ?? .text]
        case .toml:       return [UTType("public.toml") ?? .text]
        }
    }

    static func from(url: URL) -> FileType {
        let ext = url.pathExtension.lowercased()
        switch ext {
        case "swift":              return .swift
        case "py":                 return .python
        case "js", "jsx":          return .javascript
        case "ts", "tsx":          return .typescript
        case "html", "htm":        return .html
        case "css", "scss", "less": return .css
        case "json":               return .json
        case "xml":                return .xml
        case "c", "h":             return .c
        case "cpp", "hpp", "cc":   return .cpp
        case "java":               return .java
        case "rb":                 return .ruby
        case "php":                return .php
        case "sh", "bash", "zsh":  return .shell
        case "md", "markdown":     return .markdown
        case "yaml", "yml":        return .yaml
        case "toml":               return .toml
        default:                   return .text
        }
    }
}
