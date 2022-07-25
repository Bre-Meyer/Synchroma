import SwiftUI

struct ChromaLevel: View {
    private struct Constants {
        static let solvingTransitionDuration: CGFloat = 1
        static let optionMenuIcon = "chevron.down.square"
        static let backButtonText = "Back"
        static let deleteButtonText = "Delete"
    }

    @Environment(\.dismiss) var dismiss
    @ObservedObject var viewModel: ChromaLevelViewModel

    private let model: ChromaModel

    init(model: ChromaModel, delegate: ChromaLevelDelegate) {
        self.model = model
        viewModel = ChromaLevelViewModel(model, delegate: delegate)
    }

    var body: some View {
        VStack(alignment: .trailing) {
            if viewModel.isInPlayState {
                levelOptionsButton
                    .padding(.horizontal, 20)
                    .padding(.bottom, 40)
                    .opacity(viewModel.isDoneAnimating ? 1 : 0)
            }
            ChromaGrid(viewModel: viewModel)
                .frame(maxHeight: .infinity, alignment: .top)
            if !viewModel.isInPlayState {
                previewOptionsMenu
                    .padding(.bottom, 40)
            }
        }
        .alert(viewModel.alertType.rawValue.capitalized,
               isPresented: $viewModel.isPresentingAlert,
               presenting: viewModel.alertType,
               actions: viewModel.alertActions,
               message: viewModel.alertMessage)
        .background(.thinMaterial)
        .background(.background)
        .environment(\.colorScheme, .dark)
        .onChange(of: viewModel.shouldDismiss) { shouldDismiss in
            if shouldDismiss {
                dismiss()
            }
        }
    }

    private var levelOptionsButton: some View {
        Button {
            viewModel.optionsButtonTapped()
        } label: {
            Image(systemName: Constants.optionMenuIcon)
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(maxHeight: 40)
                .foregroundColor(.primary)
        }

    }

    private var previewOptionsMenu: some View {
        VStack(spacing: 20) {
            Text(viewModel.descriptionText)
                .multilineTextAlignment(.center)
            if viewModel.gridModel.isStarted {
                Text("Moves made: \(viewModel.moves)")
            }
            Button {
                viewModel.primaryButtonTapped()
            } label: {
                buttonLabel(viewModel.primaryButtonText)
            }
            Button {
                viewModel.backButtonTapped()
            } label: {
                buttonLabel(Constants.backButtonText)
            }
            Button(Constants.deleteButtonText, role: .destructive) {
                viewModel.deleteButtonTapped()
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
    static let viewModel = SynchromaAppViewModel()
    static var previews: some View {
        ChromaLevel(model: .random(), delegate: viewModel)
    }
}
