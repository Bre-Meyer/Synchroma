import SwiftUI

class ColorGridViewModel: ObservableObject {
    @Published var activeGrid: [[RGBColor]]
    @Published var isComplete = false
    @Published var isActive = false
    @Published var selectedIndex: GridIndex?
    @Published var moves = 0
    let gridModel: ColorGridModel
    let backgroundColor = RGBColor(red: 0, green: 0, blue: 0)
    let resetDuration: CGFloat = 0.1
    var gridIsEnabled: Bool { isActive && !isComplete }
    
    init() {
        self.gridModel = MockData.colorGrid1
        self.activeGrid = gridModel.solvedGrid
    }

    func select(index: GridIndex) {
        guard isActive && !isComplete else { return }
        if gridModel.lockedIndexes.contains(index) {
            selectedIndex = index
            DispatchQueue.main.asyncAfter(deadline: .now() + resetDuration) { [weak self] in
                self?.selectedIndex = nil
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

    func shuffleGrid() {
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
        // disable grid
        isActive = false
        // animate cells disapearing
        var animationDelay: CGFloat = 0
        let animationDuration: CGFloat = 0.5
        let pauseAmount: CGFloat = 0.1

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

        // reenable grid and rest moves and completion after animation
        DispatchQueue.main.asyncAfter(deadline: .now() + animationDelay) { [weak self] in
            self?.moves = 0
            self?.isComplete = false
            self?.isActive = true
        }
    }
}
