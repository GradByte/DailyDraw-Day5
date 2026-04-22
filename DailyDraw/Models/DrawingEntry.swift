import Foundation

struct DrawingEntry: Identifiable, Hashable {
    let id: String
    let date: Date
    let pkDrawingData: Data
    let thumbnailPath: URL?

    init(date: Date, pkDrawingData: Data, thumbnailPath: URL?) {
        self.id = date.isoDateKey
        self.date = date
        self.pkDrawingData = pkDrawingData
        self.thumbnailPath = thumbnailPath
    }
}
