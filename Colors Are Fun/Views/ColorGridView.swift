import SwiftUI

struct ColorGridView: View {
    private let gridModel: ColorGridModel
    private let backgroundColor = RGBColor(red: 0, green: 0, blue: 0)
    private let resetDuration: CGFloat = 0.1
    @State private var activeGrid: [[RGBColor]]
    @State private var isComplete = false
    @State private var isActive = false
    @State private var selectedIndex: GridIndex?
    @State private var moves = 0
    private var gridIsEnabled: Bool { isActive && !isComplete }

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
            moves = 0
            isComplete = false
            isActive = true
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
                        colorCell(for: gridIndex,
                                  isSelected: selectedIndex == gridIndex,
                                  isLocked: gridModel.lockedIndexes.contains(gridIndex) &&
                                  !isComplete)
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

    private func colorCell(for gridIndex: GridIndex, isSelected: Bool, isLocked: Bool) -> some View {
        let pulseAnimation: Animation = isSelected && !isLocked ? .linear(duration: 1.0).repeatForever() : .easeInOut(duration: resetDuration)
        let selectionScale: CGFloat = isSelected && !isLocked ? 0.6 : 1
        let rotationAngle: Angle = isSelected && isLocked ? .degrees(15) : .zero

        return ZStack(alignment: .center) {
            getColor(at: gridIndex)
                .onTapGesture {
                    if gridIsEnabled {
                        select(index: gridIndex)
                    }
                }
                .border(isSelected && !isLocked ? Color(rgbColor: backgroundColor) : .clear)
                .scaleEffect(selectionScale)
                .rotationEffect(rotationAngle)
                .animation(pulseAnimation, value: selectedIndex)
            if isLocked {
                dotOverlay
            }
        }
    }

    private func select(index: GridIndex) {
        if gridModel.lockedIndexes.contains(index) {
            selectedIndex = index
            DispatchQueue.main.asyncAfter(deadline: .now() + resetDuration) {
                selectedIndex = nil
            }
        } else if let selectedIndex = selectedIndex {
            if selectedIndex != index {
                if gridModel.lockedIndexes.contains(selectedIndex) {
                    self.selectedIndex = index
                } else {
                    swap(selectedIndex, index)
                    checkForCompletion()
                }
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
        var shuffledFlatGrid: [RGBColor] = editingGrid.compactMap{ $0 }.shuffled()
        // reinsert locked colors at their indices
        for (color, index) in lockedColorIndices {
            shuffledFlatGrid.insert(color, at: index)
        }
        // chunk the flattened grid back into an array of rows
        let shuffledGrid = stride(from: shuffledFlatGrid.startIndex,
                            to: shuffledFlatGrid.endIndex,
                            by: gridModel.columns)
        .map {
            Array(shuffledFlatGrid[$0 ..< min($0 + gridModel.columns, shuffledFlatGrid.count)])
        }

        var animationDelay: CGFloat = 0
        let animationDuration: CGFloat = 0.5
        let pauseAmount: CGFloat = 0.1

        // animate cells disapearing
        for row in activeGrid.indices {
            for column in activeGrid[row].indices {
                guard !gridModel.lockedIndexes.contains(GridIndex(row: row, column: column))
                else { continue }
                withAnimation(.linear(duration: animationDuration).delay(animationDelay)) {
                    activeGrid[row][column] = backgroundColor
                }
                animationDelay += pauseAmount
            }
        }

        // animate cells reappearing in shuffled order
        for row in activeGrid.indices {
            for column in activeGrid[row].indices {
                guard !gridModel.lockedIndexes.contains(GridIndex(row: row, column: column))
                else { continue }
                withAnimation(.linear(duration: animationDuration).delay(animationDelay)) {
                    activeGrid[row][column] =
                    shuffledGrid[row][column]
                }
                animationDelay += pauseAmount
            }
        }
    }

    private func indexIsLocked(row: Int, column: Int) -> Bool {
        gridModel.lockedIndexes.contains {
            $0.row == row && $0.column == column
        }
    }
}

struct ColorGridView_Previews: PreviewProvider {
    static var previews: some View {
        ColorGridView()
    }
}
