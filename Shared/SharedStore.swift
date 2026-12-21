import Foundation
import SwiftUI

struct MemoryNoteItem: Codable, Identifiable, Equatable {
    var id: String = UUID().uuidString
    var dateKey: String
    var text: String
    var colorHex: String
}

struct SharedState: Codable {
    var caption: String = "Khoảnh khắc hôm nay ✨"
    var memoryNote: String = ""
    var memoryDateLabel: String = ""
    var countdownTitle: String = "Tết Nguyên Đán"
    var countdownDate: String = "2027-02-06"
    var showCountdown: Bool = false
    var notes: [MemoryNoteItem] = []
}

final class SharedStore: ObservableObject {
    static let appGroupId = "group.com.lockscreenstudio.app"
    static let stateKey = "shared_lockscreen_state_v1"
    static let photoFileName = "latest_memory.jpg"

    @Published var state: SharedState {
        didSet { saveState() }
    }
    @Published var memoryImage: UIImage?

    init() {
        self.state = Self.loadState()
        self.memoryImage = Self.loadMemoryImage()
    }

    static var containerURL: URL? {
        FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: appGroupId)
            ?? FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first
    }

    static func loadState() -> SharedState {
        let defaults = UserDefaults(suiteName: appGroupId) ?? .standard
        guard let data = defaults.data(forKey: stateKey),
              let decoded = try? JSONDecoder().decode(SharedState.self, from: data) else {
            return SharedState()
        }
        return decoded
    }

    func saveState() {
        let defaults = UserDefaults(suiteName: Self.appGroupId) ?? .standard
        if let data = try? JSONDecoder().encode(state) {
            defaults.set(data, forKey: Self.stateKey)
        }
    }

    static func loadMemoryImage() -> UIImage? {
        guard let url = containerURL?.appendingPathComponent(photoFileName),
              let data = try? Data(contentsOf: url) else {
            return nil
        }
        return UIImage(data: data)
    }

    func saveMemoryImage(_ image: UIImage) {
        guard let url = Self.containerURL?.appendingPathComponent(Self.photoFileName),
              let jpeg = image.jpegData(compressionQuality: 0.85) else { return }
        try? jpeg.write(to: url)
        DispatchQueue.main.async {
            self.memoryImage = image
        }
    }
}
