import Foundation
import Combine
import PencilKit
import SwiftUI
import UIKit

@MainActor
final class CanvasViewModel: ObservableObject {
    @Published var drawing = PKDrawing()
    @Published var selectedDate: Date
    @Published var isReadOnly = false

    private let store: DrawingStore
    private var saveTask: Task<Void, Never>?

    init(date: Date = Date(), isReadOnly: Bool = false, store: DrawingStore = .shared) {
        self.selectedDate = date
        self.isReadOnly = isReadOnly
        self.store = store
    }

    func loadDrawing() async {
        do {
            drawing = try await store.load(for: selectedDate) ?? PKDrawing()
        } catch {
            drawing = PKDrawing()
        }
    }

    func handleDrawingChanged(_ updatedDrawing: PKDrawing) {
        drawing = updatedDrawing
        guard !isReadOnly else { return }
        scheduleAutosave(for: updatedDrawing)
    }

    func persistCurrentDrawing() {
        guard !isReadOnly else { return }
        let currentDrawing = drawing
        let currentDate = selectedDate

        Task {
            try? await store.save(currentDrawing, for: currentDate)
        }
    }

    private func scheduleAutosave(for drawing: PKDrawing) {
        let currentDate = selectedDate
        saveTask?.cancel()
        saveTask = Task {
            try? await Task.sleep(for: .milliseconds(250))
            try? await store.save(drawing, for: currentDate)
        }
    }
}
