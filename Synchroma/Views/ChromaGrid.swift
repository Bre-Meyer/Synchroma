import SwiftUI

struct ChromaGrid: View {
    @ObservedObject var viewModel: ChromaLevelViewModel

    var body: some View {
        VStack(spacing: 0) {
            ForEach(viewModel.activeGrid.indices, id: \.self) { row in
                HStack(spacing: 0) {
                    ForEach(viewModel.activeGrid[row].indices, id: \.self) { column in
                        let gridIndex = GridIndex(row: row, column: column)
                        colorCell(for: gridIndex,
                                  isSelected: viewModel.selectedIndex == gridIndex,
                                  isLocked: viewModel.gridModel.lockedIndexes.contains(gridIndex))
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
        let pulseAnimation: Animation = isSelected && !isLocked ? .linear(duration: 1.0).repeatForever() : .easeInOut(duration: viewModel.resetDuration)
        let selectionScale: CGFloat = isSelected && !isLocked ? 0.6 : 1
        let emptyColorScale: CGFloat = getColor(at: gridIndex) == nil ? .zero : 1
        let hintBorderWidth: CGFloat = viewModel.hint?.contains(gridIndex) == true ? 4 : .zero
        let rotationAngle: Angle = isSelected && isLocked ? .degrees(15) : .zero

        return ZStack(alignment: .center) {
            Color(getColor(at: gridIndex))
                .onTapGesture {
                    viewModel.select(index: gridIndex)
                }
                .scaleEffect(selectionScale)
                .scaleEffect(emptyColorScale)
                .rotationEffect(rotationAngle)
                .animation(pulseAnimation, value: viewModel.selectedIndex)
                .border(.white, width: hintBorderWidth)
            if isLocked && !viewModel.isComplete && viewModel.isInPlayState {
                dotOverlay
                    .opacity(viewModel.isInPlayState ? 1 : 0)
            }
        }
    }

    private func getColor(at index: GridIndex) -> ChromaColor? {
        viewModel.activeGrid[index.row][index.column]
    }
}

struct ColorGridView_Previews: PreviewProvider {
    static let viewModel = SynchromaAppViewModel()
    static var previews: some View {
        ChromaGrid(viewModel: ChromaLevelViewModel(.random(), delegate: viewModel))
    }
}
