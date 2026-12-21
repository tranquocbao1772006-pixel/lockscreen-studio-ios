import SwiftUI
import PhotosUI
import WidgetKit

struct ContentView: View {
    @EnvironmentObject var store: SharedStore
    @State private var showCamera = false
    @State private var selectedPhotoItem: PhotosPickerItem?
    @State private var newNoteText = ""
    @State private var selectedDate = Date()
    @State private var statusBanner: String?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 18) {
                    locketPreviewCard

                    HStack(spacing: 12) {
                        Button {
                            showCamera = true
                        } label: {
                            Label("Chụp ảnh ngay", systemImage: "camera.fill")
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(.yellow)
                        .foregroundStyle(.black)

                        PhotosPicker(selection: $selectedPhotoItem, matching: .images) {
                            Label("Chọn ảnh", systemImage: "photo.on.rectangle")
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                        }
                        .buttonStyle(.bordered)
                    }

                    VStack(alignment: .leading, spacing: 10) {
                        Text("Kỉ niệm dưới ảnh")
                            .font(.headline)
                        TextField("Tiêu đề ngắn...", text: $store.state.caption)
                            .textFieldStyle(.roundedBorder)
                        TextField("Ghi chú dưới bức ảnh...", text: $store.state.memoryNote, axis: .vertical)
                            .lineLimit(2...4)
                            .textFieldStyle(.roundedBorder)
                    }
                    .padding()
                    .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 18))

                    VStack(alignment: .leading, spacing: 12) {
                        Text("Ghi chú lịch ngoài màn hình khóa")
                            .font(.headline)
                        DatePicker("Ngày", selection: $selectedDate, displayedComponents: .date)
                        HStack {
                            TextField("Nội dung ghi chú...", text: $newNoteText)
                                .textFieldStyle(.roundedBorder)
                            Button("Thêm") {
                                addNote()
                            }
                            .buttonStyle(.borderedProminent)
                        }

                        ForEach(store.state.notes) { item in
                            HStack {
                                Circle().fill(.yellow).frame(width: 8, height: 8)
                                Text(item.text).font(.subheadline)
                                Spacer()
                                Text(item.dateKey).font(.caption).foregroundStyle(.secondary)
                                Button(role: .destructive) {
                                    store.state.notes.removeAll { $0.id == item.id }
                                    reloadWidgets()
                                } label: {
                                    Image(systemName: "trash")
                                }
                            }
                            .padding(.vertical, 4)
                        }
                    }
                    .padding()
                    .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 18))

                    Button {
                        reloadWidgets()
                        statusBanner = "✓ Đã cập nhật Widget ngoài màn hình khóa!"
                    } label: {
                        Label("Đồng bộ ra Màn hình khóa ngay", systemImage: "arrow.triangle.2.circlepath")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.green)

                    if let statusBanner {
                        Text(statusBanner)
                            .font(.footnote.bold())
                            .foregroundStyle(.green)
                    }
                }
                .padding()
            }
            .navigationTitle("LockScreen Studio")
            .sheet(isPresented: $showCamera) {
                CameraPicker { image in
                    if let image {
                        updatePhoto(image)
                    }
                }
            }
            .onChange(of: selectedPhotoItem) { _, newItem in
                Task {
                    if let data = try? await newItem?.loadTransferable(type: Data.self),
                       let uiImg = UIImage(data: data) {
                        updatePhoto(uiImg)
                    }
                }
            }
            .onChange(of: store.state.caption) { _, _ in reloadWidgets() }
            .onChange(of: store.state.memoryNote) { _, _ in reloadWidgets() }
        }
    }

    private var locketPreviewCard: some View {
        ZStack(alignment: .bottomLeading) {
            if let img = store.memoryImage {
                Image(uiImage: img)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 210, height: 210)
                    .clipped()
            } else {
                Rectangle()
                    .fill(Color(white: 0.12))
                    .frame(width: 210, height: 210)
                    .overlay {
                        VStack(spacing: 6) {
                            Image(systemName: "camera.aperture")
                                .font(.largeTitle)
                            Text("Chụp kỉ niệm")
                                .font(.caption)
                        }
                        .foregroundStyle(.secondary)
                    }
            }

            LinearGradient(colors: [.clear, .black.opacity(0.85)], startPoint: .center, endPoint: .bottom)
                .frame(width: 210, height: 100)

            VStack(alignment: .leading, spacing: 2) {
                Text(store.state.caption)
                    .font(.caption.bold())
                    .foregroundStyle(.white)
                    .lineLimit(1)
                if !store.state.memoryNote.isEmpty {
                    Text(store.state.memoryNote)
                        .font(.caption2)
                        .foregroundStyle(.white.opacity(0.85))
                        .lineLimit(2)
                }
            }
            .padding(10)
        }
        .frame(width: 210, height: 210)
        .clipShape(RoundedRectangle(cornerRadius: 26))
        .overlay(
            RoundedRectangle(cornerRadius: 26)
                .stroke(
                    LinearGradient(colors: [.yellow, .orange, .yellow], startPoint: .topLeading, endPoint: .bottomTrailing),
                    lineWidth: 4
                )
        )
        .overlay(alignment: .top) {
            Text("✦ GOLD")
                .font(.system(size: 9, weight: .heavy))
                .foregroundStyle(.black)
                .padding(.horizontal, 8)
                .padding(.vertical, 3)
                .background(.yellow, in: Capsule())
                .offset(y: -10)
        }
        .padding(.top, 10)
    }

    private func updatePhoto(_ image: UIImage) {
        let df = DateFormatter()
        df.dateFormat = "dd/MM HH:mm"
        store.state.memoryDateLabel = df.string(from: Date())
        store.saveMemoryImage(image)
        reloadWidgets()
        statusBanner = "✓ Đã lưu ảnh & cập nhật Widget!"
    }

    private func addNote() {
        let trimmed = newNoteText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        let df = DateFormatter()
        df.dateFormat = "yyyy-MM-dd"
        store.state.notes.insert(
            MemoryNoteItem(dateKey: df.string(from: selectedDate), text: trimmed, colorHex: "#ffd166"),
            at: 0
        )
        newNoteText = ""
        reloadWidgets()
    }

    private func reloadWidgets() {
        WidgetCenter.shared.reloadAllTimelines()
    }
}

struct CameraPicker: UIViewControllerRepresentable {
    var onComplete: (UIImage?) -> Void

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = UIImagePickerController.isSourceTypeAvailable(.camera) ? .camera : .photoLibrary
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}

    func makeCoordinator() -> Coordinator { Coordinator(onComplete: onComplete) }

    final class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let onComplete: (UIImage?) -> Void
        init(onComplete: @escaping (UIImage?) -> Void) { self.onComplete = onComplete }
        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
            onComplete(info[.originalImage] as? UIImage)
            picker.dismiss(animated: true)
        }
        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            onComplete(nil)
            picker.dismiss(animated: true)
        }
    }
}
