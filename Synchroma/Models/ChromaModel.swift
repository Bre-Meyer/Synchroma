import Foundation

struct ChromaModel: Hashable, Identifiable, Codable {
    var id = UUID()

    let rows: Int
    let columns: Int
    let colorStops: GridColorStopModel
    let lockedIndexes: [GridIndex]

    var solvedGrid: [[ChromaColor]]
    var savedGrid: [[ChromaColor?]]
    var isStarted: Bool
    var isCompleted: Bool
    var movesTaken: Int

    init(rows: Int, columns: Int, colorStops: GridColorStopModel, lockedIndexes: [GridIndex]) {
        self.rows = rows
        self.columns = columns
        self.colorStops = colorStops
        self.lockedIndexes = lockedIndexes

        isStarted = false
        isCompleted = false
        movesTaken = 0

        solvedGrid = Self.solveGrid(rows: rows, columns: columns, colorStops: colorStops)
        savedGrid = solvedGrid
    }

    static func random(rows: Int = 5, colums: Int = 5) -> Self {
        let colorStops = stride(from: 0, to: 4, by: 1).map { _ in
            ChromaColor.random()
        }
            .sorted { $0.hue < $1.hue }
        return ChromaModel(rows: rows,
                           columns: colums,
                           colorStops: GridColorStopModel(topLeft: colorStops[0],
                                                          topRight: colorStops[1],
                                                          bottomLeft: colorStops[3],
                                                          bottomRight: colorStops[2]),
                           lockedIndexes: [GridIndex(row: 0, column: 0),
                                           GridIndex(row: 0, column: colums - 1),
                                           GridIndex(row: rows - 1, column: 0),
                                           GridIndex(row: rows - 1, column: colums - 1)])
    }

    private static func solveGrid(rows: Int, columns: Int, colorStops: GridColorStopModel) -> [[ChromaColor]] {
        let topRow = getColorStops(startColor: colorStops.topLeft, endColor: colorStops.topRight, stops: columns)
        let bottomRow = getColorStops(startColor: colorStops.bottomLeft, endColor: colorStops.bottomRight, stops: columns)
        return (0 ..< columns).compactMap { column in
            guard topRow.indices.contains(column),
                  bottomRow.indices.contains(column)
            else { return nil }
            return getColorStops(startColor: topRow[column], endColor: bottomRow[column], stops: rows)
        }
    }

    private static func getColorStops(startColor: ChromaColor, endColor: ChromaColor, stops: Int) -> [ChromaColor] {
        (0 ..< stops).map { index in
            let multiplier = (1 / Double(stops - 1)) * Double(index)
            let r = startColor.red + (endColor.red - startColor.red) * multiplier
            let g = startColor.green + (endColor.green - startColor.green) * multiplier
            let b = startColor.blue + (endColor.blue - startColor.blue) * multiplier
            return ChromaColor(red: r, green: g, blue: b)
        }
    }
}

struct GridColorStopModel: Hashable, Codable {
    let topLeft: ChromaColor
    let topRight: ChromaColor
    let bottomLeft: ChromaColor
    let bottomRight: ChromaColor
}

struct GridIndex: Hashable, Codable {
    let row: Int
    let column: Int
}
