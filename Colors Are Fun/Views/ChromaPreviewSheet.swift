import SwiftUI

struct ChromaPreviewSheet: View {
    @Environment(\.dismiss) var dismiss
    let model: ChromaModel
    var body: some View {
        VStack(spacing: 20) {
            ChromaThumbnail(chromaModel: model, isShowingLockDots: false)
                .frame(maxHeight: .infinity, alignment: .top)
            Button {
                // go to play level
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
        .ignoresSafeArea()
        .background(.thinMaterial)
        .background(.background)
        .environment(\.colorScheme, .dark)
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
