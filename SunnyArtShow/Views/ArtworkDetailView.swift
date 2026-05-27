import SwiftUI

struct ArtworkDetailView: View {
    let artwork: Artwork
    let imageURL: URL?
    let namespace: Namespace.ID
    let onClose: () -> Void
    let onDelete: () -> Void

    @State private var showingDeleteConfirmation = false
    @State private var hasAppeared = false

    private let dateFormatter = DateFormatter.artworkDetail

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                Color.black.opacity(hasAppeared ? 0.42 : 0)
                    .ignoresSafeArea()
                    .onTapGesture(perform: onClose)

                ScrollView(.vertical, showsIndicators: false) {
                    VStack(spacing: 0) {
                        capsuleHandle

                        HStack {
                            Button("返回", action: onClose)
                                .font(.headline.weight(.semibold))

                            Spacer()

                            if let imageURL {
                                ShareLink(
                                    item: imageURL,
                                    preview: SharePreview(artwork.title)
                                ) {
                                    Label("分享", systemImage: "square.and.arrow.up")
                                        .font(.headline.weight(.semibold))
                                }
                            }
                        }
                        .padding(.horizontal, 24)
                        .padding(.bottom, 16)

                        framedArtwork(maxHeight: min(geometry.size.height * 0.56, 520))
                            .padding(.horizontal, 20)

                        VStack(alignment: .leading, spacing: 10) {
                            Text(artwork.title)
                                .matchedGeometryEffect(id: "artwork-title-\(artwork.id)", in: namespace)
                                .font(.system(size: 34, weight: .bold, design: .serif))
                                .lineLimit(2)

                            Text(dateFormatter.string(from: artwork.createdAt))
                                .font(.title3.weight(.semibold))
                                .foregroundStyle(.primary.opacity(0.78))
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 24)
                        .padding(.top, 22)

                        VStack(alignment: .leading, spacing: 18) {
                            if !artwork.note.isEmpty {
                                Text(artwork.note)
                                    .font(.body.leading(.loose))
                                    .foregroundStyle(.primary.opacity(0.86))
                            }

                            Button(role: .destructive) {
                                showingDeleteConfirmation = true
                            } label: {
                                Label("删除这幅作品", systemImage: "trash")
                                    .frame(maxWidth: .infinity)
                            }
                            .buttonStyle(.bordered)
                            .padding(.top, 6)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 24)
                        .padding(.top, 14)
                        .padding(.bottom, 24)
                    }
                }
                .frame(maxWidth: 760, maxHeight: min(geometry.size.height - 36, 860))
                .background(cardSurface)
                .overlay {
                    RoundedRectangle(cornerRadius: 38, style: .continuous)
                        .strokeBorder(.white.opacity(0.64), lineWidth: 1)
                }
                .shadow(color: .black.opacity(0.28), radius: 42, y: 24)
                .shadow(color: Color(red: 0.4, green: 0.3, blue: 0.18).opacity(0.18), radius: 72, y: 36)
                .padding(.horizontal, 16)
                .padding(.vertical, 18)
                .scaleEffect(hasAppeared ? 1 : 0.94)
                .offset(y: hasAppeared ? 0 : 24)
                .onAppear {
                    withAnimation(.spring(response: 0.45, dampingFraction: 0.88)) {
                        hasAppeared = true
                    }
                }
            }
        }
        .confirmationDialog("确认删除这幅作品？", isPresented: $showingDeleteConfirmation) {
            Button("删除", role: .destructive, action: onDelete)
            Button("取消", role: .cancel) {}
        }
    }

    private func framedArtwork(maxHeight: CGFloat) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            Color(red: 0.58, green: 0.41, blue: 0.24),
                            Color(red: 0.35, green: 0.23, blue: 0.13)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay {
                    RoundedRectangle(cornerRadius: 28, style: .continuous)
                        .strokeBorder(.white.opacity(0.16), lineWidth: 1)
                }

            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(Color(red: 0.972, green: 0.953, blue: 0.928))
                .padding(14)

            ArtworkImageView(imageURL: imageURL)
                .matchedGeometryEffect(id: "artwork-image-\(artwork.id)", in: namespace)
                .scaledToFit()
                .padding(28)
        }
        .frame(maxWidth: .infinity)
        .frame(height: maxHeight)
        .shadow(color: .black.opacity(0.18), radius: 30, y: 20)
    }

    private var capsuleHandle: some View {
        Capsule()
            .fill(Color.white.opacity(0.78))
            .frame(width: 72, height: 6)
            .padding(.top, 10)
            .padding(.bottom, 18)
    }

    private var cardSurface: some View {
        RoundedRectangle(cornerRadius: 38, style: .continuous)
            .fill(
                LinearGradient(
                    colors: [
                        Color.white.opacity(0.95),
                        Color(red: 0.96, green: 0.95, blue: 0.92).opacity(0.98)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
    }
}

private extension DateFormatter {
    static let artworkDetail: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateStyle = .long
        return formatter
    }()
}
