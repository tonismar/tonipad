# ToniPad

A simple, native macOS text editor built with SwiftUI.

[![macOS](https://img.shields.io/badge/macOS-13%2B-blue?style=flat&logo=apple)](https://www.apple.com/macos/)
[![Swift](https://img.shields.io/badge/Swift-5.9-orange?style=flat&logo=swift&logoColor=white)](https://www.swift.org)
[![License](https://img.shields.io/badge/License-MIT-green?style=flat)](LICENSE)

---

## Features

- **Multi-Tab Editing** -- open, create, switch, and close multiple documents simultaneously
- **Find & Replace** -- forward/backward search with match count, case-sensitive matching, and regex support
- **Go to Line** -- jump to any line number instantly
- **Line Numbers** -- toggleable line number gutter
- **Word Wrap** -- toggleable word wrapping
- **Configurable Tab Size** -- 2, 4, or 8 spaces
- **Font Picker** -- choose any font and size via the native macOS font panel
- **Syntax Highlighting** -- VS Code Dark+ colorscheme for JSON, YAML, Markdown (bold/italic), PHP, JavaScript/TypeScript (template literals, regex), CSS, and HTML files
- **Dark/Light Theme** -- switch between system, light, and dark themes via the View menu
- **Session Persistence** -- auto-saves and restores your full session (open documents, cursor positions, scroll offsets, and settings) across launches
- **Save / Save As / Close** -- standard file operations with unsaved-changes confirmation
- **Status Bar** -- displays cursor position, line count, character count, file path, and encoding
- **Welcome Screen** -- shown when no documents are open
- **Context Menus** -- right-click tabs for Save, Save As, Close, and Close All
- **Full Menu Bar Integration** -- all features accessible from the macOS menu bar

---

## Architecture

The app follows a **centralized-state / MVVM-inspired** pattern:

| Layer | Description |
|---|---|
| **App Entry** | `ToniPadApp.swift` -- SwiftUI `@main` App struct, configures menu bar commands |
| **State** | `AppState.swift` -- single `ObservableObject` acting as the central application state |
| **Model** | `Document.swift` -- represents a single open document (content, URL, cursor, scroll) |
| **Views** | `MainView`, `EditorView`, `TabBarView`, `FindReplaceView`, `StatusBarView`, `LineNumbersView` |
| **Services** | `FileService`, `SessionManager`, `FontManager`, `SyntaxHighlighter`, `FileColors` -- file I/O, session persistence, font panel, syntax highlighting, file-type colors |
| **Extensions** | `ViewExtensions.swift` -- helpers and modifiers |

### Project Structure

```
Sources/ToniPad/
├── ToniPadApp.swift              # App entry point
├── Models/
│   ├── AppState.swift            # Central application state
│   └── Document.swift            # Document model
├── Views/
│   ├── MainView.swift            # Root layout
│   ├── EditorView.swift          # Editor area
│   ├── TextEditorRepresentable.swift  # NSTextView bridged to SwiftUI
│   ├── TabBarView.swift          # Tab bar
│   ├── FindReplaceView.swift     # Find/replace bar
│   ├── StatusBarView.swift       # Status bar
│   └── LineNumbersView.swift     # Line number gutter
├── Services/
│   ├── FileService.swift         # File open/save/close
│   ├── SessionManager.swift      # Session persistence
│   ├── FontManager.swift         # Font panel integration
│   ├── SyntaxHighlighter.swift   # Language tokenization & coloring
│   └── FileColors.swift          # File-type colors/icons
└── Extensions/
    └── ViewExtensions.swift      # View modifiers
```

---

## Language & Frameworks

| Component | Technology |
|---|---|
| **Language** | Swift 5.9+ |
| **UI** | SwiftUI + AppKit (NSTextView via NSViewRepresentable) |
| **Reactivity** | Combine (@Published, debounce, sink) |
| **Persistence** | Foundation (JSON encode/decode, UserDefaults) |
| **Build System** | Swift Package Manager (SPM) |
| **Platform** | macOS 13.0+ (Ventura) |

---

## AI/ML Model

**No AI or ML model is integrated.** ToniPad is a native text editor that relies solely on Apple's first-party frameworks (SwiftUI, AppKit, Combine, Foundation).

---

## Dependencies

**Zero third-party dependencies.** The app is built entirely with Apple's native frameworks.

---

## Requirements

- macOS 13.0 (Ventura) or later
- Swift 5.9 or later
- Xcode Command Line Tools (for `xcrun swift build`)

---

## Run on a Local Machine

### Option 1: Build and Run via Terminal

```bash
# Clone the repository
git clone <repository-url>
cd tonipad

# Build (release)
make build

# Create the .app bundle
make bundle

# Run the app
open .build/release/ToniPad.app
```

### Option 2: Quick Build and Run

```bash
# Build and run in one step
make run
```

### Option 3: Manual Build

```bash
# Build using Swift Package Manager directly
xcrun swift build -c release

# Run the binary
.build/release/ToniPad
```

### Option 4: Open in Xcode

```bash
# Generate Xcode project and open it
swift package generate-xcodeproj
open ToniPad.xcodeproj
```

Then press **Cmd + R** to build and run.

### Run Tests

```bash
# Run all tests
make test

# Or directly
xcrun swift test
```

---

## Make Targets

| Target | Description |
|---|---|
| `make build` | Build the app in release mode |
| `make bundle` | Create a `.app` bundle in `.build/release/` |
| `make run` | Build and run the app |
| `make test` | Run all tests |
| `make clean` | Remove build artifacts |

---

## Testing

```bash
# Run all tests
xcrun swift test
```

**Test Suites (87 tests):**

| Suite | Tests | Covers |
|---|---|---|
| `DocumentTests` | 9 | Init, properties, Codable encode/decode |
| `AppStateTests` | 18 | Document CRUD, settings, save/load |
| `FileTypeTests` | 21 | URL detection, extensions, names |
| `SessionManagerTests` | 5 | Save/load/clear session persistence |
| `FileServiceTests` | 8 | Read/write files, save document |
| `FileColorTests` | 17 | Color and icon mapping per file type |
| `ThemeModeTests` | 7 | Theme enum, color scheme, persistence |
| `SyntaxHighlightingTests` | 2 | JSON key/value color separation and pattern matching |

---

## Built With

This application was built using **vibecoding** with:

- [OpenCode](https://opencode.ai) -- AI-powered interactive CLI coding assistant
- [Big Pickle](https://opencode.ai/docs/zen/) -- OpenCode's free Zen model (200K context, reasoning, tool calling)

---

## License

MIT License -- Copyright 2026 ToniSmar

See [LICENSE](LICENSE) for details.
