import SwiftUI

struct ChromaThumbnail: View {
    let chromaModel: ChromaModel

    var body: some View {
        VStack(spacing: 0) {
            ForEach(chromaModel.savedGrid.indices, id: \.self) { row in
                HStack(spacing: 0) {
                    ForEach(chromaModel.savedGrid[row].indices, id: \.self) { column in
                        ZStack {
                            Color(rgbColor: chromaModel.savedGrid[row][column])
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
