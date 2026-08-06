import Foundation
import Combine

final class SessionManager {
    static let shared = SessionManager()

    private let sessionFileName = "session.json"
    private var saveTimer: Timer?
    private var cancellables = Set<AnyCancellable>()

    private var sessionDirectory: URL {
        let appSupport = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        let dir = appSupport.appendingPathComponent("ToniPad", isDirectory: true)
        if !FileManager.default.fileExists(atPath: dir.path) {
            try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        }
        return dir
    }

    private var sessionFile: URL {
        sessionDirectory.appendingPathComponent(sessionFileName)
    }

    private init() {}

    func startAutoSave(appState: AppState) {
        cancellables.removeAll()

        appState.$contentChanged
            .debounce(for: .seconds(2), scheduler: RunLoop.main)
            .sink { [weak self, weak appState] _ in
                guard let self, let appState else { return }
                self.saveSession(appState: appState)
            }
            .store(in: &cancellables)

        appState.$documents
            .debounce(for: .seconds(2), scheduler: RunLoop.main)
            .sink { [weak self, weak appState] _ in
                guard let self, let appState else { return }
                self.saveSession(appState: appState)
            }
            .store(in: &cancellables)

        appState.$showLineNumbers
            .debounce(for: .seconds(1), scheduler: RunLoop.main)
            .sink { [weak self, weak appState] _ in
                guard let self, let appState else { return }
                self.saveSession(appState: appState)
            }
            .store(in: &cancellables)

        appState.$wordWrap
            .debounce(for: .seconds(1), scheduler: RunLoop.main)
            .sink { [weak self, weak appState] _ in
                guard let self, let appState else { return }
                self.saveSession(appState: appState)
            }
            .store(in: &cancellables)

        appState.$fontName
            .debounce(for: .seconds(1), scheduler: RunLoop.main)
            .sink { [weak self, weak appState] _ in
                guard let self, let appState else { return }
                self.saveSession(appState: appState)
            }
            .store(in: &cancellables)

        appState.$fontSize
            .debounce(for: .seconds(1), scheduler: RunLoop.main)
            .sink { [weak self, weak appState] _ in
                guard let self, let appState else { return }
                self.saveSession(appState: appState)
            }
            .store(in: &cancellables)
    }

    func saveSession(appState: AppState) {
        let session = SessionData(
            documents: appState.documents.map { doc in
                DocumentData(
                    id: doc.id.uuidString,
                    fileName: doc.fileName,
                    fileURL: doc.fileURL?.path,
                    content: doc.content,
                    isModified: doc.isModified,
                    cursorLine: doc.cursorLine,
                    cursorColumn: doc.cursorColumn,
                    scrollOffset: doc.scrollOffset
                )
            },
            activeDocumentID: appState.activeDocumentID?.uuidString,
            showLineNumbers: appState.showLineNumbers,
            wordWrap: appState.wordWrap,
            fontName: appState.fontName,
            fontSize: appState.fontSize,
            tabSize: appState.tabSize
        )

        guard let data = try? JSONEncoder().encode(session) else { return }
        try? data.write(to: sessionFile, options: .atomic)
    }

    func loadSession(appState: AppState) {
        guard !appState.hasRestoredSession else { return }
        appState.hasRestoredSession = true

        guard let data = try? Data(contentsOf: sessionFile),
              let session = try? JSONDecoder().decode(SessionData.self, from: data),
              session.version == 1 else {
            appState.newDocument()
            return
        }

        appState.showLineNumbers = session.showLineNumbers
        appState.wordWrap = session.wordWrap
        appState.fontName = session.fontName
        appState.fontSize = session.fontSize
        appState.tabSize = session.tabSize

        for docData in session.documents {
            let uuid = UUID(uuidString: docData.id) ?? UUID()
            let doc = Document(
                content: docData.content,
                fileName: docData.fileName,
                fileURL: docData.fileURL.flatMap { URL(fileURLWithPath: $0) },
                id: uuid
            )
            doc.isModified = docData.isModified
            doc.cursorLine = docData.cursorLine
            doc.cursorColumn = docData.cursorColumn
            doc.scrollOffset = docData.scrollOffset
            appState.documents.append(doc)
        }

        if let activeID = session.activeDocumentID, let uuid = UUID(uuidString: activeID) {
            appState.activeDocumentID = uuid
        } else if let first = appState.documents.first {
            appState.activeDocumentID = first.id
        }

        if appState.documents.isEmpty {
            appState.newDocument()
        }
    }

    func clearSession() {
        try? FileManager.default.removeItem(at: sessionFile)
    }
}

struct SessionData: Codable {
    let version: Int
    let documents: [DocumentData]
    let activeDocumentID: String?
    let showLineNumbers: Bool
    let wordWrap: Bool
    let fontName: String
    let fontSize: CGFloat
    let tabSize: Int

    init(documents: [DocumentData], activeDocumentID: String?, showLineNumbers: Bool, wordWrap: Bool, fontName: String, fontSize: CGFloat, tabSize: Int) {
        self.version = 1
        self.documents = documents
        self.activeDocumentID = activeDocumentID
        self.showLineNumbers = showLineNumbers
        self.wordWrap = wordWrap
        self.fontName = fontName
        self.fontSize = fontSize
        self.tabSize = tabSize
    }
}

struct DocumentData: Codable {
    let id: String
    let fileName: String
    let fileURL: String?
    let content: String
    let isModified: Bool
    let cursorLine: Int
    let cursorColumn: Int
    let scrollOffset: CGFloat

    init(id: String, fileName: String, fileURL: String?, content: String = "", isModified: Bool = false, cursorLine: Int = 1, cursorColumn: Int = 1, scrollOffset: CGFloat = 0) {
        self.id = id
        self.fileName = fileName
        self.fileURL = fileURL
        self.content = content
        self.isModified = isModified
        self.cursorLine = cursorLine
        self.cursorColumn = cursorColumn
        self.scrollOffset = scrollOffset
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(String.self, forKey: .id)
        fileName = try container.decode(String.self, forKey: .fileName)
        fileURL = try container.decodeIfPresent(String.self, forKey: .fileURL)
        cursorLine = try container.decodeIfPresent(Int.self, forKey: .cursorLine) ?? 1
        cursorColumn = try container.decodeIfPresent(Int.self, forKey: .cursorColumn) ?? 1
        scrollOffset = try container.decodeIfPresent(CGFloat.self, forKey: .scrollOffset) ?? 0
        isModified = try container.decodeIfPresent(Bool.self, forKey: .isModified) ?? false
        if let content = try container.decodeIfPresent(String.self, forKey: .content) {
            self.content = content
        } else if let url = fileURL.flatMap({ URL(fileURLWithPath: $0) }),
                  let fileContent = try? String(contentsOf: url, encoding: .utf8) {
            content = fileContent
        } else {
            content = ""
        }
    }
}
