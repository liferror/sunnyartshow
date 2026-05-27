import PhotosUI
import SwiftUI
import UniformTypeIdentifiers
import UIKit

struct ArtworkEditorView: View {
    @ObservedObject var store: GalleryStore
    let onSaved: () -> Void

    @Environment(\.dismiss) private var dismiss

    @State private var title = ""
    @State private var createdAt = Date()
    @State private var note = ""
    @State private var photoPickerItem: PhotosPickerItem?
    @State private var selectedImageData: Data?
    @State private var selectedPreviewImage: UIImage?
    @State private var isShowingFileImporter = false
    @State private var isShowingCamera = false
    @State private var saveErrorMessage: String?

    var body: some View {
        NavigationStack {
            ScrollView(.vertical, showsIndicators: false) {
                VStack(alignment: .leading, spacing: 20) {
                    artworkPreviewSection
                    sourceSection
                    metadataSection
                }
                .padding(.horizontal, 20)
                .padding(.top, 18)
                .padding(.bottom, 24)
            }
            .background(
                LinearGradient(
                    colors: [
                        Color(red: 0.97, green: 0.95, blue: 0.9),
                        Color(red: 0.9, green: 0.94, blue: 0.98)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
            )
            .navigationTitle("导入作品")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("取消") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .topBarTrailing) {
                    Button("保存", action: saveArtwork)
                        .fontWeight(.semibold)
                        .disabled(!canSave)
                }
            }
            .task(id: photoPickerItem) {
                await loadPhotoPickerItem()
            }
            .fileImporter(
                isPresented: $isShowingFileImporter,
                allowedContentTypes: [.image]
            ) { result in
                handleFileImport(result)
            }
            .fullScreenCover(isPresented: $isShowingCamera) {
                CameraPicker { image in
                    setSelectedImage(image)
                }
                .ignoresSafeArea()
            }
            .alert("保存失败", isPresented: saveErrorBinding) {
                Button("知道了", role: .cancel) {}
            } message: {
                Text(saveErrorMessage ?? "发生了未知错误。")
            }
        }
    }

    private var artworkPreviewSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("作品预览")
                .font(.headline)

            ZStack {
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(Color.white.opacity(0.78))
                    .frame(height: 220)

                if let selectedPreviewImage {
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

                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(Color(red: 0.972, green: 0.953, blue: 0.928))
                            .padding(8)

                        Image(uiImage: selectedPreviewImage)
                            .resizable()
                            .scaledToFill()
                            .frame(width: 144, height: 144)
                            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                    }
                    .frame(width: 172, height: 172)
                } else {
                    VStack(spacing: 14) {
                        Image(systemName: "photo.on.rectangle.angled")
                            .font(.system(size: 42, weight: .light))
                        Text("先从相机、相册或文件中导入一幅作品")
                            .font(.headline)
                            .multilineTextAlignment(.center)
                    }
                    .foregroundStyle(.secondary)
                }
            }
        }
    }

    private var sourceSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("导入方式")
                .font(.headline)

            HStack(spacing: 12) {
                if UIImagePickerController.isSourceTypeAvailable(.camera) {
                    actionCard(
                        title: "用相机拍摄",
                        subtitle: "现场拍下新作品",
                        systemImage: "camera"
                    ) {
                        isShowingCamera = true
                    }
                }

                PhotosPicker(selection: $photoPickerItem, matching: .images, photoLibrary: .shared()) {
                    SourceCardLabel(
                        title: "从相册选择",
                        subtitle: "挑选已有照片",
                        systemImage: "photo.on.rectangle"
                    )
                }
                .buttonStyle(.plain)

                actionCard(
                    title: "从文件导入",
                    subtitle: "接收扫描或导出图",
                    systemImage: "folder"
                ) {
                    isShowingFileImporter = true
                }
            }
        }
    }

    private var metadataSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("作品信息")
                .font(.headline)

            VStack(spacing: 12) {
                TextField("作品名字", text: $title)
                    .textFieldStyle(.roundedBorder)

                DatePicker("创作日期", selection: $createdAt, displayedComponents: .date)
                    .padding(.horizontal, 2)

                TextField("作品简介", text: $note, axis: .vertical)
                    .textFieldStyle(.roundedBorder)
                    .lineLimit(2...4)
            }
            .padding(16)
            .background(Color.white.opacity(0.72))
            .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .strokeBorder(.white.opacity(0.7), lineWidth: 1)
            }
        }
    }

    private var canSave: Bool {
        selectedImageData != nil && !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private var saveErrorBinding: Binding<Bool> {
        Binding(
            get: { saveErrorMessage != nil },
            set: { isPresented in
                if !isPresented {
                    saveErrorMessage = nil
                }
            }
        )
    }

    private func loadPhotoPickerItem() async {
        guard let photoPickerItem else { return }

        do {
            guard let data = try await photoPickerItem.loadTransferable(type: Data.self),
                  let image = UIImage(data: data) else { return }
            selectedImageData = data
            selectedPreviewImage = image
        } catch {
            saveErrorMessage = "无法读取相册中的图片。"
        }
    }

    private func handleFileImport(_ result: Result<URL, Error>) {
        do {
            let fileURL = try result.get()
            let didStart = fileURL.startAccessingSecurityScopedResource()
            defer {
                if didStart {
                    fileURL.stopAccessingSecurityScopedResource()
                }
            }

            let data = try Data(contentsOf: fileURL)
            guard let image = UIImage(data: data) else {
                saveErrorMessage = "导入的文件不是可识别的图片。"
                return
            }

            selectedImageData = data
            selectedPreviewImage = image
        } catch {
            saveErrorMessage = "无法读取文件 App 中的图片。"
        }
    }

    private func setSelectedImage(_ image: UIImage) {
        let renderer = UIGraphicsImageRenderer(size: image.size)
        let normalizedImage = renderer.image { _ in
            image.draw(in: CGRect(origin: .zero, size: image.size))
        }

        selectedPreviewImage = normalizedImage
        selectedImageData = normalizedImage.jpegData(compressionQuality: 0.92)
    }

    private func saveArtwork() {
        guard let selectedImageData else { return }

        do {
            try store.addArtwork(
                title: title,
                createdAt: createdAt,
                note: note,
                imageData: selectedImageData
            )
            onSaved()
            dismiss()
        } catch {
            saveErrorMessage = "作品保存失败，请稍后再试。"
        }
    }

    private func actionCard(title: String, subtitle: String, systemImage: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            SourceCardLabel(title: title, subtitle: subtitle, systemImage: systemImage)
        }
        .buttonStyle(.plain)
    }
}

private struct SourceCardLabel: View {
    let title: String
    let subtitle: String
    let systemImage: String

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Image(systemName: systemImage)
                .font(.title2.weight(.semibold))
            Text(title)
                .font(.headline)
            Text(subtitle)
                .font(.caption)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, minHeight: 116, alignment: .topLeading)
        .padding(14)
        .background(Color.white.opacity(0.74))
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .strokeBorder(.white.opacity(0.72), lineWidth: 1)
        }
    }
}
