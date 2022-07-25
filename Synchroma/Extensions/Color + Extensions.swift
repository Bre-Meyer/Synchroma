import SwiftUI

extension Color {
    init(_ chromaColor: ChromaColor?) {
        if let chroma = chromaColor {
            self.init(red: chroma.red / 255,
                      green: chroma.green / 255,
                      blue: chroma.blue / 255,
                      opacity: 1.0)
        } else {
            self.init(uiColor: .clear)
        }
    }
}
