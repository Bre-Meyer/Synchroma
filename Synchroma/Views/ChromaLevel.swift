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
            if viewModel.isSolving {
                optionsButton
                    .padding(.horizontal, 20)
                    .padding(.bottom, 40)
                    .opacity(viewModel.isActive ? 1 : 0)
            }
            ChromaGrid(viewModel: viewModel)
                .frame(maxHeight: .infinity, alignment: .top)
            if !viewModel.isSolving {
                previewMenu
                    .padding(.bottom, 40)
            }
        }
        .alert("",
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

    private var optionsButton: some View {
        Button {
            viewModel.openOptions()
        } label: {
            Image(systemName: Constants.optionMenuIcon)
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(maxHeight: 40)
                .foregroundColor(.primary)
        }

    }

    private var previewMenu: some View {
        VStack(spacing: 20) {
            Text(viewModel.descriptionText)
                .multilineTextAlignment(.center)
            if viewModel.gridModel.isStarted {
                Text("Moves made: \(viewModel.moves)")
            }
            Button {
                withAnimation(.easeInOut(duration: Constants.solvingTransitionDuration)) {
                    viewModel.isSolving.toggle()
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + Constants.solvingTransitionDuration) {
                    if !self.viewModel.gridModel.isStarted {
                        self.viewModel.startLevel()
                    } else if self.viewModel.isComplete{
                        self.viewModel.restartLevel()
                    } else {
                        self.viewModel.continueLevel()
                    }
                }
            } label: {
                buttonLabel(viewModel.primaryButtonText)
            }
            Button {
                dismiss()
            } label: {
                buttonLabel(Constants.backButtonText)
            }
            Button(Constants.deleteButtonText, role: .destructive) {
                viewModel.openDeleteDialogue()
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
