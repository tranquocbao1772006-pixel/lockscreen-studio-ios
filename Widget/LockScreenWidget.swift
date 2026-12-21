import WidgetKit
import SwiftUI

struct LockScreenEntry: TimelineEntry {
    let date: Date
    let state: SharedState
    let image: UIImage?
}

struct LockScreenProvider: TimelineProvider {
    func placeholder(in context: Context) -> LockScreenEntry {
        LockScreenEntry(date: Date(), state: SharedState(), image: nil)
    }

    func getSnapshot(in context: Context, completion: @escaping (LockScreenEntry) -> Void) {
        completion(LockScreenEntry(date: Date(), state: SharedStore.loadState(), image: SharedStore.loadMemoryImage()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<LockScreenEntry>) -> Void) {
        let entry = LockScreenEntry(date: Date(), state: SharedStore.loadState(), image: SharedStore.loadMemoryImage())
        let nextUpdate = Calendar.current.date(byAdding: .minute, value: 15, to: Date()) ?? Date()
        completion(Timeline(entries: [entry], policy: .after(nextUpdate)))
    }
}

struct LockScreenWidgetEntryView: View {
    @Environment(\.widgetFamily) var family
    var entry: LockScreenProvider.Entry

    var body: some View {
        switch family {
        case .accessoryRectangular:
            HStack(spacing: 8) {
                if let img = entry.image {
                    Image(uiImage: img)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 44, height: 44)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                } else {
                    Image(systemName: "camera.fill")
                        .frame(width: 44, height: 44)
                        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 10))
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(entry.state.caption)
                        .font(.caption2.bold())
                        .lineLimit(1)
                    if let firstNote = entry.state.notes.first {
                        Text("• \(firstNote.text)")
                            .font(.caption2)
                            .lineLimit(1)
                    } else if !entry.state.memoryNote.isEmpty {
                        Text(entry.state.memoryNote)
                            .font(.caption2)
                            .lineLimit(1)
                    } else {
                        Text("Chưa có ghi chú")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                }
                Spacer(minLength: 0)
            }
            .containerBackground(.clear, for: .widget)

        case .accessoryCircular:
            ZStack {
                if let img = entry.image {
                    Image(uiImage: img)
                        .resizable()
                        .scaledToFill()
                        .clipShape(Circle())
                } else {
                    AccessoryWidgetBackground()
                    Image(systemName: "camera.fill")
                }
            }
            .containerBackground(.clear, for: .widget)

        default:
            ZStack(alignment: .bottomLeading) {
                if let img = entry.image {
                    Image(uiImage: img)
                        .resizable()
                        .scaledToFill()
                } else {
                    Color.black
                }
                LinearGradient(colors: [.clear, .black.opacity(0.85)], startPoint: .center, endPoint: .bottom)
                VStack(alignment: .leading, spacing: 2) {
                    Text(entry.state.caption)
                        .font(.caption.bold())
                        .foregroundStyle(.white)
                        .lineLimit(1)
                    if let note = entry.state.notes.first {
                        Text(note.text)
                            .font(.caption2)
                            .foregroundStyle(.yellow)
                            .lineLimit(1)
                    }
                }
                .padding(10)
            }
            .containerBackground(.black, for: .widget)
        }
    }
}

@main
struct LockScreenWidget: Widget {
    let kind: String = "LockScreenWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: LockScreenProvider()) { entry in
            LockScreenWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("Kỉ Niệm & Lịch")
        .description("Hiển thị ảnh kỉ niệm Locket và ghi chú lịch ngoài màn hình khóa.")
        .supportedFamilies([.accessoryRectangular, .accessoryCircular, .systemSmall, .systemMedium])
    }
}
