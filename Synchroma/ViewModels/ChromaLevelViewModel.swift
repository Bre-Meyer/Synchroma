import SwiftUI

protocol ChromaLevelDelegate: AnyObject {
    func saveChroma(_ model: ChromaModel, completion: @escaping () -> Void) -> Void
    func deleteChroma(_ model: ChromaModel) -> Void
}

class ChromaLevelViewModel: ObservableObject {
    // MARK: - Published Properties
    // States
    @Published var isComplete = false
    @Published var isDoneAnimating = false
    @Published var isInPlayState = false
    @Published var isPresentingAlert = false
    @Published var shouldDismiss = false

    // Level variables
    @Published var activeGrid: [[ChromaColor?]]
    @Published var selectedIndex: GridIndex?
    @Published var moves = 0
    @Published var alertType: AlertType = .options
    @Published var hint: [GridIndex]?

    // MARK: - Instance Properties
    private(set) var gridModel: ChromaModel
    weak var delegate: ChromaLevelDelegate?

    // Constants
    let resetDuration: CGFloat = 0.1
    let solvingTransitionDuration: CGFloat = 1
    var primaryButtonText: String {
        guard !gridModel.isStarted
        else { return gridModel.isCompleted ? "Play again" : "Continue" }
        return "Play"
    }
    var descriptionText: String {
        guard !gridModel.isStarted
        else {
            return gridModel.isCompleted ?
            "You've completed this chroma!" :
            "You've started this chroma, but you haven't completed it yet."
        }
        return "This is a new chroma!"
    }

    // MARK: - Init
    init(_ model: ChromaModel, delegate: ChromaLevelDelegate) {
        self.gridModel = model
        self.activeGrid = model.savedGrid
        self.isComplete = model.isCompleted
        self.moves = model.movesTaken
        self.delegate = delegate
    }

    // MARK: - Public Functions
    func backButtonTapped() { exit() }
    func deleteButtonTapped() { openDeleteDialogue() }
    func optionsButtonTapped() { openOptionsDialogue() }
    func primaryButtonTapped() { startPlayState() }
    
