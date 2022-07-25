//
//  ContentView.swift
//  Colors Are Fun
//
//  Created by Bre Meyer on 7/2/22.
//

import SwiftUI

struct ContentView: View {
    @State private var savedGridModels = [ColorGridModel]()
    @State private var nextGridModel: ColorGridModel?

    private let columns = 5
    private let newChromaImageName = "plus.square.dashed"
    private var chunkedModels: [[ColorGridModel?]] {
        var modelsAndNil: [ColorGridModel?] = savedGridModels
        modelsAndNil.append(nil)
        return modelsAndNil.chunked(into: columns)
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

                    if savedGridModels.isEmpty {
                        noChromasLabel
                    }
                }
                .background(.thinMaterial)
            }
            .sheet(item: $nextGridModel) { model in
                ColorGridView()
                    .background(.background)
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
            .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 20))
            .onTapGesture {
                nextGridModel = ColorGridModel.random()
            }
    }

    private func levelSelectorGrid(width: CGFloat) -> some View {
        VStack {
            ForEach(chunkedModels, id: \.self) { row in
                HStack {
                    ForEach(row, id: \.self) { cell in
                        Group {
                            if let cell = cell {
                                Color.blue
                            }
                            else {
                                newGridButton
                            }
                        }
                        .frame(width: width / CGFloat(columns))
                        .aspectRatio(contentMode: .fit)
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
