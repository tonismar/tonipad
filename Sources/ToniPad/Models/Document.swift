import Foundation
import SwiftUI

final class Document: Identifiable, ObservableObject {
    var id: UUID

    @Published var content: String
    @Published var fileName: String
    @Published var fileURL: URL?
    @Published var isModified: Bool
    @Published var cursorLine: Int
    @Published var cursorColumn: Int
    @Published var scrollOffset: CGFloat

    var isUntitled: Bool { fileURL == nil }

    init(content: String = "", fileName: String? = nil, fileURL: URL? = nil, id: UUID? = nil) {
        self.id = id ?? UUID()
        self.content = content
        self.fileName = fileName ?? "Untitled"
        self.fileURL = fileURL
        self.isModified = false
        self.cursorLine = 1
        self.cursorColumn = 1
        self.scrollOffset = 0
    }

    var displayName: String {
        fileName
    }

    var tabTitle: String {
        isModified ? "\(displayName) *" : displayName
    }
}

extension Document: Codable {
    enum CodingKeys: String, CodingKey {
        case id, content, fileName, fileURL, isModified, cursorLine, cursorColumn, scrollOffset
    }

    convenience init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let idString = try container.decode(String.self, forKey: .id)
        let content = try container.decode(String.self, forKey: .content)
        let fileName = try container.decode(String.self, forKey: .fileName)
        let urlString = try container.decodeIfPresent(String.self, forKey: .fileURL)
        let isModified = try container.decode(Bool.self, forKey: .isModified)
        let cursorLine = try container.decode(Int.self, forKey: .cursorLine)
        let cursorColumn = try container.decode(Int.self, forKey: .cursorColumn)
        let scrollOffset = try container.decode(CGFloat.self, forKey: .scrollOffset)

        let uuid = UUID(uuidString: idString) ?? UUID()
        let fileURL = urlString.flatMap { URL(fileURLWithPath: $0) }
        self.init(
            content: content,
            fileName: fileName,
            fileURL: fileURL,
            id: uuid
        )
        self.isModified = isModified
        self.cursorLine = cursorLine
        self.cursorColumn = cursorColumn
        self.scrollOffset = scrollOffset
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id.uuidString, forKey: .id)
        try container.encode(content, forKey: .content)
        try container.encode(fileName, forKey: .fileName)
        try container.encode(fileURL?.path, forKey: .fileURL)
        try container.encode(isModified, forKey: .isModified)
        try container.encode(cursorLine, forKey: .cursorLine)
        try container.encode(cursorColumn, forKey: .cursorColumn)
        try container.encode(scrollOffset, forKey: .scrollOffset)
    }
}
