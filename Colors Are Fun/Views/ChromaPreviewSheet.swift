import SwiftUI

struct ChromaPreviewSheet: View {
    let model: ChromaModel
    var body: some View {
        NavigationView {
            ChromaThumbnail(chromaModel: model, isShowingLockDots: true)
                .toolbar {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button {
                            // start the level
                        } label: {
                            Text("Solve this chroma")
                        }

                    }
                }
        }
        .environment(\.colorScheme, .dark)
    }
}

struct ChromaPreviewSheet_Previews: PreviewProvider {
    static var previews: some View {
        ChromaPreviewSheet(model: .random())
    }
}
