import SwiftUI

struct ContentView: View {
    @Namespace private var galleryAnimation
    @StateObject private var store = GalleryStore()
    @State private var selectedArtworkID: Artwork.ID?
    @State private var isPresentingImporter = false
    @State private var deleteErrorMessage: String?
    @State private var sortField: ArtworkSortField = .importedAt
    @State private var sortDirection: SortDirection = .descending

    var body: some View {
        ZStack {
            backgroundLayer

            VStack(alignment: .leading, spacing: 10) {
                header

                if sortedArtworks.isEmpty {
                    emptyState
                } else {
                    shelfGallery
                }
            }
            .padding(.horizontal, 24)
            .padding(.top, 18)
            .padding(.bottom, 12)
        }
        .sheet(isPresented: $isPresentingImporter) {
            ArtworkEditorView(store: store) {}
        }
        .alert("删除失败", isPresented: deleteErrorBinding) {
            Button("知道了", role: .cancel) {}
        } message: {
            Text(deleteErrorMessage ?? "发生了未知错误。")
        }
        .overlay {
            if let selectedArtwork {
                ArtworkDetailView(
                    artwork: selectedArtwork,
                    imageURL: imageURL(for: selectedArtwork),
                    namespace: galleryAnimation,
                    onClose: closeDetail,
                    onDelete: { delete(selectedArtwork) }
                )
            }
        }
        .animation(.spring(response: 0.34, dampingFraction: 0.9), value: selectedArtworkID)
        .animation(.easeInOut(duration: 0.2), value: sortField)
        .animation(.easeInOut(duration: 0.2), value: sortDirection)
    }

    private var backgroundLayer: some View {
        LinearGradient(
            colors: [
                Color(red: 0.965, green: 0.94, blue: 0.9),
                Color(red: 0.88, green: 0.93, blue: 0.97)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .ignoresSafeArea()
    }

    private var header: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 6) {
                Text("暖暖作品架")
                    .font(.system(size: 35, weight: .bold, design: .serif))

                if !sortedArtworks.isEmpty {
                    Text(sortSummary)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }

            Spacer(minLength: 16)

            Menu {
                Button {
                    isPresentingImporter = true
                } label: {
                    Label("导入作品", systemImage: "plus")
                }

                Divider()

                Picker("排序字段", selection: $sortField) {
                    ForEach(ArtworkSortField.allCases) { field in
                        Text(field.title).tag(field)
                    }
                }

                Picker("排序方向", selection: $sortDirection) {
                    ForEach(SortDirection.allCases) { direction in
                        Text(direction.title).tag(direction)
                    }
                }
            } label: {
                Image(systemName: "slider.horizontal.3")
                    .font(.system(size: 18, weight: .semibold))
                    .frame(width: 44, height: 44)
                    .background(.ultraThinMaterial, in: Circle())
                    .overlay {
                        Circle()
                            .strokeBorder(.white.opacity(0.58), lineWidth: 1)
                    }
                    .shadow(color: .black.opacity(0.12), radius: 12, y: 8)
            }
        }
    }

