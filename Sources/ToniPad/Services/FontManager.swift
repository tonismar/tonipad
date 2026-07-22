import SwiftUI
import AppKit

final class FontManager: NSObject {
    static let shared = FontManager()

    var onSelect: ((NSFont) -> Void)?
    private var lastFont: NSFont?

    private override init() {
        super.init()
    }

    func showFontPicker(currentFont: NSFont, onSelect: @escaping (NSFont) -> Void) {
        self.onSelect = onSelect
        self.lastFont = currentFont

        let panel = NSFontPanel.shared
        panel.setPanelFont(currentFont, isMultiple: false)
        panel.delegate = self
        panel.orderFront(nil)
    }

    func availableMonospacedFonts() -> [String] {
        NSFontManager.shared.availableFontFamilies.filter { family in
            guard let font = NSFont(name: family, size: 12) else { return false }
            return font.isFixedPitch
        }.sorted()
    }
}

extension FontManager: NSWindowDelegate {
    func windowWillClose(_ notification: Notification) {
        guard notification.object is NSFontPanel else { return }
        let selectedFont = NSFontManager.shared.selectedFont
        if let font = selectedFont {
            onSelect?(font)
        }
    }
}
