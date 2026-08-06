import XCTest
@testable import ToniPad

@MainActor
final class SessionManagerTests: XCTestCase {

    var appState: AppState!

    override func setUp() {
        super.setUp()
        appState = AppState()
        appState.closeAllDocuments()
        SessionManager.shared.clearSession()
    }

    override func tearDown() {
        SessionManager.shared.clearSession()
        super.tearDown()
    }

    // MARK: - Save & Load

    func testSaveAndLoadSession() {
        appState.newDocument()
        appState.documents.first?.content = "test content"
        appState.documents.first?.cursorLine = 3
        appState.documents.first?.cursorColumn = 5
        appState.showLineNumbers = false
        appState.wordWrap = true
        appState.fontName = "Courier"
        appState.fontSize = 18
        appState.tabSize = 8

        SessionManager.shared.saveSession(appState: appState)

        let loaded = AppState()
        loaded.closeAllDocuments()
        SessionManager.shared.loadSession(appState: loaded)

        XCTAssertEqual(loaded.documents.count, 1)
        XCTAssertEqual(loaded.documents.first?.content, "test content")
        XCTAssertEqual(loaded.documents.first?.cursorLine, 3)
        XCTAssertEqual(loaded.documents.first?.cursorColumn, 5)
        XCTAssertFalse(loaded.showLineNumbers)
        XCTAssertTrue(loaded.wordWrap)
        XCTAssertEqual(loaded.fontName, "Courier")
        XCTAssertEqual(loaded.fontSize, 18)
        XCTAssertEqual(loaded.tabSize, 8)
    }

    func testLoadSessionCreatesNewDocumentWhenEmpty() {
        SessionManager.shared.clearSession()
        let loaded = AppState()
        loaded.closeAllDocuments()
        SessionManager.shared.loadSession(appState: loaded)

        XCTAssertEqual(loaded.documents.count, 1)
        XCTAssertEqual(loaded.documents.first?.fileName, "Untitled")
    }

    func testSaveAndLoadMultipleDocuments() {
        appState.newDocument()
        appState.documents[0].content = "doc 1"
        appState.newDocument()
        appState.documents[1].content = "doc 2"
        appState.newDocument()
        appState.documents[2].content = "doc 3"

        let activeID = appState.documents[1].id
        appState.activeDocumentID = activeID

        SessionManager.shared.saveSession(appState: appState)

        let loaded = AppState()
        loaded.closeAllDocuments()
        SessionManager.shared.loadSession(appState: loaded)

        XCTAssertEqual(loaded.documents.count, 3)
        XCTAssertEqual(loaded.documents[0].content, "doc 1")
        XCTAssertEqual(loaded.documents[1].content, "doc 2")
        XCTAssertEqual(loaded.documents[2].content, "doc 3")
        XCTAssertEqual(loaded.activeDocumentID, activeID)
    }

    func testLoadSessionTwiceDoesNotDuplicateDocuments() {
        appState.newDocument()
        appState.documents.first?.content = "unique content"
        SessionManager.shared.saveSession(appState: appState)

        let loaded = AppState()
        loaded.closeAllDocuments()
        SessionManager.shared.loadSession(appState: loaded)
        SessionManager.shared.loadSession(appState: loaded)

        XCTAssertEqual(loaded.documents.count, 1)
        XCTAssertEqual(loaded.documents.first?.content, "unique content")
    }

    func testClearSession() {
        appState.newDocument()
        SessionManager.shared.saveSession(appState: appState)
        SessionManager.shared.clearSession()

        let loaded = AppState()
        loaded.closeAllDocuments()
        SessionManager.shared.loadSession(appState: loaded)

        XCTAssertEqual(loaded.documents.count, 1)
        XCTAssertEqual(loaded.documents.first?.fileName, "Untitled")
    }

    func testSaveAndLoadSessionWithFileURL() {
        appState.newDocument()
        let doc = appState.documents.first!
        let tempURL = URL(fileURLWithPath: "/tmp/session_test.txt")
        doc.fileURL = tempURL
        doc.fileName = "session_test.txt"

        SessionManager.shared.saveSession(appState: appState)

        let loaded = AppState()
        loaded.closeAllDocuments()
        SessionManager.shared.loadSession(appState: loaded)

        XCTAssertEqual(loaded.documents.count, 1)
        XCTAssertEqual(loaded.documents.first?.fileName, "session_test.txt")
    }
}
