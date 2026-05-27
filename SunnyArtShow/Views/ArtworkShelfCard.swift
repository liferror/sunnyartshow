import SwiftUI

struct ArtworkShelfCard: View {
    let artwork: Artwork
    let imageURL: URL?
    let isSelected: Bool
    let depth: Double
    let namespace: Namespace.ID

    private let dateFormatter = DateFormatter.artworkCard

    var body: some View {
        ZStack(alignment: .topLeading) {
            topFace
                .offset(x: 12, y: -14)

            backBody
                .offset(x: 16, y: -8)

            frontBody

            trailingFace
                .offset(x: 0, y: -6)
        }
        .frame(height: 124)
        .rotation3DEffect(
            .degrees(-depth),
            axis: (x: 1, y: 0, z: 0),
            anchor: .top,
            perspective: 0.92
        )
        .offset(y: isSelected ? -8 : 0)
        .scaleEffect(x: isSelected ? 1.012 : 1, y: isSelected ? 1.045 : 1, anchor: .center)
        .shadow(color: .black.opacity(isSelected ? 0.34 : 0.18), radius: isSelected ? 28 : 18, y: isSelected ? 22 : 12)
        .shadow(color: Color(red: 0.27, green: 0.2, blue: 0.12).opacity(0.16), radius: 44, y: 28)
    }

    private var frontBody: some View {
        HStack(spacing: 0) {
            ArtworkImageView(imageURL: imageURL)
                .matchedGeometryEffect(id: "artwork-image-\(artwork.id)", in: namespace)
                .frame(width: 92, height: 108)
                .clipShape(
                    UnevenRoundedRectangle(
                        topLeadingRadius: 24,
                        bottomLeadingRadius: 24,
                        bottomTrailingRadius: 10,
                        topTrailingRadius: 10
                    )
                )
                .overlay(alignment: .trailing) {
                    LinearGradient(
                        colors: [.clear, .black.opacity(0.38)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                    .frame(width: 24)
                }

            VStack(alignment: .leading, spacing: 9) {
                Text(summaryLine)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.white.opacity(0.78))
                    .lineLimit(1)

                Text(artwork.title)
                    .matchedGeometryEffect(id: "artwork-title-\(artwork.id)", in: namespace)
                    .font(.title3.weight(.bold))
                    .fontDesign(.serif)
                    .foregroundStyle(.white)
                    .lineLimit(1)
            }
            .padding(.leading, 18)
            .padding(.trailing, 28)

            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, minHeight: 108, maxHeight: 108, alignment: .leading)
        .background(frontGradient)
        .overlay {
            RoundedRectangle(cornerRadius: 30, style: .continuous)
                .strokeBorder(.white.opacity(isSelected ? 0.82 : 0.5), lineWidth: 1)
        }
        .clipShape(RoundedRectangle(cornerRadius: 30, style: .continuous))
        .overlay(alignment: .leading) {
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .fill(.white.opacity(0.06))
                .frame(width: 1.5)
                .padding(.vertical, 16)
                .padding(.leading, 102)
        }
    }

    private var backBody: some View {
        RoundedRectangle(cornerRadius: 28, style: .continuous)
            .fill(
                LinearGradient(
                    colors: [
                        Color(red: 0.16, green: 0.14, blue: 0.13),
                        Color(red: 0.08, green: 0.08, blue: 0.09)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .frame(height: 104)
            .overlay(alignment: .bottom) {
                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .fill(Color.black.opacity(0.12))
                    .frame(height: 26)
                    .blur(radius: 14)
            }
    }

    private var topFace: some View {
        ExtrudedFaceShape()
            .fill(
                LinearGradient(
                    colors: [
                        Color(red: 0.55, green: 0.49, blue: 0.42),
                        Color(red: 0.25, green: 0.22, blue: 0.21)
                    ],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .frame(height: 18)
            .overlay {
                ExtrudedFaceShape()
                    .stroke(.white.opacity(0.18), lineWidth: 0.8)
            }
    }

    private var trailingFace: some View {
        HStack {
            Spacer()

            SideCutShape()
                .fill(
                    LinearGradient(
                        colors: [
                            Color(red: 0.18, green: 0.16, blue: 0.15),
                            Color(red: 0.05, green: 0.05, blue: 0.06)
                        ],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .frame(width: 22, height: 114)
                .overlay {
                    SideCutShape()
                        .stroke(.white.opacity(0.14), lineWidth: 0.8)
                }
        }
    }

    private var frontGradient: some ShapeStyle {
        LinearGradient(
            colors: [
                Color(red: 0.31, green: 0.27, blue: 0.24),
                Color(red: 0.18, green: 0.16, blue: 0.16),
                Color(red: 0.09, green: 0.09, blue: 0.1)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    private var summaryLine: String {
        "\(dateFormatter.string(from: artwork.createdAt)) ... \(artwork.title)"
    }
}

private struct ExtrudedFaceShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: 8, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.maxX - 16, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        path.addLine(to: CGPoint(x: 0, y: rect.minY))
        path.closeSubpath()
        return path
    }
}

private struct SideCutShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: 2, y: 10))
        path.addLine(to: CGPoint(x: rect.maxX, y: 0))
        path.addLine(to: CGPoint(x: rect.maxX - 2, y: rect.maxY - 8))
        path.addLine(to: CGPoint(x: 0, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

private extension DateFormatter {
    static let artworkCard: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "yyyy.MM.dd"
        return formatter
    }()
}
