//
//  ContentView.swift
//  Colors Are Fun
//
//  Created by Bre Meyer on 7/2/22.
//

import SwiftUI

struct ContentView: View {
    private let gridModel: ColorGridModel
    private let backgroundColor = RGBColor(red: 0, green: 0, blue: 0)
    @State private var activeGrid: [[RGBColor]]
    @State private var isComplete = false
    @State private var selectedIndex: GridIndex?
    @State private var moves = 0
    @State private var wrongTaps = false

    init() {
        self.gridModel = MockData.colorGrid1
        _activeGrid = State(initialValue: MockData.colorGrid1.solvedGrid)
    }

    var body: some View {
        VStack {
            colorGrid
            shuffleButton
            Text("Moves made: \(moves)")
            if isComplete {
                Text("Yay you finished it!")
            }
        }
        .foregroundColor(.white)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(rgbColor: backgroundColor).ignoresSafeArea())
    }

    private var shuffleButton: some View {
        Button {
            shuffleGrid()
        } label: {
            Text("Shuffle")
                .foregroundColor(.white)
                .padding()
                .background(Color.blue)
                .clipShape(RoundedRectangle(cornerRadius: 12))
        }
    }

    private var colorGrid: some View {
        VStack(spacing: 0) {
            ForEach(activeGrid.indices, id: \.self) { row in
                HStack(spacing: 0) {
                    ForEach(activeGrid[row].indices, id: \.self) { column in
                        let gridIndex = GridIndex(row: row, column: column)
                        let isSelected = selectedIndex == gridIndex
                        let isLocked = gridModel.lockedIndexes.contains(gridIndex) &&
                        !isComplete
                        let pulseAnimation: Animation = isSelected ? .linear(duration: 1.0).repeatForever() : .easeInOut(duration: 0.1)
                        let selectionScale: CGFloat = isSelected ? 0.6 : 1

                        ZStack(alignment: .center) {
                            getColor(at: gridIndex)
                                .onTapGesture {
                                    select(index: gridIndex)
                                }
                                .border(isSelected ? Color(rgbColor: backgroundColor) : .clear)
                                .scaleEffect(selectionScale)
                                .animation(pulseAnimation, value: selectedIndex)
                            if isLocked {
                                dotOverlay
                            }
                        }
                    }
                }
            }
        }
        .aspectRatio(contentMode: .fit)
    }

    private var dotOverlay: some View {
        Circle()
            .frame(height: 10)
            .aspectRatio(contentMode: .fit)
            .foregroundColor(.black)
    }

    private func select(index: GridIndex) {
        guard !gridModel.lockedIndexes.contains(index)
        else {
            // shake animation
            wrongTaps.toggle()
            withAnimation(.default.delay(0.6)) {
                wrongTaps.toggle()
            }
            return
        }
        if let selectedIndex = selectedIndex {
            if selectedIndex != index {
                swap(selectedIndex, index)
                checkForCompletion()
            }
            self.selectedIndex = nil
        } else {
            selectedIndex = index
        }
    }

    private func swap(_ a: GridIndex, _ b: GridIndex) {
        let color1 = activeGrid[b.row][b.column]
        let color2 = activeGrid[a.row][a.column]

        withAnimation(.linear(duration: 0.2)) {
            activeGrid[a.row][a.column] = backgroundColor
            activeGrid[b.row][b.column] = backgroundColor
        }

        withAnimation(.linear(duration: 0.5).delay(0.2)) {
            activeGrid[a.row][a.column] = color1
            activeGrid[b.row][b.column] = color2
        }
        moves += 1
    }

    private func checkForCompletion() {
        isComplete = activeGrid == gridModel.solvedGrid
    }

    private func getColor(at index: GridIndex) -> some View {
        Color(rgbColor: activeGrid[index.row][index.column])
    }

    private func animation(for index: GridIndex) -> Animation? {
        guard selectedIndex == index
        else { return nil }
        return .easeInOut(duration: 1).repeatForever()
    }

    private func shuffleGrid() {
        // flatten the active grid
        var editingGrid: [RGBColor?] = activeGrid.flatMap{ $0 }
        var lockedColorIndices = [(RGBColor, Int)]()
        // grab colors from locked indices, set to nil
        for index in gridModel.lockedIndexes
            .map({
                $0.row * gridModel.columns + $0.column
            })
        where editingGrid.indices.contains(index) {
            guard let color = editingGrid[index]
            else { continue }
            editingGrid[index] = nil
            lockedColorIndices.append((color, index))
        }
        // remove nil colors and shuffle
        var shuffledGrid: [RGBColor] = editingGrid.compactMap{ $0 }.shuffled()
        // reinsert locked colors at their indices
        for (color, index) in lockedColorIndices {
            shuffledGrid.insert(color, at: index)
        }
        // chunk the flattened grid back into an array of rows
        activeGrid = stride(from: shuffledGrid.startIndex,
                            to: shuffledGrid.endIndex,
                            by: gridModel.columns)
        .map {
            Array(shuffledGrid[$0 ..< min($0 + gridModel.columns, shuffledGrid.count)])
        }
        moves = 0
        isComplete = false
    }

    private func indexIsLocked(row: Int, column: Int) -> Bool {
        gridModel.lockedIndexes.contains {
            $0.row == row && $0.column == column
        }
    }
}

struct RGBColor: Hashable {
    let red: Double
    let green: Double
    let blue: Double
}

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

struct ColorStop {
    let color: RGBColor
    let index: GridIndex
}

struct GridIndex: Hashable {
    let row: Int
    let column: Int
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

extension Animation {
    func `repeat`(while expression: Bool, autoreverses: Bool = true) -> Animation {
        if expression {
            return self.repeatForever(autoreverses: autoreverses)
        } else {
            return self
        }
    }
}
