import XCTest
@testable import ToniPad

final class FileTypeTests: XCTestCase {

    // MARK: - from(url:)

    func testFromURLSwift() {
        XCTAssertEqual(FileType.from(url: URL(fileURLWithPath: "/tmp/test.swift")), .swift)
    }

    func testFromURLPython() {
        XCTAssertEqual(FileType.from(url: URL(fileURLWithPath: "/tmp/test.py")), .python)
    }

    func testFromURLJavaScript() {
        XCTAssertEqual(FileType.from(url: URL(fileURLWithPath: "/tmp/test.js")), .javascript)
        XCTAssertEqual(FileType.from(url: URL(fileURLWithPath: "/tmp/test.jsx")), .javascript)
    }

    func testFromURLTypeScript() {
        XCTAssertEqual(FileType.from(url: URL(fileURLWithPath: "/tmp/test.ts")), .typescript)
        XCTAssertEqual(FileType.from(url: URL(fileURLWithPath: "/tmp/test.tsx")), .typescript)
    }

    func testFromURLHTML() {
        XCTAssertEqual(FileType.from(url: URL(fileURLWithPath: "/tmp/test.html")), .html)
        XCTAssertEqual(FileType.from(url: URL(fileURLWithPath: "/tmp/test.htm")), .html)
    }

    func testFromURLCSS() {
        XCTAssertEqual(FileType.from(url: URL(fileURLWithPath: "/tmp/test.css")), .css)
        XCTAssertEqual(FileType.from(url: URL(fileURLWithPath: "/tmp/test.scss")), .css)
        XCTAssertEqual(FileType.from(url: URL(fileURLWithPath: "/tmp/test.less")), .css)
    }

    func testFromURLJSON() {
        XCTAssertEqual(FileType.from(url: URL(fileURLWithPath: "/tmp/test.json")), .json)
    }

    func testFromURLXML() {
        XCTAssertEqual(FileType.from(url: URL(fileURLWithPath: "/tmp/test.xml")), .xml)
    }

    func testFromURLC() {
        XCTAssertEqual(FileType.from(url: URL(fileURLWithPath: "/tmp/test.c")), .c)
        XCTAssertEqual(FileType.from(url: URL(fileURLWithPath: "/tmp/test.h")), .c)
    }

    func testFromURLCpp() {
        XCTAssertEqual(FileType.from(url: URL(fileURLWithPath: "/tmp/test.cpp")), .cpp)
        XCTAssertEqual(FileType.from(url: URL(fileURLWithPath: "/tmp/test.hpp")), .cpp)
        XCTAssertEqual(FileType.from(url: URL(fileURLWithPath: "/tmp/test.cc")), .cpp)
    }

    func testFromURLJava() {
        XCTAssertEqual(FileType.from(url: URL(fileURLWithPath: "/tmp/test.java")), .java)
    }

    func testFromURLRuby() {
        XCTAssertEqual(FileType.from(url: URL(fileURLWithPath: "/tmp/test.rb")), .ruby)
    }

    func testFromURLPHP() {
        XCTAssertEqual(FileType.from(url: URL(fileURLWithPath: "/tmp/test.php")), .php)
    }

    func testFromURLShell() {
        XCTAssertEqual(FileType.from(url: URL(fileURLWithPath: "/tmp/test.sh")), .shell)
        XCTAssertEqual(FileType.from(url: URL(fileURLWithPath: "/tmp/test.bash")), .shell)
        XCTAssertEqual(FileType.from(url: URL(fileURLWithPath: "/tmp/test.zsh")), .shell)
    }

    func testFromURLMarkdown() {
        XCTAssertEqual(FileType.from(url: URL(fileURLWithPath: "/tmp/test.md")), .markdown)
        XCTAssertEqual(FileType.from(url: URL(fileURLWithPath: "/tmp/test.markdown")), .markdown)
    }

    func testFromURLYAML() {
        XCTAssertEqual(FileType.from(url: URL(fileURLWithPath: "/tmp/test.yaml")), .yaml)
        XCTAssertEqual(FileType.from(url: URL(fileURLWithPath: "/tmp/test.yml")), .yaml)
    }

    func testFromURLToml() {
        XCTAssertEqual(FileType.from(url: URL(fileURLWithPath: "/tmp/test.toml")), .toml)
    }

    func testFromURLUnknown() {
        XCTAssertEqual(FileType.from(url: URL(fileURLWithPath: "/tmp/test.xyz")), .text)
        XCTAssertEqual(FileType.from(url: URL(fileURLWithPath: "/tmp/test")), .text)
    }

    // MARK: - Properties

    func testNames() {
        XCTAssertEqual(FileType.swift.name, "Swift")
        XCTAssertEqual(FileType.python.name, "Python")
        XCTAssertEqual(FileType.text.name, "Plain Text")
        XCTAssertEqual(FileType.markdown.name, "Markdown")
    }

    func testDefaultExtensions() {
        XCTAssertEqual(FileType.swift.defaultExtension, "swift")
        XCTAssertEqual(FileType.python.defaultExtension, "py")
        XCTAssertEqual(FileType.javascript.defaultExtension, "js")
        XCTAssertEqual(FileType.text.defaultExtension, "txt")
        XCTAssertEqual(FileType.shell.defaultExtension, "sh")
    }

    func testAllCasesCount() {
        XCTAssertEqual(FileType.allCases.count, 18)
    }
}
