import SwiftUI
import PencilKit

struct DrawingDetailView: View {
    let date: Date
    let isReadOnly: Bool
    var onDismiss: (() -> Void)?

    @StateObject private var viewModel: CanvasViewModel

    init(date: Date, isReadOnly: Bool, onDismiss: (() -> Void)? = nil) {
        self.date = date
        self.isReadOnly = isReadOnly
        self.onDismiss = onDismiss
        _viewModel = StateObject(wrappedValue: CanvasViewModel(date: date, isReadOnly: isReadOnly))
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            (colorSchemeIsDark ? Color.black.opacity(0.92) : Color.white)
                .ignoresSafeArea()

            CanvasView(drawing: $viewModel.drawing, isEditable: !viewModel.isReadOnly) { drawing in
                viewModel.handleDrawingChanged(drawing)
            }
            .ignoresSafeArea()

            if shouldShowBottomPill {
                bottomPill
            }
        }
        .task { await viewModel.loadDrawing() }
        .navigationTitle(Text(date, format: Date.FormatStyle().month(.wide).day().year()))
        .navigationBarTitleDisplayMode(.inline)
        .onDisappear {
            viewModel.persistCurrentDrawing()
            onDismiss?()
        }
    }

    @Environment(\.colorScheme) private var colorScheme
    private var colorSchemeIsDark: Bool { colorScheme == .dark }
    private var shouldShowBottomPill: Bool { UIDevice.current.userInterfaceIdiom != .phone }

    private var bottomPill: some View {
        HStack(spacing: 10) {
            Image(systemName: viewModel.isReadOnly ? "eye" : "pencil.and.scribble")
            Text(viewModel.isReadOnly ? "Read-only" : "Editing")
                .font(.subheadline.weight(.medium))
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 10)
        .background(.ultraThinMaterial, in: Capsule())
        .glassEffect(.regular, in: Capsule())
        .padding(.bottom, 20)
    }
}
