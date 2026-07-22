import XCTest
@testable import ToniPad

@MainActor
final class FileServiceTests: XCTestCase {

    var appState: AppState!

    override func setUp() {
        super.setUp()
        appState = AppState()
        appState.closeAllDocuments()
    }

    // MARK: - Read / Write

    func testReadFile() {
        let tempDir = FileManager.default.temporaryDirectory
        let fileURL = tempDir.appendingPathComponent("test_read.txt")
        try! "hello".write(to: fileURL, atomically: true, encoding: .utf8)

        let content = FileService.readFile(at: fileURL)
        XCTAssertEqual(content, "hello")

        try? FileManager.default.removeItem(at: fileURL)
    }

    func testReadNonexistentFile() {
        let content = FileService.readFile(at: URL(fileURLWithPath: "/tmp/nonexistent_read_12345.txt"))
        XCTAssertNil(content)
    }

    func testWriteFile() {
        let tempDir = FileManager.default.temporaryDirectory
        let fileURL = tempDir.appendingPathComponent("test_write.txt")

        let result = FileService.writeFile("test content", to: fileURL)
        XCTAssertTrue(result)

        let content = FileService.readFile(at: fileURL)
        XCTAssertEqual(content, "test content")

        try? FileManager.default.removeItem(at: fileURL)
    }

    // MARK: - Save Document

    func testSaveDocumentWithExistingURL() {
        appState.newDocument()
        let doc = appState.documents.first!
        let tempDir = FileManager.default.temporaryDirectory
        let fileURL = tempDir.appendingPathComponent("test_svc_save.txt")
        doc.fileURL = fileURL
        doc.content = "content"
        doc.isModified = true

        let result = FileService.saveDocument(doc, appState: appState)
        XCTAssertTrue(result)
        XCTAssertFalse(doc.isModified)

        try? FileManager.default.removeItem(at: fileURL)
    }

    // MARK: - FileType Detection

    func testFileTypeFromURL() {
        XCTAssertEqual(FileType.from(url: URL(fileURLWithPath: "/tmp/a.swift")), .swift)
        XCTAssertEqual(FileType.from(url: URL(fileURLWithPath: "/tmp/b.py")), .python)
        XCTAssertEqual(FileType.from(url: URL(fileURLWithPath: "/tmp/c.js")), .javascript)
        XCTAssertEqual(FileType.from(url: URL(fileURLWithPath: "/tmp/d.txt")), .text)
    }

    func testFileTypeDefaultExtension() {
        for type in FileType.allCases {
            XCTAssertFalse(type.defaultExtension.isEmpty, "\(type) has empty extension")
        }
    }

    func testFileTypeNames() {
        for type in FileType.allCases {
            XCTAssertFalse(type.name.isEmpty, "\(type) has empty name")
        }
    }

    func testFileTypeUTTypes() {
        for type in FileType.allCases {
            XCTAssertFalse(type.utTypes.isEmpty, "\(type) has empty utTypes")
        }
    }
}
