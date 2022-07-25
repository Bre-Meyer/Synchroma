//
//  ContentView.swift
//  Colors Are Fun
//
//  Created by Bre Meyer on 7/2/22.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        NavigationView {
            newGridButton
                .toolbar {
                    ToolbarItem(placement: .principal) {
                        Image("SynchromaLogo")
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                    }
                }
        }
        .environment(\.colorScheme, .dark)
    }

    private var newGridButton: some View {
        NavigationLink {
            ColorGridView()
        } label: {
            Image(systemName: "plus.square.dashed")
                .resizable()
                .aspectRatio(contentMode: .fit)
                .foregroundColor(.primary)
        }
        .padding(40)
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 20))
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
