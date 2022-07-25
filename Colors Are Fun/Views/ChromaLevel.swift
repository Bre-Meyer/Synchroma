import SwiftUI

struct ChromaLevel: View {
    private struct Constants {
        static let solvingTransitionDuration: CGFloat = 1
    }
    @Environment(\.dismiss) var dismiss
    let model: ChromaModel
    @ObservedObject var viewModel: ChromaLevelViewModel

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
        .alert("", isPresented: $viewModel.isPresentingAlert, presenting: viewModel.alertType, actions: { alertType in
            switch alertType {
            case .options:
                Button("Delete chroma", role: .destructive) {
                    viewModel.deleteChroma()
                }
                Button("Restart") {
                    viewModel.restartLevel()
                }
                Button("Save and exit") {
                    viewModel.saveAndExit()
                }
                Button("Exit without saving") {
                    viewModel.exitWithoutSaving()
                }
                Button("Cancel", role: .cancel) { }
            case .completion:
                Button("Save and exit", role: .cancel) {
                    viewModel.saveAndExit()
                }
            }
        }, message: { alertType in
            switch alertType {
            case .options:
                Text("Moves made: \(viewModel.moves)")
            case .completion:
                Text("Congratualations! You solved the chroma!\nMoves made: \(viewModel.moves)")
            }
        })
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
            Image(systemName: "chevron.down.square")
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(maxHeight: 40)
                .foregroundColor(.primary)
        }

    }

    private var previewMenu: some View {
        let primaryButtonText: String = {
            if viewModel.gridModel.isStarted {
                if viewModel.gridModel.isCompleted {
                    return "Play again"
                } else {
                    return "Continue"
                }
            }
            return "Play"
        }()
        let descriptionText: String = {
            if viewModel.gridModel.isStarted {
                if viewModel.gridModel.isCompleted {
                    return "You've completed this chroma!"
                } else {
                    return "You've started this chroma, but you haven't completed it yet."
                }
            }
            return "This is a new chroma!"
        }()
        return VStack(spacing: 20) {
            Text(descriptionText)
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
                    } else {
                        self.viewModel.continueLevel()
                    }
                }
            } label: {
                buttonLabel(primaryButtonText)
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
    static let viewModel = SynchromaAppViewModel()
    static var previews: some View {
        ChromaLevel(model: .random(), delegate: viewModel)
    }
}
