//
//  ContentView.swift
//  Colors Are Fun
//
//  Created by Bre Meyer on 7/2/22.
//

import SwiftUI

struct ContentView: View {
    let topRightColor = RGBColor(red: 27, green: 212, blue: 245)
    let topLeftColor = RGBColor(red: 2, green: 22, blue: 122)
    let bottomRightColor = RGBColor(red: 182, green: 47, blue: 250)
    let bottomLeftColor = RGBColor(red: 73, green: 0, blue: 163)
    let columnCount = 6
    let rowCount = 6

    var colorGrid: [[RGBColor]] {
        let topRow = getColorStops(startColor: topLeftColor, endColor: topRightColor, stops: columnCount)
        let bottomRow = getColorStops(startColor: bottomLeftColor, endColor: bottomRightColor, stops: columnCount)
        return topRow.indices.compactMap { index in
            guard bottomRow.indices.contains(index)
            else { return nil }
            return getColorStops(startColor: topRow[index], endColor: bottomRow[index], stops: rowCount)
        }
    }

    var body: some View {
        HStack(spacing: 0) {
            ForEach(colorGrid, id: \.self) { column in
                VStack(spacing: 0) {
                    ForEach(column, id: \.self) { color in
                        Color(rgbColor: color)
                    }
                }
            }
        }
        .aspectRatio(contentMode: .fit)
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
