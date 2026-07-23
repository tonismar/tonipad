import AppKit

struct SyntaxHighlighter {

    // MARK: - VS Code Dark+ Palette

    private static let comment     = #colorLiteral(red: 0.415686, green: 0.603922, blue: 0.333333, alpha: 1) // #6A9955
    private static let string      = #colorLiteral(red: 0.807843, green: 0.568627, blue: 0.470588, alpha: 1) // #ce9178
    private static let number      = #colorLiteral(red: 0.709804, green: 0.807843, blue: 0.658824, alpha: 1) // #b5cea8
    private static let keyword     = #colorLiteral(red: 0.337255, green: 0.611765, blue: 0.839216, alpha: 1) // #569cd6
    private static let control     = #colorLiteral(red: 0.772549, green: 0.525490, blue: 0.752941, alpha: 1) // #C586C0
    private static let function    = #colorLiteral(red: 0.862745, green: 0.862745, blue: 0.666667, alpha: 1) // #DCDCAA
    private static let type        = #colorLiteral(red: 0.305882, green: 0.788235, blue: 0.690196, alpha: 1) // #4EC9B0
    private static let variable    = #colorLiteral(red: 0.611765, green: 0.807843, blue: 0.996078, alpha: 1) // #9CDCFE
    private static let constant    = #colorLiteral(red: 0.309804, green: 0.756863, blue: 1.000000, alpha: 1) // #4FC1FF
    private static let tagBracket  = #colorLiteral(red: 0.502,    green: 0.502,    blue: 0.502,    alpha: 1) // #808080
    private static let cssTag      = #colorLiteral(red: 0.843137, green: 0.729412, blue: 0.490196, alpha: 1) // #d7ba7d
    private static let regex       = #colorLiteral(red: 0.819608, green: 0.411765, blue: 0.411765, alpha: 1) // #d16969
    private static let invalid     = #colorLiteral(red: 0.956863, green: 0.278431, blue: 0.278431, alpha: 1) // #f44747
    private static let listMarker  = #colorLiteral(red: 0.403922, green: 0.588235, blue: 0.901961, alpha: 1) // #6796e6
    private static let escape      = #colorLiteral(red: 0.843137, green: 0.729412, blue: 0.490196, alpha: 1) // #d7ba7d
    private static let heading     = #colorLiteral(red: 0.337255, green: 0.611765, blue: 0.839216, alpha: 1) // #569cd6

    // MARK: - Main Entry

    static func highlight(_ text: String, font: NSFont, fileType: FileType) -> NSAttributedString {
        let result = NSMutableAttributedString(string: text)
        let fullRange = NSRange(location: 0, length: (text as NSString).length)

        result.addAttribute(.font, value: font, range: fullRange)
        result.addAttribute(.foregroundColor, value: NSColor.labelColor, range: fullRange)

        guard !text.isEmpty else { return result }

        let nsText = text as NSString

        switch fileType {
        case .json:           highlightJSON(nsText, in: result)
        case .yaml:           highlightYAML(nsText, in: result)
        case .markdown:       highlightMarkdown(nsText, in: result, baseFont: font)
        case .php:            highlightPHP(nsText, in: result)
        case .javascript,
             .typescript:     highlightJavaScript(nsText, in: result)
        case .css:            highlightCSS(nsText, in: result)
        case .html:           highlightHTML(nsText, in: result)
        default:              break
        }

        return result
    }

    // MARK: - JSON

