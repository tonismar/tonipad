import SwiftUI

extension View {
    func onLoad(perform action: @escaping () -> Void) -> some View {
        modifier(ViewDidLoadModifier(action: action))
    }
}

struct ViewDidLoadModifier: ViewModifier {
    let action: () -> Void

    @State private var hasLoaded = false

    func body(content: Content) -> some View {
        content.onAppear {
            if !hasLoaded {
                hasLoaded = true
                action()
            }
        }
    }
}

extension Color {
    static let toniAccent = Color.accentColor
}
