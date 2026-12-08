import Foundation
import SwiftUI

enum Kind: String, Codable, CaseIterable { case youtube = "YouTube", x = "X" }
enum Mode: String, Codable, CaseIterable { case working = "Double down", exploring = "Exploring" }

struct Entry: Codable, Identifiable {
    var id = UUID()
    var day: String
    var isNew: Bool          // new content vs same as last check
    var headline: String     // video title / post text
}

struct Source: Codable, Identifiable {
    var id = UUID()
    var kind: Kind
    var name: String
    var url: String
    var mode: Mode = .exploring
    var notes = ""
    var log: [Entry] = []
    func entry(on day: String) -> Entry? { log.last { $0.day == day } }
    var streak: Int { Streak.count(Set(log.map(\.day))) }
}

struct AppData: Codable {
    var why = ""
    var onboarded = false
    var sources: [Source] = []
}

enum Day {
    static let fmt: DateFormatter = { let f = DateFormatter(); f.dateFormat = "yyyy-MM-dd"; return f }()
    static func key(_ d: Date = .now) -> String { fmt.string(from: d) }
}

enum Streak {
    static func count(_ days: Set<String>) -> Int {
        var d = Date()
        if !days.contains(Day.key(d)) { d = Calendar.current.date(byAdding: .day, value: -1, to: d)! }
        var n = 0
        while days.contains(Day.key(d)) {
            n += 1
            d = Calendar.current.date(byAdding: .day, value: -1, to: d)!
        }
        return n
    }
}

@MainActor
final class Store: ObservableObject {
    @Published var data = AppData() { didSet { save() } }
    static let dir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        .appendingPathComponent("DoubleDown")
    private var file: URL { Store.dir.appendingPathComponent("data.json") }

    init() {
        if let d = try? Data(contentsOf: file), let v = try? JSONDecoder().decode(AppData.self, from: d) { data = v }
    }
    private func save() {
        try? FileManager.default.createDirectory(at: Store.dir, withIntermediateDirectories: true)
        try? JSONEncoder().encode(data).write(to: file)
    }
    var globalStreak: Int { Streak.count(Set(data.sources.flatMap { $0.log.map(\.day) })) }

    func index(_ id: UUID) -> Int? { data.sources.firstIndex { $0.id == id } }
    func lastHeadline(_ id: UUID) -> String? { index(id).flatMap { data.sources[$0].log.last?.headline } }
    func check(_ id: UUID, isNew: Bool, headline: String) {
        guard let i = index(id) else { return }
        data.sources[i].log.removeAll { $0.day == Day.key() }
        data.sources[i].log.append(Entry(day: Day.key(), isNew: isNew, headline: headline))
    }
}
