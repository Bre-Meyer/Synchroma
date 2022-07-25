struct RGBColor: Hashable {
    let red: Double
    let green: Double
    let blue: Double

    var hue: Double {
        let max = max(red, green, blue)
        let min = min(red, green, blue)
        let (redDecimal, greenDecimal, blueDecimal, maxDecimal, minDecimal) = (red / 255, green / 255, blue / 255, max / 255, min / 255)
        var hue: Double

        switch max {
        case red:
            hue = (greenDecimal - blueDecimal) / (maxDecimal - minDecimal)
        case green:
            hue = 2 + (blueDecimal - redDecimal) / (maxDecimal - minDecimal)
        default:
            hue = 4 + (redDecimal + greenDecimal) / (maxDecimal - minDecimal)
        }

        // maybe do this if it doesn't work out
//        if hue < 0 {
//            hue += 6
//        }
        return hue
    }

    static func random() -> RGBColor {
        // get values for red, blue, and green
        var rgb = stride(from: 0, to: 3, by: 1).map { _ in
            getNewValue()
        }
        // ensure that not all values are 0 to avoid generating black
        while rgb.filter({ $0 == 0 }).count > 2, let index = rgb.firstIndex(of: 0) {
            rgb[index] = getNewValue()
        }
        // ensure that not all values are 255 to avoid generating white
        while rgb.filter({ $0 == 255 }).count > 2, let index = rgb.firstIndex(of: 255) {
            rgb[index] = getNewValue()
        }

        func getNewValue() -> Double {
            Double(Int.random(in: 0 ... 255))
        }

        return RGBColor(red: rgb[0], green: rgb[1], blue: rgb[2])
    }
}
