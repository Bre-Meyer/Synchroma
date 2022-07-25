import SwiftUI

extension Color {
    init(rgbColor: ChromaColor?) {
        if let rgbColor = rgbColor {
            self.init(red: rgbColor.red / 255,
                      green: rgbColor.green / 255,
                      blue: rgbColor.blue / 255,
                      opacity: 1.0)
        } else {
            self.init(uiColor: .clear)
        }
    }
}
