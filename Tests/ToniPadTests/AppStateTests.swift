import XCTest
@testable import ToniPad

@MainActor
final class AppStateTests: XCTestCase {

    var appState: AppState!

    override func setUp() {
        super.setUp()
        UserDefaults.standard.removeObject(forKey: "showLineNumbers")
        UserDefaults.standard.removeObject(forKey: "wordWrap")
        UserDefaults.standard.removeObject(forKey: "fontName")
        UserDefaults.standard.removeObject(forKey: "fontSize")
        UserDefaults.standard.removeObject(forKey: "tabSize")
        UserDefaults.standard.removeObject(forKey: "themeMode")
        UserDefaults.standard.removeObject(forKey: "hasLaunchedBefore")
        appState = AppState()
        appState.closeAllDocuments()
    }

    // MARK: - Document Management

    func testNewDocument() {
        appState.newDocument()
        XCTAssertEqual(appState.documents.count, 1)
        XCTAssertEqual(appState.documents.first?.fileName, "Untitled")
        XCTAssertEqual(appState.activeDocumentID, appState.documents.first?.id)
    }

    func testNewDocumentMultiple() {
        appState.newDocument()
        appState.newDocument()
        appState.newDocument()
        XCTAssertEqual(appState.documents.count, 3)
        XCTAssertEqual(appState.activeDocumentID, appState.documents.last?.id)
    }

    func testOpenDocument() {
        let tempDir = FileManager.default.temporaryDirectory
        let fileURL = tempDir.appendingPathComponent("test_open.txt")
        try! "hello world".write(to: fileURL, atomically: true, encoding: .utf8)

        let result = appState.openDocument(fileURL)
        XCTAssertTrue(result)
        XCTAssertEqual(appState.documents.count, 1)
        XCTAssertEqual(appState.documents.first?.content, "hello world")
        XCTAssertEqual(appState.documents.first?.fileName, "test_open.txt")

        try? FileManager.default.removeItem(at: fileURL)
    }

    func testOpenDuplicateDocument() {
        let tempDir = FileManager.default.temporaryDirectory
        let fileURL = tempDir.appendingPathComponent("test_dup.txt")
        try! "content".write(to: fileURL, atomically: true, encoding: .utf8)

        _ = appState.openDocument(fileURL)
        let result = appState.openDocument(fileURL)
        XCTAssertTrue(result)
        XCTAssertEqual(appState.documents.count, 1)

        try? FileManager.default.removeItem(at: fileURL)
    }

    func testOpenNonexistentFile() {
        let result = appState.openDocument(URL(fileURLWithPath: "/tmp/nonexistent_12345.txt"))
        XCTAssertFalse(result)
        XCTAssertEqual(appState.documents.count, 0)
    }

    func testCloseDocument() {
        appState.newDocument()
        let doc = appState.documents.first!
        appState.closeDocument(doc)
        XCTAssertEqual(appState.documents.count, 0)
        XCTAssertNil(appState.activeDocumentID)
    }

    func testCloseActiveDocument() {
        appState.newDocument()
        appState.newDocument()
        let active = appState.documents.last!
        appState.closeDocument(active)
        XCTAssertEqual(appState.documents.count, 1)
        XCTAssertEqual(appState.activeDocumentID, appState.documents.first?.id)
    }

    func testCloseAllDocuments() {
        appState.newDocument()
        appState.newDocument()
        appState.newDocument()
        appState.closeAllDocuments()
        XCTAssertEqual(appState.documents.count, 0)
        XCTAssertNil(appState.activeDocumentID)
    }

    func testActiveDocument() {
        appState.newDocument()
        let doc = appState.activeDocument
        XCTAssertNotNil(doc)
        XCTAssertEqual(doc?.id, appState.activeDocumentID)
    }

    func testActiveDocumentNil() {
        XCTAssertNil(appState.activeDocument)
    }

    // MARK: - Save

    func testSaveDocument() {
        appState.newDocument()
        let doc = appState.documents.first!
        let tempDir = FileManager.default.temporaryDirectory
        let fileURL = tempDir.appendingPathComponent("test_save.txt")
        doc.fileURL = fileURL
        doc.content = "test content"
        doc.isModified = true

        let result = appState.saveDocument(doc)
        XCTAssertTrue(result)
        XCTAssertFalse(doc.isModified)

        let saved = try? String(contentsOf: fileURL, encoding: .utf8)
        XCTAssertEqual(saved, "test content")

        try? FileManager.default.removeItem(at: fileURL)
    }

    func testSaveDocumentNoURL() {
        appState.newDocument()
        let doc = appState.documents.first!
        let result = appState.saveDocument(doc)
        XCTAssertFalse(result)
    }

    func testSaveDocumentAs() {
        appState.newDocument()
        let doc = appState.documents.first!
        let tempDir = FileManager.default.temporaryDirectory
        let fileURL = tempDir.appendingPathComponent("test_saveas.txt")
        doc.content = "new content"

        let result = appState.saveDocumentAs(doc, to: fileURL)
        XCTAssertTrue(result)
        XCTAssertEqual(doc.fileURL, fileURL)
        XCTAssertEqual(doc.fileName, "test_saveas.txt")
        XCTAssertFalse(doc.isModified)

        let saved = try? String(contentsOf: fileURL, encoding: .utf8)
        XCTAssertEqual(saved, "new content")

        try? FileManager.default.removeItem(at: fileURL)
    }

    // MARK: - Settings

    func testSaveAndLoadSettings() {
        appState.showLineNumbers = false
        appState.wordWrap = true
        appState.fontName = "Courier"
        appState.fontSize = 18
        appState.tabSize = 8
        appState.themeMode = .dark
        appState.saveSettings()

        let loaded = AppState()
        loaded.loadSettings()
        // Note: UserDefaults persists between tests, so values should match
        XCTAssertEqual(loaded.fontName, "Courier")
        XCTAssertEqual(loaded.fontSize, 18)
        XCTAssertEqual(loaded.tabSize, 8)
        XCTAssertEqual(loaded.themeMode, .dark)
    }

    // MARK: - Computed Properties

    func testLineCount() {
        XCTAssertEqual(appState.lineCount, 0)
        appState.newDocument()
        appState.documents.first?.content = "line1\nline2\nline3"
        XCTAssertEqual(appState.lineCount, 3)
    }

    func testCursorPosition() {
        XCTAssertEqual(appState.cursorPosition, "Ln 1, Col 1")
        appState.newDocument()
        appState.documents.first?.cursorLine = 5
        appState.documents.first?.cursorColumn = 10
        XCTAssertEqual(appState.cursorPosition, "Ln 5, Col 10")
    }

    func testActiveFont() {
        let font = appState.activeFont
        XCTAssertNotNil(font)
    }

    func testActiveNSFont() {
        let font = appState.activeNSFont
        XCTAssertNotNil(font)
        XCTAssertEqual(font.pointSize, 14)
    }
}
