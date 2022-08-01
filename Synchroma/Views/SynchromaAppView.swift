import SwiftUI

struct SynchromaAppView: View {
    @Environment(\.scenePhase) var scenePhase
    @StateObject private var viewModel = SynchromaAppViewModel()

    var body: some View {
        NavigationView {
            ZStack {
                Color.clear.ignoresSafeArea().background(.thinMaterial)
                if viewModel.savedChromas.isEmpty {
                    VStack(spacing: 40) {
                        newGridButton
                            .clipShape(RoundedRectangle(cornerRadius: 40))
                        noChromasLabel
                        Spacer()
                    }
                    .padding(.horizontal, 40)
                } else {
                    ScrollView {
                        levelSelectorGrid
                            .padding(.horizontal)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            .fullScreenCover(item: $viewModel.chromaPreview) { model in
                ChromaLevel(model: model, delegate: viewModel)
            }
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Image(viewModel.navBarImage)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                }
            }
            .onChange(of: scenePhase) { newValue in
                switch newValue {
                case .active: viewModel.appDidBecomeActive()
                default: viewModel.appDidBackground()
                }
            }
        }
    }

    private var noChromasLabel: some View {
        (Text("Looks like you haven't started any chromas yet. Tap ") +
         Text(Image(systemName: viewModel.newChromaImageName)) +
         Text(" to get started."))
        .font(.title)
        .multilineTextAlignment(.center)
        .padding()
    }

    private var newGridButton: some View {
        Image(systemName: viewModel.newChromaImageName)
            .resizable()
            .aspectRatio(contentMode: .fit)
            .foregroundColor(.primary)
            .padding()
            .background(.thinMaterial)
            .onTapGesture {
                viewModel.presentNewChroma()
            }
    }

    private var levelSelectorGrid: some View {
        VStack(alignment: .leading) {
            ForEach(viewModel.savedChromasCollection, id: \.self) { row in
                HStack {
                    ForEach(0 ..< viewModel.columns, id: \.self) { columnIndex in
                        Group {
                            if !row.indices.contains(columnIndex) {
                                Color.clear
                            } else if let model = row[columnIndex] {
                                ChromaThumbnail(grid: model.savedGrid)
                                    .overlay(RoundedRectangle(cornerRadius: viewModel.cellRadius)
                                        .stroke(lineWidth: 4)
                                        .foregroundColor(model.isCompleted ? .primary : .gray))
                                    .onTapGesture {
                                        viewModel.presentChroma(model)
                                    }
                            } else {
                                newGridButton
                            }
                        }
                        .clipShape(RoundedRectangle(cornerRadius: viewModel.cellRadius))
                    }
                }
            }
        }
        .aspectRatio(contentMode: .fit)
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        SynchromaAppView()
            .environment(\.colorScheme, .dark)
    }
}
