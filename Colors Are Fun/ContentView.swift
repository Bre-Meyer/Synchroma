//
//  ContentView.swift
//  Colors Are Fun
//
//  Created by Bre Meyer on 7/2/22.
//

import SwiftUI

struct ContentView: View {
    let solvedColorGrid: [[RGBColor]]
    @State var activeGrid: [[RGBColor]]

    init() {
        let topRightColor = RGBColor(red: 27, green: 212, blue: 245)
        let topLeftColor = RGBColor(red: 2, green: 22, blue: 122)
        let bottomRightColor = RGBColor(red: 182, green: 47, blue: 250)
        let bottomLeftColor = RGBColor(red: 73, green: 0, blue: 163)
        let columnCount = 6
        let rowCount = 6
        solvedColorGrid = {
            let topRow = Self.getColorStops(startColor: topLeftColor, endColor: topRightColor, stops: columnCount)
            let bottomRow = Self.getColorStops(startColor: bottomLeftColor, endColor: bottomRightColor, stops: columnCount)
            return topRow.indices.compactMap { index in
                guard bottomRow.indices.contains(index)
                else { return nil }
                return Self.getColorStops(startColor: topRow[index], endColor: bottomRow[index], stops: rowCount)
            }
        }()
        _activeGrid = State(initialValue: solvedColorGrid)
    }

    var body: some View {
        HStack(spacing: 0) {
            ForEach(activeGrid, id: \.self) { column in
                VStack(spacing: 0) {
                    ForEach(column, id: \.self) { color in
                        Color(rgbColor: color)
                    }
                }
            }
        }
        .aspectRatio(contentMode: .fit)
        .onTapGesture {
            withAnimation {
                shuffleGrid()
            }
        }
    }

    func shuffleGrid() {
        let flatGrid = activeGrid.joined().shuffled()
        let strides = stride(from: flatGrid.startIndex, to: flatGrid.endIndex, by: 6)
        let newGrid = strides.map {
            Array(flatGrid[$0 ..< min($0 + 6, flatGrid.count)])
        }
        activeGrid = newGrid
    }

    private static func getColorStops(startColor: RGBColor, endColor: RGBColor, stops: Int) -> [RGBColor] {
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

struct RGBColor: Hashable {
    let red: Double
    let green: Double
    let blue: Double
}

extension Color {
    init(rgbColor: RGBColor) {
        self.init(red: rgbColor.red / 255,
                  green: rgbColor.green / 255,
                  blue: rgbColor.blue / 255,
                  opacity: 1.0)
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
