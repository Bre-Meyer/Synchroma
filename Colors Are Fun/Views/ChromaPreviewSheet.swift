import SwiftUI

struct ChromaPreviewSheet: View {
    private struct Constants {
        static let solvingTransitionDuration: CGFloat = 1
    }
    @Environment(\.dismiss) var dismiss
    let model: ChromaModel
    @ObservedObject var viewModel: ChromaLevelViewModel

    init(model: ChromaModel) {
        self.model = model
        viewModel = ChromaLevelViewModel(model)
    }

    var body: some View {
        VStack(alignment: .trailing) {
            if viewModel.isSolving {
                optionsButton
                    .padding(.horizontal, 20)
                    .padding(.bottom, 40)
            }
            ChromaLevelView(viewModel: viewModel)
                .frame(maxHeight: .infinity, alignment: .top)
            if !viewModel.isSolving {
                previewMenu
                    .padding(.bottom, 40)
            }
        }
        .background(.thinMaterial)
        .background(.background)
        .environment(\.colorScheme, .dark)
    }

    private var optionsButton: some View {
        Button {
            // open options menu
        } label: {
            Image(systemName: "chevron.down.square")
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(maxHeight: 40)
                .foregroundColor(.primary)
        }

    }

    private var previewMenu: some View {
        VStack(spacing: 20) {
            Button {
                withAnimation(.easeInOut(duration: Constants.solvingTransitionDuration)) {
                    viewModel.isSolving.toggle()
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + Constants.solvingTransitionDuration) {
                    self.viewModel.shuffleGrid()
                }
            } label: {
                buttonLabel("Solve chroma")
            }
            Button {
                dismiss()
            } label: {
                buttonLabel("Back")
            }
        }
    }

    private func buttonLabel(_ text: String) -> some View {
        Text(text)
            .font(.title)
            .foregroundColor(.primary)
            .padding()
            .frame(maxWidth: .infinity)
            .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 10))
            .padding(.horizontal)
    }
}

struct ChromaPreviewSheet_Previews: PreviewProvider {
    static var previews: some View {
        ChromaPreviewSheet(model: .random())
    }
}
