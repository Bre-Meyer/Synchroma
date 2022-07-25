import SwiftUI

struct ChromaPreviewSheet: View {
    @Environment(\.dismiss) var dismiss
    @State var isSolving = false
    let model: ChromaModel
    let viewModel: ChromaLevelViewModel

    init(model: ChromaModel) {
        self.model = model
        viewModel = ChromaLevelViewModel(model)
    }

    var body: some View {
        ZStack {
                ChromaLevelView(viewModel: viewModel)
                    .opacity(isSolving ? 1 : 0)
                previewMenu
                    .opacity(!isSolving ? 1 : 0)
        }
        .ignoresSafeArea()
        .background(.thinMaterial)
        .background(.background)
        .environment(\.colorScheme, .dark)
    }

    private var previewMenu: some View {
        VStack(spacing: 20) {
            ChromaThumbnail(chromaModel: model, isShowingLockDots: false)
                .frame(maxHeight: .infinity, alignment: .top)
            Button {
                withAnimation(.easeInOut(duration: 0.7)) {
                    isSolving.toggle()
                }
            } label: {
                buttonLabel("Solve chroma")
            }
            Button {
                dismiss()
            } label: {
                buttonLabel("Back")
            }
            Spacer()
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