    private var emptyState: some View {
        VStack(alignment: .leading, spacing: 16) {
            Spacer(minLength: 2)

            Text("还没有作品，先摆上第一排画框。")
                .font(.title2.weight(.bold))
                .fontDesign(.serif)

            Text("新方案会先固定每排三幅正方形画框，再把作品缩略图居中裁成方形塞进去。")
                .font(.body)
                .foregroundStyle(.secondary)

            HStack(spacing: 12) {
                importQuickAction(title: "相机", systemImage: "camera")
                importQuickAction(title: "相册", systemImage: "photo.on.rectangle")
                importQuickAction(title: "文件", systemImage: "folder")
            }

            Button("进入导入界面") {
                isPresentingImporter = true
            }
            .buttonStyle(.borderedProminent)
            .tint(.black)

            placeholderShelves

            Spacer()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var placeholderShelves: some View {
        LazyVStack(spacing: shelfMetrics.rowSpacing) {
            ForEach(0..<3, id: \.self) { _ in
                ShelfRowContainer(metrics: shelfMetrics) {
                    ForEach(0..<3, id: \.self) { _ in
                        PlaceholderShelfCard()
                    }
                }
            }
        }
    }

    private var shelfGallery: some View {
        ScrollView(.vertical, showsIndicators: false) {
            LazyVStack(spacing: shelfMetrics.rowSpacing) {
                ForEach(shelfRows.indices, id: \.self) { index in
                    ShelfRowContainer(metrics: shelfMetrics) {
                        ForEach(shelfRows[index]) { artwork in
                            shelfArtworkCard(artwork)
                        }

                        if shelfRows[index].count < 3 {
                            ForEach(0..<(3 - shelfRows[index].count), id: \.self) { _ in
                                Color.clear
                            }
                        }
                    }
                }

                Color.clear
                    .frame(height: 24)
            }
            .padding(.top, 4)
        }
    }

    private func shelfArtworkCard(_ artwork: Artwork) -> some View {
        VStack(spacing: shelfMetrics.captionTopSpacing) {
            FramedSquareArtworkView(
                imageURL: imageURL(for: artwork),
                namespace: galleryAnimation,
                artworkID: artwork.id,
                frameCornerRadius: shelfMetrics.frameCornerRadius,
                matteInset: shelfMetrics.matteInset,
                imageInset: shelfMetrics.imageInset
            )
            .shadow(color: .black.opacity(0.12), radius: 10, y: 6)

            Text(artwork.title)
                .matchedGeometryEffect(id: "artwork-title-\(artwork.id)", in: galleryAnimation)
                .font(.caption.weight(.semibold))
                .fontDesign(.serif)
                .lineLimit(1)
                .minimumScaleFactor(0.78)
                .foregroundStyle(.primary)
                .frame(maxWidth: .infinity)
                .frame(height: shelfMetrics.captionHeight)
        }
        .contentShape(Rectangle())
        .onTapGesture {
            selectedArtworkID = artwork.id
        }
    }

    private var shelfMetrics: ShelfLayoutMetrics {
        ShelfLayoutMetrics()
    }

    private var sortedArtworks: [Artwork] {
        let sorted: [Artwork]

        switch sortField {
        case .importedAt:
            sorted = store.artworks.sorted { $0.importedAt < $1.importedAt }
        case .createdAt:
            sorted = store.artworks.sorted { $0.createdAt < $1.createdAt }
        }

        return sortDirection == .ascending ? sorted : sorted.reversed()
    }

    private var shelfRows: [[Artwork]] {
        sortedArtworks.chunked(into: 3)
    }

    private var selectedArtwork: Artwork? {
        guard let selectedArtworkID else { return nil }
        return store.artworks.first { $0.id == selectedArtworkID }
    }

    private var sortSummary: String {
        "\(sortField.title) · \(sortDirection.title)"
    }

    private var deleteErrorBinding: Binding<Bool> {
        Binding(
            get: { deleteErrorMessage != nil },
            set: { isPresented in
                if !isPresented {
                    deleteErrorMessage = nil
                }
            }
        )
    }

    private func imageURL(for artwork: Artwork) -> URL? {
        guard !artwork.imageFileName.isEmpty else { return nil }
        return store.imageURL(for: artwork)
    }

    private func closeDetail() {
        selectedArtworkID = nil
    }

    private func delete(_ artwork: Artwork) {
        do {
            try store.deleteArtwork(artwork)
            closeDetail()
        } catch {
            deleteErrorMessage = "删除作品时发生错误。"
        }
    }

    private func importQuickAction(title: String, systemImage: String) -> some View {
        Button {
            isPresentingImporter = true
        } label: {
            VStack(alignment: .leading, spacing: 10) {
                Image(systemName: systemImage)
                    .font(.title2.weight(.semibold))
                Text(title)
                    .font(.headline)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(16)
            .background(Color.white.opacity(0.72))
            .overlay {
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .strokeBorder(.white.opacity(0.75), lineWidth: 1)
            }
            .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        }
        .buttonStyle(.plain)
    }
}

private struct ShelfLayoutMetrics {
    let columnSpacing: CGFloat = 14
    let rowSpacing: CGFloat = 18
    let captionTopSpacing: CGFloat = 2
    let captionHeight: CGFloat = 16
    let shelfGap: CGFloat = 5
    let shelfBarHeight: CGFloat = 4
    let shelfHorizontalInset: CGFloat = 8
    let frameCornerRadius: CGFloat = 18
    let matteInset: CGFloat = 8
    let imageInset: CGFloat = 16
}

private struct ShelfRowContainer<Content: View>: View {
    let metrics: ShelfLayoutMetrics
    @ViewBuilder var content: Content

    var body: some View {
        VStack(spacing: metrics.shelfGap) {
            LazyVGrid(
                columns: Array(repeating: GridItem(.flexible(), spacing: metrics.columnSpacing, alignment: .top), count: 3),
                spacing: metrics.columnSpacing
            ) {
                content
            }

            Capsule()
                .fill(
                    LinearGradient(
                        colors: [
                            Color(red: 0.51, green: 0.35, blue: 0.2).opacity(0.9),
                            Color(red: 0.33, green: 0.22, blue: 0.12).opacity(0.9)
                        ],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .frame(height: metrics.shelfBarHeight)
                .overlay {
                    Capsule()
                        .strokeBorder(.white.opacity(0.12), lineWidth: 0.8)
                }
                .padding(.horizontal, metrics.shelfHorizontalInset)
        }
    }
}

private struct FramedSquareArtworkView: View {
    let imageURL: URL?
    let namespace: Namespace.ID
    let artworkID: UUID
    let frameCornerRadius: CGFloat
    let matteInset: CGFloat
    let imageInset: CGFloat

    var body: some View {
        GeometryReader { geometry in
            let side = min(geometry.size.width, geometry.size.height)

            ZStack {
                RoundedRectangle(cornerRadius: frameCornerRadius, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [
                                Color(red: 0.56, green: 0.4, blue: 0.24),
                                Color(red: 0.35, green: 0.23, blue: 0.13)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .overlay {
                        RoundedRectangle(cornerRadius: frameCornerRadius, style: .continuous)
                            .strokeBorder(.white.opacity(0.16), lineWidth: 1)
                    }

                RoundedRectangle(cornerRadius: max(frameCornerRadius - 6, 10), style: .continuous)
                    .fill(Color(red: 0.972, green: 0.953, blue: 0.928))
                    .padding(matteInset)

                ArtworkSquareThumbnailView(
                    imageURL: imageURL,
                    cornerRadius: 8
                )
                .matchedGeometryEffect(id: "artwork-image-\(artworkID)", in: namespace)
                .padding(imageInset)
            }
            .frame(width: side, height: side)
            .position(x: geometry.size.width / 2, y: geometry.size.height / 2)
        }
        .aspectRatio(1, contentMode: .fit)
        .clipped()
    }
}

private struct PlaceholderShelfCard: View {
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            Color(red: 0.56, green: 0.4, blue: 0.24),
                            Color(red: 0.35, green: 0.23, blue: 0.13)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay {
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .strokeBorder(.white.opacity(0.16), lineWidth: 1)
                }

            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(Color(red: 0.972, green: 0.953, blue: 0.928))
                .padding(8)

            LinearGradient(
                colors: [
                    Color(red: 0.95, green: 0.87, blue: 0.73),
                    Color(red: 0.71, green: 0.81, blue: 0.88)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
            .padding(16)
            .overlay {
                Image(systemName: "photo.artframe")
                    .font(.system(size: 26, weight: .light))
                    .foregroundStyle(.white.opacity(0.9))
            }
            .padding(16)
        }
        .aspectRatio(1, contentMode: .fit)
    }
}

private enum ArtworkSortField: String, CaseIterable, Identifiable {
    case importedAt
    case createdAt

    var id: String { rawValue }

    var title: String {
        switch self {
        case .importedAt:
            return "按导入日期"
        case .createdAt:
            return "按作品日期"
        }
    }
}

private enum SortDirection: String, CaseIterable, Identifiable {
    case descending
    case ascending

    var id: String { rawValue }

    var title: String {
        switch self {
        case .descending:
            return "降序"
        case .ascending:
            return "升序"
        }
    }
}

private extension Array {
    func chunked(into size: Int) -> [[Element]] {
        guard size > 0 else { return [] }

        var result: [[Element]] = []
        var index = startIndex

        while index < endIndex {
            let end = self.index(index, offsetBy: size, limitedBy: endIndex) ?? endIndex
            result.append(Array(self[index..<end]))
            index = end
        }

        return result
    }
}
