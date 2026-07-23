import XCTest
import AppKit
@testable import ToniPad

final class SyntaxHighlightingTests: XCTestCase {

    func testJSONHighlightingProducesColors() throws {
        let json = """
        {
            "name": "John",
            "age": 30,
            "active": true,
            "data": null,
            "escaped": "hello\\nworld"
        }
        """
        let font = NSFont.monospacedSystemFont(ofSize: 13, weight: .regular)
        let result = SyntaxHighlighter.highlight(json, font: font, fileType: .json)

        let ns = result.string as NSString
        var foundStringColor = false
        var foundVariableColor = false
        var foundNumberColor = false
        var foundKeywordColor = false
        var foundEscapeColor = false

        result.enumerateAttribute(.foregroundColor, in: NSRange(location: 0, length: ns.length)) { value, range, _ in
            guard let color = value as? NSColor else { return }
            let substring = ns.substring(with: range)

            if substring == "\"John\"" || substring == "\"data\"" || substring == "\"escaped\"" || substring == "\"hello\\nworld\"" {
                foundStringColor = true
            }
            if substring == "\"name\":" || substring == "\"age\":" || substring == "\"active\":" || substring == "\"data\":" {
                foundVariableColor = true
            }
            if substring == "30" {
                foundNumberColor = true
            }
            if substring == "true" || substring == "null" {
                foundKeywordColor = true
            }
            if substring == "\\n" {
                foundEscapeColor = true
            }
        }

        XCTAssertTrue(foundStringColor, "String values should have color attributes")
        XCTAssertTrue(foundVariableColor, "Property keys should have variable color")
        XCTAssertTrue(foundNumberColor, "Numbers should have color attributes")
        XCTAssertTrue(foundKeywordColor, "Keywords (true/false/null) should have color attributes")
        XCTAssertTrue(foundEscapeColor, "Escape sequences should have color attributes")
    }

    func testJSONKeysAndStringsAreDifferentColors() throws {
        let json = #"{"key": "value"}"#
        let font = NSFont.monospacedSystemFont(ofSize: 13, weight: .regular)
        let result = SyntaxHighlighter.highlight(json, font: font, fileType: .json)

        let ns = result.string as NSString
        var keyColor: NSColor?
        var valueColor: NSColor?

        result.enumerateAttribute(.foregroundColor, in: NSRange(location: 0, length: ns.length)) { value, range, _ in
            guard let color = value as? NSColor else { return }
            let substring = ns.substring(with: range)
            // Key pattern matches "key": including the colon
            if substring == "\"key\":" {
                keyColor = color
            }
            if substring == "\"value\"" {
                valueColor = color
            }
        }

        XCTAssertNotNil(keyColor, "Key should have a color")
        XCTAssertNotNil(valueColor, "Value should have a color")
        XCTAssertNotEqual(keyColor, valueColor, "Keys and string values should have different colors")
    }
}
