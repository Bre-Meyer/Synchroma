import SwiftUI

struct ChromaThumbnail: View {
    let chromaModel: ChromaModel
    let isShowingLockDots: Bool
    var grid: [[RGBColor]] {
        chromaModel.savedGrid
    }

    var body: some View {
        VStack(spacing: 0) {
            ForEach(grid.indices, id: \.self) { row in
                HStack(spacing: 0) {
                    ForEach(grid[row].indices, id: \.self) { column in
                        ZStack {
                            Color(rgbColor: grid[row][column])
                            if isShowingLockDots && chromaModel.lockedIndexes.contains(GridIndex(row: row, column: column)) {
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
}

struct ChromaThumbnail_Previews: PreviewProvider {
    static var previews: some View {
        ChromaThumbnail(chromaModel: .random(), isShowingLockDots: true)
    }
}
