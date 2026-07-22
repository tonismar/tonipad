import SwiftUI

enum FileColor {
    static func color(for fileName: String) -> Color {
        let ext = (fileName as NSString).pathExtension.lowercased()

        switch ext {
        case "swift":
            return Color(red: 0.96, green: 0.55, blue: 0.17)
        case "c", "h", "cpp", "hpp", "cc", "cxx", "m", "mm":
            return Color(red: 0.36, green: 0.54, blue: 0.66)
        case "html", "htm":
            return Color(red: 0.85, green: 0.33, blue: 0.15)
        case "css", "scss", "less":
            return Color(red: 0.20, green: 0.44, blue: 0.72)
        case "js", "jsx", "ts", "tsx":
            return Color(red: 0.82, green: 0.73, blue: 0.23)
        case "py":
            return Color(red: 0.20, green: 0.44, blue: 0.69)
        case "rb":
            return Color(red: 0.64, green: 0.12, blue: 0.17)
        case "php":
            return Color(red: 0.44, green: 0.45, blue: 0.66)
        case "sh", "bash", "zsh":
            return Color(red: 0.33, green: 0.60, blue: 0.30)
        case "json":
            return Color(red: 0.60, green: 0.35, blue: 0.65)
        case "xml", "yaml", "yml", "toml", "ini", "cfg":
            return Color(red: 0.50, green: 0.45, blue: 0.55)
        case "java":
            return Color(red: 0.72, green: 0.22, blue: 0.17)
        case "kt", "kts":
            return Color(red: 0.44, green: 0.29, blue: 0.64)
        case "rs":
            return Color(red: 0.72, green: 0.40, blue: 0.22)
        case "go":
            return Color(red: 0.00, green: 0.60, blue: 0.73)
        case "md", "markdown":
            return Color(red: 0.30, green: 0.30, blue: 0.35)
        case "txt", "text", "log":
            return Color(red: 0.55, green: 0.55, blue: 0.60)
        default:
            return Color(red: 0.50, green: 0.50, blue: 0.55)
        }
    }

    static func icon(for fileName: String) -> String {
        let ext = (fileName as NSString).pathExtension.lowercased()

        switch ext {
        case "swift":                   return "swift"
        case "c", "h", "cpp", "hpp":   return "c.fill"
        case "html", "htm":            return "globe"
        case "css", "scss":            return "paintbrush"
        case "js", "jsx", "ts", "tsx": return "chevron.left.forwardslash.chevron.right"
        case "py":                      return "pencil.and.outline"
        case "rb":                      return "diamond"
        case "sh", "bash":             return "terminal"
        case "json":                    return "curlybraces"
        case "xml", "yaml":            return "doc.plaintext"
        case "md":                      return "doc.richtext"
        case "txt", "text":            return "doc.plaintext"
        case "log":                     return "text.alignleft"
        default:                        return "doc"
        }
    }
}
