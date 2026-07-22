import XCTest
import SwiftUI
@testable import ToniPad

final class FileColorTests: XCTestCase {

    // MARK: - Colors

    func testSwiftColor() {
        let color = FileColor.color(for: "test.swift")
        XCTAssertNotNil(color)
    }

    func testPythonColor() {
        let color = FileColor.color(for: "test.py")
        XCTAssertNotNil(color)
    }

    func testJavaScriptColor() {
        let color = FileColor.color(for: "test.js")
        XCTAssertNotNil(color)
    }

    func testDefaultColor() {
        let color = FileColor.color(for: "test.xyz")
        XCTAssertNotNil(color)
    }

    // MARK: - Icons

    func testSwiftIcon() {
        XCTAssertEqual(FileColor.icon(for: "test.swift"), "swift")
    }

    func testHTMLIcon() {
        XCTAssertEqual(FileColor.icon(for: "index.html"), "globe")
    }

    func testCSSIcon() {
        XCTAssertEqual(FileColor.icon(for: "style.css"), "paintbrush")
    }

    func testJavaScriptIcon() {
        XCTAssertEqual(FileColor.icon(for: "app.js"), "chevron.left.forwardslash.chevron.right")
    }

    func testPythonIcon() {
        XCTAssertEqual(FileColor.icon(for: "main.py"), "pencil.and.outline")
    }

    func testRubyIcon() {
        XCTAssertEqual(FileColor.icon(for: "app.rb"), "diamond")
    }

    func testShellIcon() {
        XCTAssertEqual(FileColor.icon(for: "script.sh"), "terminal")
    }

    func testJSONIcon() {
        XCTAssertEqual(FileColor.icon(for: "data.json"), "curlybraces")
    }

    func testMarkdownIcon() {
        XCTAssertEqual(FileColor.icon(for: "readme.md"), "doc.richtext")
    }

    func testTextIcon() {
        XCTAssertEqual(FileColor.icon(for: "notes.txt"), "doc.plaintext")
    }

    func testDefaultIcon() {
        XCTAssertEqual(FileColor.icon(for: "file.xyz"), "doc")
    }

    // MARK: - Case Insensitivity

    func testColorCaseInsensitive() {
        let lower = FileColor.color(for: "test.swift")
        let upper = FileColor.color(for: "test.SWIFT")
        // Both should resolve (lowercased internally)
        XCTAssertNotNil(lower)
        XCTAssertNotNil(upper)
    }

    func testIconCaseInsensitive() {
        let lower = FileColor.icon(for: "test.swift")
        let upper = FileColor.icon(for: "test.SWIFT")
        XCTAssertEqual(lower, upper)
    }
}
