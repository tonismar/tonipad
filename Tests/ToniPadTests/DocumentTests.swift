import XCTest
@testable import ToniPad

final class DocumentTests: XCTestCase {

    // MARK: - Initialization

    func testInitWithDefaults() {
        let doc = Document()
        XCTAssertEqual(doc.fileName, "Untitled")
        XCTAssertNil(doc.fileURL)
        XCTAssertEqual(doc.content, "")
        XCTAssertFalse(doc.isModified)
        XCTAssertEqual(doc.cursorLine, 1)
        XCTAssertEqual(doc.cursorColumn, 1)
        XCTAssertEqual(doc.scrollOffset, 0)
    }

    func testInitWithParameters() {
        let url = URL(fileURLWithPath: "/tmp/test.swift")
        let doc = Document(content: "let x = 1", fileName: "test.swift", fileURL: url)
        XCTAssertEqual(doc.content, "let x = 1")
        XCTAssertEqual(doc.fileName, "test.swift")
        XCTAssertEqual(doc.fileURL, url)
    }

    func testInitWithCustomID() {
        let id = UUID()
        let doc = Document(id: id)
        XCTAssertEqual(doc.id, id)
    }

    // MARK: - Properties

    func testIsUntitled() {
        let doc = Document()
        XCTAssertTrue(doc.isUntitled)

        let docWithFile = Document(fileURL: URL(fileURLWithPath: "/tmp/test.txt"))
        XCTAssertFalse(docWithFile.isUntitled)
    }

    func testDisplayName() {
        let doc = Document(fileName: "example.swift")
        XCTAssertEqual(doc.displayName, "example.swift")
    }

    func testTabTitleUnmodified() {
        let doc = Document(fileName: "test.txt")
        XCTAssertEqual(doc.tabTitle, "test.txt")
    }

    func testTabTitleModified() {
        let doc = Document(fileName: "test.txt")
        doc.isModified = true
        XCTAssertEqual(doc.tabTitle, "test.txt *")
    }

    // MARK: - Codable

    func testEncodeDecode() throws {
        let url = URL(fileURLWithPath: "/tmp/test.swift")
        let doc = Document(content: "print(\"hello\")", fileName: "test.swift", fileURL: url)
        doc.isModified = true
        doc.cursorLine = 5
        doc.cursorColumn = 12
        doc.scrollOffset = 100

        let encoder = JSONEncoder()
        let data = try encoder.encode(doc)

        let decoder = JSONDecoder()
        let decoded = try decoder.decode(Document.self, from: data)

        XCTAssertEqual(decoded.id, doc.id)
        XCTAssertEqual(decoded.content, "print(\"hello\")")
        XCTAssertEqual(decoded.fileName, "test.swift")
        XCTAssertEqual(decoded.fileURL, url)
        XCTAssertTrue(decoded.isModified)
        XCTAssertEqual(decoded.cursorLine, 5)
        XCTAssertEqual(decoded.cursorColumn, 12)
        XCTAssertEqual(decoded.scrollOffset, 100)
    }

    func testEncodeDecodeWithoutURL() throws {
        let doc = Document(content: "hello", fileName: "Untitled")
        let encoder = JSONEncoder()
        let data = try encoder.encode(doc)

        let decoder = JSONDecoder()
        let decoded = try decoder.decode(Document.self, from: data)

        XCTAssertNil(decoded.fileURL)
        XCTAssertEqual(decoded.content, "hello")
    }
}
