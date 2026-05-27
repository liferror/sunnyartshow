import Foundation
import SwiftUI
import UIKit

@MainActor
final class GalleryStore: ObservableObject {
    @Published private(set) var artworks: [Artwork] = []

    private let fileManager = FileManager.default
    private let artworksFileName = "artworks.json"

    init() {
        load()
    }

    func addArtwork(
        title: String,
        createdAt: Date,
        note: String,
        imageData: Data
    ) throws {
        let fileName = "\(UUID().uuidString).jpg"
        let imageURL = imagesDirectory.appendingPathComponent(fileName)

        try imageData.write(to: imageURL, options: [.atomic])

        let artwork = Artwork(
            title: title.trimmingCharacters(in: .whitespacesAndNewlines),
            createdAt: createdAt,
            importedAt: .now,
            note: note.trimmingCharacters(in: .whitespacesAndNewlines),
            imageFileName: fileName
        )

        artworks.insert(artwork, at: 0)
        try save()
    }

    func deleteArtwork(_ artwork: Artwork) throws {
        artworks.removeAll { $0.id == artwork.id }

        let imageURL = imageURL(for: artwork)
        if fileManager.fileExists(atPath: imageURL.path()) {
            try fileManager.removeItem(at: imageURL)
        }

        try save()
    }

    func imageURL(for artwork: Artwork) -> URL {
        imagesDirectory.appendingPathComponent(artwork.imageFileName)
    }

    private var documentsDirectory: URL {
        fileManager.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }

    private var imagesDirectory: URL {
        let directory = documentsDirectory.appendingPathComponent("ArtworkImages", isDirectory: true)
        if !fileManager.fileExists(atPath: directory.path()) {
            try? fileManager.createDirectory(at: directory, withIntermediateDirectories: true)
        }
        return directory
    }

    private var artworksFileURL: URL {
        documentsDirectory.appendingPathComponent(artworksFileName)
    }

    private func load() {
        guard fileManager.fileExists(atPath: artworksFileURL.path()) else {
            artworks = []
            return
        }

        do {
            let data = try Data(contentsOf: artworksFileURL)
            artworks = try JSONDecoder.galleryDecoder.decode([Artwork].self, from: data)
        } catch {
            artworks = []
        }
    }

    private func save() throws {
        let data = try JSONEncoder.galleryEncoder.encode(artworks)
        try data.write(to: artworksFileURL, options: [.atomic])
    }
}

extension GalleryStore {
    static let preview: GalleryStore = {
        let store = GalleryStore()
        store.artworks = [
            Artwork(
                title: "蓝色旋律",
                createdAt: .now.addingTimeInterval(-86_400 * 30),
                importedAt: .now.addingTimeInterval(-86_400 * 25),
                note: "第一次尝试把海浪和星星画在一起。",
                imageFileName: ""
            ),
            Artwork(
                title: "暖暖的花园",
                createdAt: .now.addingTimeInterval(-86_400 * 5),
                importedAt: .now.addingTimeInterval(-86_400 * 3),
                note: "用很多圆点和花瓣做出春天的感觉。",
                imageFileName: ""
            )
        ]
        return store
    }()
}

private extension JSONDecoder {
    static let galleryDecoder: JSONDecoder = {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return decoder
    }()
}

private extension JSONEncoder {
    static let galleryEncoder: JSONEncoder = {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        return encoder
    }()
}
