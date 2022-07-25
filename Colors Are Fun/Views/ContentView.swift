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
        if nextChroma.colorStops == savedChromas.first?.colorStops {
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

struct ContentView: View {

    @StateObject private var viewModel = SynchromaAppViewModel()

    var body: some View {
        NavigationView {
            ZStack {
                Color.clear.ignoresSafeArea().background(.thinMaterial)
                if viewModel.savedChromas.isEmpty {
                    VStack {
                        newGridButton
                            .clipShape(RoundedRectangle(cornerRadius: viewModel.constants.cellRadius))
                            .padding(.horizontal, 40)
                        noChromasLabel
                        Spacer()
                    }
                } else {
                    ScrollView {
                        levelSelectorGrid()
                            .padding(.horizontal)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            .fullScreenCover(item: $viewModel.chromaPreview) { model in
                ChromaPreviewSheet(model: model, delegate: viewModel)
            }
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Image("SynchromaLogo")
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                }
            }
        }
    }

    private var noChromasLabel: some View {
        (Text("Looks like you haven't completed any chromas yet. Tap ") +
         Text(Image(systemName: viewModel.constants.newChromaImageName)) +
         Text(" to get started"))
        .font(.title)
        .multilineTextAlignment(.center)
        .padding()
    }

    private var newGridButton: some View {
        Image(systemName: viewModel.constants.newChromaImageName)
            .resizable()
            .aspectRatio(contentMode: .fit)
            .foregroundColor(.primary)
            .padding()
            .background(.thinMaterial)
            .onTapGesture {
                viewModel.presentNewChroma()
            }
    }

    private func levelSelectorGrid() -> some View {
        VStack(alignment: .leading) {
            ForEach(viewModel.savedChromasCollection, id: \.self) { row in
                HStack {
                    ForEach(row, id: \.self) { chromaModel in
                        Group {
                            if let model = chromaModel {
                                ChromaThumbnail(chromaModel: model)
                                    .onTapGesture {
                                        viewModel.presentChroma(model)
                                    }
                            }
                            else {
                                newGridButton
                            }
                        }
                        .clipShape(RoundedRectangle(cornerRadius: viewModel.constants.cellRadius))
                    }
                }
            }
        }
        .aspectRatio(contentMode: .fit)
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
            .environment(\.colorScheme, .dark)
    }
}
