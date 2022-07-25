import SwiftUI

class SynchromaAppViewModel: ObservableObject {
    struct Constants {
        let columns = 3
        let cellRadius: CGFloat = 20
        let newChromaImageName = "plus.square.dashed"
    }
    let constants = Constants()

    @Published var savedChromas = [ChromaModel]()
    @Published var chromaPreview: ChromaModel?
    @Published var nextChroma = ChromaModel.random()
    @Published var selectedIndex: Int?

    var savedChromasCollection: [[ChromaModel?]] {
        var modelsAndNil: [ChromaModel?] = savedChromas
        modelsAndNil.insert(nil, at: 0)
        return modelsAndNil.chunked(into: constants.columns)
    }

    func presentNewChroma() {
        if savedChromas.contains(where: { $0.colorStops == nextChroma.colorStops }) {
            nextChroma = .random()
        }
        chromaPreview = nextChroma
    }

    func presentChroma(_ model: ChromaModel) {
        selectedIndex = savedChromas.firstIndex(of: model)
        chromaPreview = model
    }
}

extension SynchromaAppViewModel: ChromaLevelDelegate {
    func saveChroma(_ model: ChromaModel) {
        if let selectedIndex = selectedIndex {
            savedChromas[selectedIndex] = model
        } else {
            savedChromas.insert(model, at: 0)
        }
    }
}
