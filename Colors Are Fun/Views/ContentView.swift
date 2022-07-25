//
//  ContentView.swift
//  Colors Are Fun
//
//  Created by Bre Meyer on 7/2/22.
//

import SwiftUI

struct ContentView: View {
    private struct Constants {
        static let columns = 5
        static let cellRadius: CGFloat = 20
    }

    @State private var savedChromas = [ChromaModel]()
    @State private var chromaPreview: ChromaModel?
    private var nextChroma = ChromaModel.random()

    private let newChromaImageName = "plus.square.dashed"
    private var savedChromasCollection: [[ChromaModel?]] {
        var modelsAndNil: [ChromaModel?] = savedChromas
        modelsAndNil.append(nil)
        return modelsAndNil.chunked(into: Constants.columns)
    }

    var body: some View {
        NavigationView {
            GeometryReader { geo in
                ZStack {
                    ScrollView {
                        levelSelectorGrid(width: geo.size.width)
                            .padding(.horizontal)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)

                    if savedChromas.isEmpty {
                        noChromasLabel
                    }
                }
                .background(.thinMaterial)
            }
            .sheet(item: $chromaPreview) { model in
                ChromaPreviewSheet(model: model)
            }
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Image("SynchromaLogo")
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                }
            }
            .onAppear {
                for _ in 0 ..< 100 {
                    savedChromas.append(.random())
                }
            }
        }
    }

    private var noChromasLabel: some View {
        (Text("Looks like you haven't completed any chromas yet. Tap ") +
        Text(Image(systemName: newChromaImageName)) +
        Text(" to get started"))
        .font(.title)
        .multilineTextAlignment(.center)
        .padding()
    }

    private var newGridButton: some View {
        Image(systemName: newChromaImageName)
            .resizable()
            .aspectRatio(contentMode: .fit)
            .foregroundColor(.primary)
            .padding()
            .background(.thinMaterial)
            .onTapGesture {
                chromaPreview = nextChroma
            }
    }

    private func levelSelectorGrid(width: CGFloat) -> some View {
        VStack {
            ForEach(savedChromasCollection, id: \.self) { row in
                HStack {
                    ForEach(row, id: \.self) { chromaModel in
                        Group {
                            if let model = chromaModel {
                                ChromaThumbnail(chromaModel: model, isShowingLockDots: false)
                                    .onTapGesture {
                                        chromaPreview = model
                                    }
                            }
                            else {
                                newGridButton
                            }
                        }
                        .frame(width: width / CGFloat(Constants.columns))
                        .aspectRatio(contentMode: .fit)
                        .clipShape(RoundedRectangle(cornerRadius: Constants.cellRadius))
                    }
                }
            }
        }
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
            .environment(\.colorScheme, .dark)
    }
}
