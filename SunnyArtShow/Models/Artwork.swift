import Foundation

struct Artwork: Identifiable, Codable, Equatable {
    let id: UUID
    var title: String
    var createdAt: Date
    var importedAt: Date
    var note: String
    var imageFileName: String

    init(
        id: UUID = UUID(),
        title: String,
        createdAt: Date,
        importedAt: Date = .now,
        note: String,
        imageFileName: String
    ) {
        self.id = id
        self.title = title
        self.createdAt = createdAt
        self.importedAt = importedAt
        self.note = note
        self.imageFileName = imageFileName
    }
}
