import PencilKit
import SwiftUI
import UIKit

struct CanvasView: UIViewRepresentable {
    @Binding var drawing: PKDrawing
    let isEditable: Bool
    let onDrawingChanged: (PKDrawing) -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator(drawing: $drawing, onDrawingChanged: onDrawingChanged)
    }

    func makeUIView(context: Context) -> PKCanvasView {
        let canvas = PKCanvasView()
        canvas.delegate = context.coordinator
        canvas.drawing = drawing
        canvas.isOpaque = false
        canvas.backgroundColor = .clear
        canvas.drawingPolicy = .anyInput
        canvas.isUserInteractionEnabled = isEditable
        canvas.tool = PKInkingTool(.pen, color: .black, width: 5)
        context.coordinator.canvasView = canvas

        context.coordinator.configureToolPickerIfNeeded(isEditable: isEditable)

        return canvas
    }

    func updateUIView(_ uiView: PKCanvasView, context: Context) {
        context.coordinator.drawing = $drawing
        context.coordinator.onDrawingChanged = onDrawingChanged
        uiView.isUserInteractionEnabled = isEditable
        context.coordinator.configureToolPickerIfNeeded(isEditable: isEditable)
        if uiView.drawing != drawing {
            uiView.drawing = drawing
        }
    }

    final class Coordinator: NSObject, PKCanvasViewDelegate {
        var drawing: Binding<PKDrawing>
        var onDrawingChanged: (PKDrawing) -> Void
        weak var canvasView: PKCanvasView?
        private var toolPicker: PKToolPicker?

        init(drawing: Binding<PKDrawing>, onDrawingChanged: @escaping (PKDrawing) -> Void) {
            self.drawing = drawing
            self.onDrawingChanged = onDrawingChanged
        }

        func canvasViewDrawingDidChange(_ canvasView: PKCanvasView) {
            drawing.wrappedValue = canvasView.drawing
            onDrawingChanged(canvasView.drawing)
        }

        func configureToolPickerIfNeeded(isEditable: Bool) {
            guard let canvasView else { return }

            guard isEditable else {
                toolPicker?.setVisible(false, forFirstResponder: canvasView)
                canvasView.resignFirstResponder()
                return
            }

            DispatchQueue.main.async { [weak self] in
                guard let self else { return }
                guard let canvasView = self.canvasView else { return }
                guard let window = canvasView.window else { return }

                let picker = PKToolPicker.shared(for: window) ?? PKToolPicker()
                self.toolPicker = picker
                picker.addObserver(canvasView)
                picker.setVisible(true, forFirstResponder: canvasView)
                canvasView.becomeFirstResponder()
            }
        }
    }
}