    func select(index: GridIndex) {
        guard isDoneAnimating && !isComplete else { return }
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
                    verifyCompletion()
                }
            }
            self.selectedIndex = nil
        } else {
            selectedIndex = index
        }
        hint = nil
    }

    // MARK: - Private functions

    // MARK: Play state
    private func exit() {
        if self.activeGrid == gridModel.savedGrid { dismissView() }
        else { openExitDialogue() }
    }

    private func deleteChroma() {
        delegate?.deleteChroma(gridModel)
        dismissView()
    }

    private func saveAndExit() {
        saveProgress()
        dismissView()
    }

    private func saveProgress() {
        gridModel.isStarted = true
        gridModel.savedGrid = activeGrid
        gridModel.isCompleted = isComplete
        gridModel.movesTaken = moves
        delegate?.saveChroma(gridModel) { [weak self] in
            self?.openSaveDialogue()
        }
    }

    private func continueLevel() {
        withAnimation(.easeInOut(duration: 1)) {
            isDoneAnimating = true
            gridModel.isStarted = true
        }
    }

    private func startLevel() {
        shuffleGrid()
    }

    private func restartLevel() {
        if gridModel.isStarted { resetAndRestart() }
        else { startLevel() }
    }

    private func getHint() {
        let flatMap = activeGrid.flatMap { $0 }
        let enumeratedMap = flatMap.enumerated()
        var firstWrongIndex: Int?
        for (index, color) in enumeratedMap {
            if gridModel.solvedGrid.flatMap({ $0 })[index] != color {
                firstWrongIndex = index
                break
            }
        }
        var secondWrongIndex: Int?
        if let firstWrongIndex = firstWrongIndex,
           let firstWrongColor = flatMap[firstWrongIndex]{
            secondWrongIndex = gridModel.solvedGrid
                .flatMap({ $0 })
                .firstIndex(of: firstWrongColor)
        }

        if let firstWrongIndex = firstWrongIndex,
        let secondWrongIndex = secondWrongIndex{
            hint = [GridIndex(row: firstWrongIndex / gridModel.rows,
                                 column: firstWrongIndex % gridModel.rows),
                    GridIndex(row: secondWrongIndex / gridModel.rows,
                                 column: secondWrongIndex % gridModel.rows)]
            moves += 2
        }
    }

    private func dismissView() {
        isPresentingAlert = false
        shouldDismiss = true
    }

    // MARK: Level state
    private func verifyCompletion() {
        isComplete = activeGrid == gridModel.solvedGrid
        if isComplete {
            DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
                self.alertType = .completion
                self.isPresentingAlert = true
            }
        }
    }

    private func startPlayState() {
        withAnimation(.easeInOut(duration: solvingTransitionDuration)) {
            isInPlayState = true
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + solvingTransitionDuration) {
            if !self.gridModel.isStarted {
                self.startLevel()
            } else if self.isComplete{
                self.restartLevel()
            } else {
                self.continueLevel()
            }
        }
    }

    private func resetAndRestart() {
        isDoneAnimating = false
        var animationDelay: CGFloat = 0
        let animationDuration: CGFloat = 0.5
        let pauseAmount: CGFloat = 0.1

        withAnimation(.easeInOut(duration: animationDuration).delay(animationDelay)) {
            activeGrid = gridModel.solvedGrid
        }
        animationDelay += pauseAmount
        DispatchQueue.main.asyncAfter(deadline: .now() + animationDuration) {
            self.shuffleGrid()
        }
    }

    private func shuffleGrid() {
        isDoneAnimating = false
        let shuffledGrid = getShuffledGrid()

        // animate cells disapearing
        var animationDelay: CGFloat = 0
        let animationDuration: CGFloat = 0.5
        let pauseAmount: CGFloat = 0.1

        forEachUnlockedCell { row, column in
            withAnimation(.linear(duration: animationDuration).delay(animationDelay)) {
                activeGrid[row][column] = nil
            }
            animationDelay += pauseAmount
        }
        // animate cells reappearing in shuffled order
        forEachUnlockedCell { row, column in
            withAnimation(.linear(duration: animationDuration).delay(animationDelay)) {
                activeGrid[row][column] = shuffledGrid[row][column]
            }
            animationDelay += pauseAmount
        }

        // reenable grid and rest moves and completion after animation
        isComplete = false
        DispatchQueue.main.asyncAfter(deadline: .now() + animationDelay) { [weak self] in
            withAnimation(.easeInOut(duration: 1)) {
                self?.moves = 0
                self?.isDoneAnimating = true
                self?.gridModel.isStarted = true
            }
        }
    }

    private func forEachUnlockedCell(do closure: (Int, Int) -> Void) {
        for row in activeGrid.indices {
            for column in activeGrid[row].indices {
                guard !gridModel.lockedIndexes.contains(GridIndex(row: row, column: column))
                else { continue }
                closure(row, column)
            }
        }
    }

    // MARK: Grid helpers
    private func getShuffledGrid() -> [[ChromaColor]] {
        // flatten the active grid
        var flatGrid: [ChromaColor?] = activeGrid.flatMap{ $0 }
        // grab colors from locked indices, set to nil
        let lockedColorIndices = popLockedColors(from: &flatGrid)
        // remove nil colors and shuffle
        var shuffledFlatGrid: [ChromaColor] = flatGrid.compactMap{ $0 }.shuffled()
        // reinsert locked colors at their indices
        for (color, index) in lockedColorIndices {
            shuffledFlatGrid.insert(color, at: index)
        }
        // chunk the flattened grid back into an array of rows
        return shuffledFlatGrid.chunked(into: gridModel.columns)
    }

    private func popLockedColors(from flatGrid: inout [ChromaColor?]) -> [(ChromaColor, Int)] {
        var lockedColorIndices = [(ChromaColor, Int)]()
        for index in gridModel.lockedIndexes
            .map({
                $0.row * gridModel.columns + $0.column
            })
        where flatGrid.indices.contains(index) {
            guard let color = flatGrid[index]
            else { continue }
            flatGrid[index] = nil
            lockedColorIndices.append((color, index))
        }
        return lockedColorIndices
    }

    private func swap(_ a: GridIndex, _ b: GridIndex) {
        let color1 = activeGrid[b.row][b.column]
        let color2 = activeGrid[a.row][a.column]

        withAnimation(.linear(duration: 0.2)) {
            activeGrid[a.row][a.column] = nil
            activeGrid[b.row][b.column] = nil
        }

        withAnimation(.linear(duration: 0.5).delay(0.2)) {
            activeGrid[a.row][a.column] = color1
            activeGrid[b.row][b.column] = color2
        }

        moves += 1
    }

    // MARK: - Alerts
    enum AlertType: String {
        case options
        case completion
        case delete
        case exit
        case save
        case hint
    }

    func alertMessage(for alertType: AlertType) -> some View {
        Group {
            switch alertType {
            case .options:
                Text("Moves made: \(self.moves)")
            case .completion:
                Text("Congratualations! You solved the chroma!\nMoves made: \(self.moves)")
            case .delete:
                Text("Are you sure you want to delete this chroma?")
            case .exit:
                Text("Are you sure you want to exit without saving your progress?")
            case .save:
                Text("Your progress has been saved!")
            case .hint:
                Text("Are you sure you want a hint? Showing a hint will add 2 moves to your move count.")
            }
        }
    }

    func alertActions(for alertType: AlertType) -> some View {
        Group {
            switch alertType {
            case .options:
                Button("Delete chroma", role: .destructive) {
                    self.openDeleteDialogue()
                }
                Button("Restart") {
                    self.restartLevel()
                }
                Button("Get hint") {
                    self.openHintDialogue()
                }
                Button("Save") {
                    self.saveProgress()
                }
                Button("Exit") {
                    self.exit()
                }
                Button("Save and Exit") {
                    self.saveAndExit()
                }
                Button("Cancel", role: .cancel) { }
            case .completion:
                Button("Save and Exit") {
                    self.saveAndExit()
                }
            case .delete:
                Button("Delete", role: .destructive) {
                    self.deleteChroma()
                }
            case .exit:
                Button("Exit", role: .destructive) {
                    self.dismissView()
                }
            case .save:
                Button("Ok", role: .cancel) { }
            case .hint:
                Button("Show hint") {
                    self.getHint()
                }
            }
        }
    }

    private func openOptionsDialogue() {
        alertType = .options
        isPresentingAlert = true
    }

    private func openDeleteDialogue() {
        alertType = .delete
        isPresentingAlert = true
    }

    private func openExitDialogue() {
        alertType = .exit
        isPresentingAlert = true
    }

    private func openSaveDialogue() {
        alertType = .save
        isPresentingAlert = true
    }

    private func openHintDialogue() {
        alertType = .hint
        isPresentingAlert = true
    }
}
