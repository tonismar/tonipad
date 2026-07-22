import SwiftUI

struct LineNumbersView: View {
    let lineCount: Int
    let lineHeight: CGFloat

    var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(alignment: .trailing, spacing: 0) {
                ForEach(1...max(lineCount, 1), id: \.self) { line in
                    Text("\(line)")
                        .font(.system(size: lineHeight * 0.75, design: .monospaced))
                        .foregroundColor(.secondary.opacity(0.6))
                        .frame(height: lineHeight)
                        .padding(.trailing, 8)
                }
            }
        }
        .background(Color(nsColor: .controlBackgroundColor).opacity(0.5))
        .overlay(
            Divider().frame(width: 0.5), alignment: .trailing
        )
    }
}
