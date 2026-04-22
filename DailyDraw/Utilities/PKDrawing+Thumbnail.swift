import PencilKit
import UIKit

extension PKDrawing {
    nonisolated func thumbnail(size: CGSize) -> UIImage {
        let rect = CGRect(origin: .zero, size: size)
        return image(from: rect, scale: 1.0)
    }
}
