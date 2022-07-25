struct RGBColor: Hashable {
    let red: Double
    let green: Double
    let blue: Double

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