    private static func highlightJSON(_ nsText: NSString, in result: NSMutableAttributedString) {
        applyPatterns([
            // String values (apply first so keys can override)
            (rx(#""(?:[^"\\]|\\.)*""#),               string),
            // Property keys (overrides the string part of keys)
            (rx(#""(?:[^"\\]|\\.)*"\s*:"#),           variable),
            // Numbers
            (rx(#"\b-?\d+(?:\.\d+)?(?:[eE][+-]?\d+)?\b"#), number),
            // Language constants
            (rx(#"\b(true|false|null)\b"#),           keyword),
            // Escape sequences
            (rx(#"\\(?:["\\/bfnrt]|u[0-9a-fA-F]{4})"#), escape),
        ], in: nsText, result: result)
    }

    // MARK: - YAML

    private static func highlightYAML(_ nsText: NSString, in result: NSMutableAttributedString) {
        applyPatterns([
            // Comments
            (rx(#"#.*$"#, .anchorsMatchLines),          comment),
            // Keys (mapping keys before colon)
            (rx(#"^\s*[-\w./]+\s*(?=:)"#, .anchorsMatchLines), variable),
            // Double-quoted strings
            (rx(#""(?:[^"\\]|\\.)*""#),                 string),
            // Single-quoted strings
            (rx(#"'(?:[^'\\]|\\.)*'"#),                 string),
            // Unquoted string values (words after colon or list dash)
            (rx(#"\b-?\d+(?:\.\d+)?\b"#),               number),
            // Booleans and null
            (rx(#"\b(true|false|yes|no|on|off|null)\b"#), keyword),
            // Escape sequences
            (rx(#"\\(?:["\\0abfnrtv]|x[0-9a-fA-F]{2}|u[0-9a-fA-F]{4})"#), escape),
        ], in: nsText, result: result)
    }

    // MARK: - Markdown

    private static func highlightMarkdown(_ nsText: NSString, in result: NSMutableAttributedString, baseFont: NSFont) {
        // Apply bold and italic traits
        let boldFont = NSFont(descriptor: baseFont.fontDescriptor.withSymbolicTraits(.bold), size: baseFont.pointSize) ?? baseFont
        let italicFont = NSFont(descriptor: baseFont.fontDescriptor.withSymbolicTraits(.italic), size: baseFont.pointSize) ?? baseFont

        // Headings (# ...)
        applyPatterns([
            (rx(#"^#{1,6}\s+.*$"#, .anchorsMatchLines), heading),
            // Setex headings (=== / ---)
            (rx(#"^(?:===+|---+)$"#, .anchorsMatchLines), heading),
        ], in: nsText, result: result)

        // Apply bold + color to **...** and __...__
        rx(#"\*\*[^*]+\*\*"#).enumerateMatches(in: nsText as String, range: NSRange(location: 0, length: nsText.length)) { match, _, _ in
            guard let range = match?.range else { return }
            result.addAttribute(.foregroundColor, value: keyword, range: range)
            result.addAttribute(.font, value: boldFont, range: range)
        }
        rx(#"(?<!\*|_)__[^_]+__(?!_)"#).enumerateMatches(in: nsText as String, range: NSRange(location: 0, length: nsText.length)) { match, _, _ in
            guard let range = match?.range else { return }
            result.addAttribute(.foregroundColor, value: keyword, range: range)
            result.addAttribute(.font, value: boldFont, range: range)
        }

        // Apply italic + color to *...* and _..._
        rx(#"(?<!\*)\*[^*\n]+\*(?!\*)"#).enumerateMatches(in: nsText as String, range: NSRange(location: 0, length: nsText.length)) { match, _, _ in
            guard let range = match?.range else { return }
            result.addAttribute(.foregroundColor, value: control, range: range)
            result.addAttribute(.font, value: italicFont, range: range)
        }
        rx(#"(?<!_)_[^_\n]+_(?!_)"#).enumerateMatches(in: nsText as String, range: NSRange(location: 0, length: nsText.length)) { match, _, _ in
            guard let range = match?.range else { return }
            result.addAttribute(.foregroundColor, value: control, range: range)
            result.addAttribute(.font, value: italicFont, range: range)
        }

        applyPatterns([
            // Inline code (`code`)
            (rx(#"`[^`]+`"#),                                          string),
            // Fenced code blocks (```lang ... ```)
            (rx(#"```[\s\S]*?```"#),                                   string),
            // Indented code (4+ spaces at line start)
            (rx(#"(?:^(?: {4,}|\t+).*\n?)+"#, .anchorsMatchLines),     string),
            // Links [text](url) and Images ![alt](url)
            (rx(#"\[([^\]]+)\]\([^)]+\)"#),                            keyword),
            (rx(#"!\[([^\]]*)\]\([^)]+\)"#),                           keyword),
            // Blockquotes
            (rx(#"^>\s.*$"#, .anchorsMatchLines),                       comment),
            // List markers (-, *, +, 1.)
            (rx(#"^[\s]*[-*+]\s"#, .anchorsMatchLines),                 listMarker),
            (rx(#"^\s*\d+\.\s"#, .anchorsMatchLines),                   listMarker),
            // Strikethrough
            (rx(#"~~[^~]+~~"#),                                         comment),
            // Horizontal rules
            (rx(#"^[-*_]{3,}\s*$"#, .anchorsMatchLines),                comment),
            // Link references [label]: url
            (rx(#"^\[.+\]:\s+\S+"#, .anchorsMatchLines),                comment),
        ], in: nsText, result: result)
    }

    // MARK: - PHP

    private static func highlightPHP(_ nsText: NSString, in result: NSMutableAttributedString) {
        applyPatterns([
            (rx(#"<\?(?:php|=)?|\?>"#),                                keyword),
            (rx(#"\$[a-zA-Z_]\w*"#),                                   variable),
            (rx(#"\b(if|else|elseif|foreach|for|while|switch|case|break|continue|return|throw|try|catch|finally|die|exit|yield)\b"#), control),
            (rx(#"\b(function|class|new|use|namespace|require|include|require_once|include_once|define|defined|array|public|private|protected|static|const|var|instanceof|interface|trait|extends|implements|abstract|final|readonly|enum|match|fn|clone|global)\b"#), keyword),
            (rx(#"\b(and|or|xor)\b"#),                                  control),
            (rx(#"\b(true|false|null|__CLASS__|__METHOD__|__FUNCTION__|__FILE__|__LINE__|__DIR__|__NAMESPACE__)\b"#), keyword),
            (rx(#""(?:[^"\\]|\\.)*""#),                                 string),
            (rx(#"'(?:[^'\\]|\\.)*'"#),                                 string),
            (rx(#"\b-?\d+(?:\.\d+)?(?:[eE][+-]?\d+)?\b"#),             number),
            (rx(#"//.*$"#, .anchorsMatchLines),                         comment),
            (rx(#"#.*$"#, .anchorsMatchLines),                          comment),
            (rx(#"/\*[\s\S]*?\*/"#),                                    comment),
            (rx(#"@\w+"#),                                              keyword),
            (rx(#"\\(?:[\\nrt$]|x[0-9a-fA-F]{2}|u\{[0-9a-fA-F]+\})"#), escape),
        ], in: nsText, result: result)
    }

    // MARK: - JavaScript / TypeScript

    private static func highlightJavaScript(_ nsText: NSString, in result: NSMutableAttributedString) {
        applyPatterns([
            // Control flow
            (rx(#"\b(if|else|for|while|do|switch|case|break|continue|return|throw|try|catch|finally|yield)\b"#), control),
            // Declaration / storage keywords
            (rx(#"\b(const|let|var|function|class|import|export|from|default|extends|async|await|of|in|as|type)\b"#), keyword),
            // Operator-like keywords
            (rx(#"\b(new|typeof|instanceof|void|delete)\b"#),           keyword),
            // Language constants
            (rx(#"\b(true|false|null|undefined|NaN|Infinity)\b"#),       keyword),
            // Language built-ins (this, super)
            (rx(#"\b(this|super)\b"#),                                   keyword),
            // Double-quoted strings
            (rx(#""(?:[^"\\]|\\.)*""#),                                 string),
            // Single-quoted strings
            (rx(#"'(?:[^'\\]|\\.)*'"#),                                 string),
            // Template literals
            (rx(#"`(?:[^`\\$]|\\.|\$\{(?:[^}]*\})?)*`"#),              string),
            // Template expressions (${ ... })
            (rx(#"\$\{"#),                                              keyword),
            (rx(#"\}"#),                                                 keyword),
            // Numbers
            (rx(#"\b-?(?:0[xX][0-9a-fA-F]+|0[bB][01]+|0[oO][0-7]+|\d+(?:\.\d+)?(?:[eE][+-]?\d+)?)\b"#), number),
            // Comments
            (rx(#"//.*$"#, .anchorsMatchLines),                         comment),
            (rx(#"/\*[\s\S]*?\*/"#),                                    comment),
            // Regex literals
            (rx(#"(?<!\w)/(?:[^/\\\n]|\\.)+/[gimsuy]*"#),              regex),
            // Escape sequences
            (rx(#"\\(?:["\\bfnrtv]|x[0-9a-fA-F]{2}|u[0-9a-fA-F]{4}|u\{[0-9a-fA-F]+\})"#), escape),
            // Decorators
            (rx(#"@[a-zA-Z_]\w*"#),                                     function),
            // Arrow function
            (rx(#"=>"#),                                                 keyword),
        ], in: nsText, result: result)
    }

    // MARK: - CSS

    private static func highlightCSS(_ nsText: NSString, in result: NSMutableAttributedString) {
        applyPatterns([
            // @-rules (keyword.control.at-rule)
            (rx(#"@\w[\w-]*\b"#),                                        control),
            // Property names
            (rx(#"[-\w]+\s*(?=:)"#),                                     variable),
            // Hex colors
            (rx(#"#[0-9a-fA-F]{3,8}\b"#),                                string),
            // Numbers with units
            (rx(#"\b-?\d+(?:\.\d+)?(?:px|em|rem|vh|vw|vmin|vmax|%|s|ms|deg|pt|cm|mm|in|ex|ch|fr|q|turn|rad|grad)\b"#), number),
            // Unitless numbers
            (rx(#"\b-?\d+(?:\.\d+)?(?!\.)\b"#),                          number),
            // Double-quoted strings
            (rx(#""(?:[^"\\]|\\.)*""#),                                  string),
            // Single-quoted strings
            (rx(#"'(?:[^'\\]|\\.)*'"#),                                  string),
            // Comments
            (rx(#"/\*[\s\S]*?\*/"#),                                      comment),
            // Important, url, rgb, rgba, hsl, hsla
            (rx(#"\b(!important|url|rgb|rgba|hsl|hsla|hwb)\b"#),         keyword),
            // Pseudo-classes and elements
            (rx(#"::?[\w-]+(?=\()"#),                                     cssTag),
            (rx(#"::?[\w-]+\b"#),                                         cssTag),
            // Tag selectors (HTML elements)
            (rx(#"(?<![.\w#@-])(?:html|body|div|span|p|a|img|ul|ol|li|h[1-6]|header|footer|nav|main|section|article|aside|table|tr|td|th|form|input|button|select|textarea|label|head|meta|link|script|style|title|blockquote|pre|code|em|strong|i|b|u|s|small|br|hr|dl|dt|dd|figure|figcaption|video|audio|canvas|section|article|nav|aside|header|footer|main|details|summary|dialog|data|time|mark|ruby|rt|rp|bdi|bdo|wbr|ins|del|picture|source|track|map|area|object|param|embed|iframe)\b"#), cssTag),
            // Class selectors
            (rx(#"\.[a-zA-Z_][\w-]*"#),                                   cssTag),
            // ID selectors
            (rx(#"#[a-zA-Z_][\w-]*(?=\s|\.|#|\[|:|\s*\{)"#),            cssTag),
            // Attribute selectors
            (rx(#"\[[\w-]+(?:[~|^$*]?=?"(?:[^"\\]|\\.)*")?\]"#),        cssTag),
            // !important
            (rx(#"!important\b"#),                                         control),
        ], in: nsText, result: result)
    }

    // MARK: - HTML

    private static func highlightHTML(_ nsText: NSString, in result: NSMutableAttributedString) {
        applyPatterns([
            // Tag brackets/punctuation
            (rx(#"<[/!?]?"#),                                      tagBracket),
            (rx(#">"#),                                            tagBracket),
            // Tag names after <
            (rx(#"(?<=<[/!?]?)[\w-]+(?=[\s/>])"#),                keyword),
            // Closing tag names after </
            (rx(#"(?<=</)[\w-]+(?=[\s>])"#),                      keyword),
            // Attribute names
            (rx(#"\b[\w-]+(?=\s*=)"#),                             variable),
            // Double-quoted attribute values
            (rx(#""(?:[^"\\]|\\.)*""#),                             string),
            // Single-quoted attribute values
            (rx(#"'(?:[^'\\]|\\.)*'"#),                             string),
            // Unquoted attribute values
            (rx(#"=\K[\w./-]+(?=[\s>])"#),                         string),
            // HTML comments
            (rx(#"<!--[\s\S]*?-->"#),                               comment),
            // Doctype
            (rx(#"<!DOCTYPE[^>]*>"#, .caseInsensitive),           comment),
            // HTML entities
            (rx(#"&(?:#[xX][0-9a-fA-F]+|#\d+|[a-zA-Z]\w*);"#),   keyword),
            // JavaScript event handlers (onclick, onload, etc.)
            (rx(#"\bon\w+\s*="#, .caseInsensitive),                control),
        ], in: nsText, result: result)
    }

    // MARK: - Helpers

    private static func rx(_ pattern: String, _ options: NSRegularExpression.Options = []) -> NSRegularExpression {
        try! NSRegularExpression(pattern: pattern, options: options)
    }

    private static func applyPatterns(_ patterns: [(regex: NSRegularExpression, color: NSColor)], in nsText: NSString, result: NSMutableAttributedString) {
        for (regex, color) in patterns {
            regex.enumerateMatches(in: nsText as String, range: NSRange(location: 0, length: nsText.length)) { match, _, _ in
                guard let range = match?.range else { return }
                result.addAttribute(.foregroundColor, value: color, range: range)
            }
        }
    }
}
