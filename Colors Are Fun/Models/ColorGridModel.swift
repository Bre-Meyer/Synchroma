struct ColorGridModel {
    let rows: Int
    let columns: Int
    let colorStops: GridColorStopModel
    let lockedIndexes: [GridIndex]

    var solvedGrid: [[RGBColor]] {
        let topRow = getColorStops(startColor: colorStops.topLeft, endColor: colorStops.topRight, stops: columns)
        let bottomRow = getColorStops(startColor: colorStops.bottomLeft, endColor: colorStops.bottomRight, stops: columns)
        return (0 ..< columns).compactMap { column in
            guard topRow.indices.contains(column),
                  bottomRow.indices.contains(column)
            else { return nil }
            return getColorStops(startColor: topRow[column], endColor: bottomRow[column], stops: rows)
        }
    }

    private func getColorStops(startColor: RGBColor, endColor: RGBColor, stops: Int) -> [RGBColor] {
        var array = [RGBColor]()
        for index in 0 ... stops - 1 {
            let multiplier = (1 / Double(stops - 1)) * Double(index)
            let r = startColor.red + (endColor.red - startColor.red) * multiplier
            let g = startColor.green + (endColor.green - startColor.green) * multiplier
            let b = startColor.blue + (endColor.blue - startColor.blue) * multiplier
            array.append(RGBColor(red: r, green: g, blue: b))
        }
        return array
    }
}

struct GridColorStopModel {
    let topLeft: RGBColor
    let topRight: RGBColor
    let bottomLeft: RGBColor
    let bottomRight: RGBColor
}

struct GridIndex: Hashable {
    let row: Int
    let column: Int
}
