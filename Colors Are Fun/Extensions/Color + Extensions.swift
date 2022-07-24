import SwiftUI

extension Color {
    init(rgbColor: RGBColor) {
        self.init(red: rgbColor.red / 255,
                  green: rgbColor.green / 255,
                  blue: rgbColor.blue / 255,
                  opacity: 1.0)
    }
}
