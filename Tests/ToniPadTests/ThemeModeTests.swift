import XCTest
@testable import ToniPad

@MainActor
final class ThemeModeTests: XCTestCase {

    override func setUp() {
        super.setUp()
        UserDefaults.standard.removeObject(forKey: "themeMode")
        UserDefaults.standard.removeObject(forKey: "hasLaunchedBefore")
    }

    func testThemeModeDisplayNames() {
        XCTAssertEqual(ThemeMode.system.displayName, "System")
        XCTAssertEqual(ThemeMode.light.displayName, "Light")
        XCTAssertEqual(ThemeMode.dark.displayName, "Dark")
    }

    func testThemeModeColorScheme() {
        XCTAssertNil(ThemeMode.system.colorScheme)
        XCTAssertEqual(ThemeMode.light.colorScheme, .light)
        XCTAssertEqual(ThemeMode.dark.colorScheme, .dark)
    }

    func testThemeModeAllCases() {
        XCTAssertEqual(ThemeMode.allCases.count, 3)
    }

    func testThemeModeRawValue() {
        XCTAssertEqual(ThemeMode.system.rawValue, "system")
        XCTAssertEqual(ThemeMode.light.rawValue, "light")
        XCTAssertEqual(ThemeMode.dark.rawValue, "dark")
    }

    func testThemeModeInitFromRawValue() {
        XCTAssertEqual(ThemeMode(rawValue: "system"), .system)
        XCTAssertEqual(ThemeMode(rawValue: "light"), .light)
        XCTAssertEqual(ThemeMode(rawValue: "dark"), .dark)
        XCTAssertNil(ThemeMode(rawValue: "invalid"))
    }

    func testThemeModePersisted() {
        let appState = AppState()
        appState.themeMode = .dark
        appState.saveSettings()

        let loaded = AppState()
        loaded.loadSettings()
        XCTAssertEqual(loaded.themeMode, .dark)
    }

    func testThemeModeDefaultIsSystem() {
        let appState = AppState()
        XCTAssertEqual(appState.themeMode, .system)
    }
}
