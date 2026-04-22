import Foundation
import PencilKit
import UIKit

actor DrawingStore {
    static let shared = DrawingStore()

    private let fileManager = FileManager.default
    private let calendar = Calendar.current
    private let drawingsDirectory: URL
    private let thumbnailsDirectory: URL
    private let thumbnailCache = NSCache<NSString, UIImage>()

    init() {
        let documents = fileManager.urls(for: .documentDirectory, in: .userDomainMask).first!
        drawingsDirectory = documents.appendingPathComponent("drawings", isDirectory: true)
        thumbnailsDirectory = drawingsDirectory.appendingPathComponent("thumbnails", isDirectory: true)
        try? fileManager.createDirectory(at: drawingsDirectory, withIntermediateDirectories: true)
        try? fileManager.createDirectory(at: thumbnailsDirectory, withIntermediateDirectories: true)
    }

    func save(_ drawing: PKDrawing, for date: Date) throws {
        let key = date.isoDateKey
        let drawingURL = drawingURL(for: key)
        let thumbnailURL = thumbnailURL(for: key)

        let drawingData = drawing.dataRepresentation()
        try drawingData.write(to: drawingURL, options: .atomic)

        let image = drawing.thumbnail(size: CGSize(width: 320, height: 320))
        guard let jpegData = image.jpegData(compressionQuality: 0.75) else {
            throw CocoaError(.coderInvalidValue)
        }

        try jpegData.write(to: thumbnailURL, options: .atomic)
        thumbnailCache.setObject(image, forKey: key as NSString)
    }

    func load(for date: Date) throws -> PKDrawing? {
        let key = date.isoDateKey
        let url = drawingURL(for: key)
        guard fileManager.fileExists(atPath: url.path) else { return nil }
        let data = try Data(contentsOf: url)
        return try PKDrawing(data: data)
    }

    func thumbnail(for date: Date) -> UIImage? {
        let key = date.isoDateKey
        if let cached = thumbnailCache.object(forKey: key as NSString) {
            return cached
        }

        let url = thumbnailURL(for: key)
        guard let data = try? Data(contentsOf: url), let image = UIImage(data: data) else {
            return nil
        }
        thumbnailCache.setObject(image, forKey: key as NSString)
        return image
    }

    func allDates() -> [Date] {
        guard let files = try? fileManager.contentsOfDirectory(at: drawingsDirectory, includingPropertiesForKeys: nil) else {
            return []
        }

        return files
            .filter { $0.pathExtension == "drawing" }
            .compactMap { url in
                let key = url.deletingPathExtension().lastPathComponent
                return date(from: key)
            }
            .sorted()
    }

    private func date(from key: String) -> Date? {
        let parts = key.split(separator: "-").compactMap { Int($0) }
        guard parts.count == 3 else { return nil }
        let components = DateComponents(year: parts[0], month: parts[1], day: parts[2])
        return calendar.date(from: components)
    }

    private func drawingURL(for key: String) -> URL {
        drawingsDirectory.appendingPathComponent("\(key).drawing")
    }

    private func thumbnailURL(for key: String) -> URL {
        thumbnailsDirectory.appendingPathComponent("\(key).jpg")
    }
}
