//
//  ContentView.swift
//  Colors Are Fun
//
//  Created by Bre Meyer on 7/2/22.
//

import SwiftUI

struct ContentView: View {
    private struct Constants {
        static let columns = 3
        static let cellRadius: CGFloat = 20
        static let newChromaImageName = "plus.square.dashed"
    }

    @State private var savedChromas = [ChromaModel]()
    @State private var chromaPreview: ChromaModel?
    @State private var nextChroma = ChromaModel.random()

    private var savedChromasCollection: [[ChromaModel?]] {
        var modelsAndNil: [ChromaModel?] = savedChromas
        modelsAndNil.insert(nil, at: 0)
        return modelsAndNil.chunked(into: Constants.columns)
    }

    var body: some View {
        NavigationView {
            ZStack {
                Color.clear.ignoresSafeArea().background(.thinMaterial)
                if savedChromas.isEmpty {
                    VStack {
                        newGridButton
                            .clipShape(RoundedRectangle(cornerRadius: Constants.cellRadius))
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
            .fullScreenCover(item: $chromaPreview) { model in
                ChromaPreviewSheet(model: model)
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
         Text(Image(systemName: Constants.newChromaImageName)) +
         Text(" to get started"))
        .font(.title)
        .multilineTextAlignment(.center)
        .padding()
    }

    private var newGridButton: some View {
        Image(systemName: Constants.newChromaImageName)
            .resizable()
            .aspectRatio(contentMode: .fit)
            .foregroundColor(.primary)
            .padding()
            .background(.thinMaterial)
            .onTapGesture {
                if nextChroma == savedChromas.first {
                    nextChroma = .random()
                }
                chromaPreview = nextChroma
            }
    }

    private func levelSelectorGrid() -> some View {
        VStack(alignment: .leading) {
            ForEach(savedChromasCollection, id: \.self) { row in
                HStack {
                    ForEach(row, id: \.self) { chromaModel in
                        Group {
                            if let model = chromaModel {
                                ChromaThumbnail(chromaModel: model)
                                    .onTapGesture {
                                        chromaPreview = model
                                    }
                            }
                            else {
                                newGridButton
                            }
                        }
                        .clipShape(RoundedRectangle(cornerRadius: Constants.cellRadius))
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
