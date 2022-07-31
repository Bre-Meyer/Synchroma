struct ChromaColor: Hashable, Codable {
    let red: Double
    let green: Double
    let blue: Double

    var hue: Double {
        let divider: Double = 255
        let max = max(red, green, blue)
        let min = min(red, green, blue)

        let redDecimal = red / divider
        let greenDecimal = green / divider
        let blueDecimal = blue / divider
        let maxDecimal = max / divider
        let minDecimal = min / divider

        switch max {
        case red:
            return (greenDecimal - blueDecimal) / (maxDecimal - minDecimal)
        case green:
            return 2 + (blueDecimal - redDecimal) / (maxDecimal - minDecimal)
        default:
            return 4 + (redDecimal + greenDecimal) / (maxDecimal - minDecimal)
        }
    }

    /// Generates a random `ChromaColor` that is not white or black
    static func random() -> ChromaColor {
        var newRandomValue: Double { Double(Int.random(in: 0 ... 255)) }
        // get values for red, blue, and green
        var rgb = (0 ..< 3).map { _ in newRandomValue }
        // ensure that not all values are 0 to avoid generating black
        while rgb.filter({ $0 == 0 }).count > 2,
              let index = rgb.firstIndex(of: 0) {
            rgb[index] = newRandomValue
        }
        // ensure that not all values are 255 to avoid generating white
        while rgb.filter({ $0 == 255 }).count > 2,
              let index = rgb.firstIndex(of: 255) {
            rgb[index] = newRandomValue
        }

        return ChromaColor(red: rgb[0], green: rgb[1], blue: rgb[2])
    }
}
