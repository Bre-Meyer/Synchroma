import SwiftUI

struct ColorGridView: View {
    @StateObject var viewModel = ColorGridViewModel()

    var body: some View {
        VStack {
            colorGrid
            shuffleButton
            Text("Moves made: \(viewModel.moves)")
            if viewModel.isComplete {
                Text("Yay you finished it!")
            }
        }
        .foregroundColor(.white)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(rgbColor: viewModel.backgroundColor).ignoresSafeArea())
    }

    private var shuffleButton: some View {
        Button {
            viewModel.shuffleGrid()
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
            ForEach(viewModel.activeGrid.indices, id: \.self) { row in
                HStack(spacing: 0) {
                    ForEach(viewModel.activeGrid[row].indices, id: \.self) { column in
                        let gridIndex = GridIndex(row: row, column: column)
                        colorCell(for: gridIndex,
                                  isSelected: viewModel.selectedIndex == gridIndex,
                                  isLocked: viewModel.gridModel.lockedIndexes.contains(gridIndex) &&
                                  !viewModel.isComplete)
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
        let rotationAngle: Angle = isSelected && isLocked ? .degrees(15) : .zero

        return ZStack(alignment: .center) {
            getColor(at: gridIndex)
                .onTapGesture {
                    viewModel.select(index: gridIndex)
                }
                .border(isSelected && !isLocked ? Color(rgbColor: viewModel.backgroundColor) : .clear)
                .scaleEffect(selectionScale)
                .rotationEffect(rotationAngle)
                .animation(pulseAnimation, value: viewModel.selectedIndex)
            if isLocked {
                dotOverlay
            }
        }
    }

    private func getColor(at index: GridIndex) -> some View {
        Color(rgbColor: viewModel.activeGrid[index.row][index.column])
    }
}

struct ColorGridView_Previews: PreviewProvider {
    static var previews: some View {
        ColorGridView()
    }
}
