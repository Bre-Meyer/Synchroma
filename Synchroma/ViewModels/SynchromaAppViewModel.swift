import SwiftUI

class SynchromaAppViewModel: ObservableObject {
    struct Constants {
        let columns = 3
        let cellRadius: CGFloat = 20
        let newChromaImageName = "plus.square.dashed"
    }
    let constants = Constants()

    @AppStorage("savedChromaData") var savedChromaData = Data()
    @AppStorage("nextChromaData") var nextChromaData = Data()

    @Published var savedChromas = [ChromaModel]()
    @Published var nextChroma = ChromaModel.random()

    @Published var chromaPreview: ChromaModel?
    @Published var selectedIndex: Int?

    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    var savedChromasCollection: [[ChromaModel?]] {
        var modelsAndNil: [ChromaModel?] = savedChromas
        modelsAndNil.insert(nil, at: 0)
        return modelsAndNil.chunked(into: constants.columns)
    }

    func appDidBackground() {
        saveData()
    }

    func appDidBecomeActive() {
        loadData()
    }

    func presentNewChroma() {
        if savedChromas.contains(where: { $0.colorStops == nextChroma.colorStops }) {
            nextChroma = .random()
            saveData()
        }
        chromaPreview = nextChroma
    }

    func presentChroma(_ model: ChromaModel) {
        selectedIndex = savedChromas.firstIndex(of: model)
        chromaPreview = model
    }

    private func saveData() {
        guard let savedChromas = try? encoder.encode(savedChromas),
              let nextChroma = try? encoder.encode(nextChroma)
        else { return }
        savedChromaData = savedChromas
        nextChromaData = nextChroma
    }

    private func loadData() {
        guard let savedChromas = try? decoder.decode([ChromaModel].self, from: savedChromaData),
              let nextChroma = try? decoder.decode(ChromaModel.self, from: nextChromaData)
        else { return }
        self.savedChromas = savedChromas
        self.nextChroma = nextChroma
    }
}

extension SynchromaAppViewModel: ChromaLevelDelegate {
    func saveChroma(_ model: ChromaModel, completion: @escaping () -> Void) {
        if let selectedIndex = selectedIndex {
            savedChromas[selectedIndex] = model
        } else {
            savedChromas.insert(model, at: 0)
        }
        saveData()
        completion()
    }

    func deleteChroma(_ model: ChromaModel) {
        if let selectedIndex = selectedIndex {
            savedChromas.remove(at: selectedIndex)
            self.selectedIndex = nil
        } else if let index = savedChromas.firstIndex(where: { $0.colorStops == model.colorStops }) {
            savedChromas.remove(at: index)
        } else {
            nextChroma = .random()
        }
        saveData()
    }
}
