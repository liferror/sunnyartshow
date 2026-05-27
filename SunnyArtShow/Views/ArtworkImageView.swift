import SwiftUI
import UIKit

struct ArtworkImageView: View {
    let imageURL: URL?

    var body: some View {
        Group {
            if let imageURL, let uiImage = UIImage(contentsOfFile: imageURL.path()) {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFill()
            } else {
                LinearGradient(
                    colors: [
                        Color(red: 0.95, green: 0.87, blue: 0.73),
                        Color(red: 0.71, green: 0.81, blue: 0.88)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .overlay {
                    Image(systemName: "photo.artframe")
                        .font(.system(size: 40, weight: .light))
                        .foregroundStyle(.white.opacity(0.9))
                }
            }
        }
    }
}

struct ArtworkSquareThumbnailView: View {
    let imageURL: URL?
    let cornerRadius: CGFloat

    var body: some View {
        GeometryReader { geometry in
            let side = min(geometry.size.width, geometry.size.height)

            Group {
                if let imageURL, let uiImage = UIImage(contentsOfFile: imageURL.path()) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .scaledToFill()
                        .frame(width: side, height: side)
                } else {
                    LinearGradient(
                        colors: [
                            Color(red: 0.95, green: 0.87, blue: 0.73),
                            Color(red: 0.71, green: 0.81, blue: 0.88)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                    .frame(width: side, height: side)
                    .overlay {
                        Image(systemName: "photo.artframe")
                            .font(.system(size: min(side * 0.28, 40), weight: .light))
                            .foregroundStyle(.white.opacity(0.9))
                    }
                }
            }
            .frame(width: side, height: side)
            .clipped()
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .position(x: geometry.size.width / 2, y: geometry.size.height / 2)
        }
    }
}
