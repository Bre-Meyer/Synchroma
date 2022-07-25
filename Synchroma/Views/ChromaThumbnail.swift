import SwiftUI

struct ChromaThumbnail: View {
    let chromaModel: ChromaModel
    var grid: [[RGBColor?]] {
        chromaModel.savedGrid
    }

    var body: some View {
        VStack(spacing: 0) {
            ForEach(grid.indices, id: \.self) { row in
                HStack(spacing: 0) {
                    ForEach(grid[row].indices, id: \.self) { column in
                        ZStack {
                            Color(rgbColor: grid[row][column])
                        }
                    }
                }
            }
        }
        .aspectRatio(contentMode: .fit)
    }
}

struct ChromaThumbnail_Previews: PreviewProvider {
    static var previews: some View {
        ChromaThumbnail(chromaModel: .random())
    }
}
