import SwiftUI

@main
struct DoubleDownApp: App {
    @StateObject private var store = Store()
    var body: some Scene {
        WindowGroup {
            RootView().environmentObject(store).frame(minWidth: 900, minHeight: 600)
        }
        Settings { SettingsView().environmentObject(store) }   // ⌘,
    }
}

enum Tab: String, CaseIterable, Identifiable {
    case today = "Today", sources = "Sources", post = "Post"
    var id: String { rawValue }
    var icon: String { ["Today": "checkmark.circle", "Sources": "person.2", "Post": "square.and.arrow.up"][rawValue]! }
}

struct RootView: View {
    @EnvironmentObject var store: Store
    @State private var tab: Tab? = .today
    var body: some View {
        if !store.data.onboarded { OnboardingView() } else {
            NavigationSplitView {
                List(Tab.allCases, selection: $tab) { Label($0.rawValue, systemImage: $0.icon).tag($0) }
                    .navigationSplitViewColumnWidth(160)
            } detail: {
                switch tab ?? .today {
                case .today: TodayView()
                case .sources: SourcesView()
                case .post: PostView()
                }
            }
        }
    }
}

struct OnboardingView: View {
    @EnvironmentObject var store: Store
    @State private var why = ""
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Double Down").font(.largeTitle.bold())
            Text("Double down on what's working. Explore new things in parallel. What works today will fade.")
                .foregroundStyle(.secondary)
            Text("1. Add the YouTube channels and X accounts you follow.\n2. Check them every day: same content, or something new?\n3. Keep the streak. Post what you learned.")
            Text("Why are you doing this?").font(.headline).padding(.top)
            TextEditor(text: $why).frame(height: 100).border(.quaternary)
            Button("Start") {
                store.data.why = why
                store.data.onboarded = true
            }.keyboardShortcut(.defaultAction).disabled(why.trimmingCharacters(in: .whitespaces).isEmpty)
        }.padding(40).frame(maxWidth: 560)
    }
}

struct TodayView: View {
    @EnvironmentObject var store: Store
    @State private var checking: UUID?
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("🔥 \(store.globalStreak)-day streak").font(.title.bold())
            Text("“\(store.data.why)”").italic().foregroundStyle(.secondary)
            List(store.data.sources) { s in
                HStack {
                    Image(systemName: s.kind == .youtube ? "play.rectangle" : "bubble.left")
                    VStack(alignment: .leading) {
                        Text(s.name).bold()
                        Text(s.mode.rawValue + " · streak \(s.streak)").font(.caption).foregroundStyle(.secondary)
                    }
                    Spacer()
                    if let e = s.entry(on: Day.key()) {
                        Label(e.isNew ? "New" : "Same", systemImage: "checkmark.circle.fill").foregroundStyle(e.isNew ? .green : .orange)
                    }
                    if let u = URL(string: s.url) { Link("Open", destination: u) }
                    Button("Check") { checking = s.id }
                }
            }
        }
        .padding()
        .sheet(item: Binding(get: { checking.map { IDBox(id: $0) } }, set: { checking = $0?.id })) { CheckSheet(id: $0.id) }
    }
}
struct IDBox: Identifiable { let id: UUID }

struct CheckSheet: View {
    @EnvironmentObject var store: Store
    @Environment(\.dismiss) var dismiss
    let id: UUID
    @State private var isNew = true
    @State private var headline = ""
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Check today").font(.headline)
            if let last = store.lastHeadline(id) { Text("Last time: \(last)").font(.caption).foregroundStyle(.secondary) }
            Toggle("New content since last check", isOn: $isNew)
            TextField("Video title / post (what did you read or watch?)", text: $headline)
            HStack {
                Button("Cancel") { dismiss() }
                Spacer()
                Button("Save") { store.check(id, isNew: isNew, headline: headline); dismiss() }.keyboardShortcut(.defaultAction)
            }
        }.padding().frame(width: 420)
    }
}

struct SourcesView: View {
    @EnvironmentObject var store: Store
    @State private var kind = Kind.youtube
    @State private var name = ""
    @State private var url = ""
    var body: some View {
        VStack(alignment: .leading) {
            HStack {
                Picker("", selection: $kind) { ForEach(Kind.allCases, id: \.self) { Text($0.rawValue) } }.frame(width: 110)
                TextField("Name", text: $name)
                TextField("URL", text: $url)
                Button("Add") {
                    store.data.sources.append(Source(kind: kind, name: name, url: url))
                    name = ""; url = ""
                }.disabled(name.isEmpty)
            }
            List {
                ForEach($store.data.sources) { $s in
                    VStack(alignment: .leading) {
                        HStack {
                            Text(s.name).bold()
                            Picker("", selection: $s.mode) { ForEach(Mode.allCases, id: \.self) { Text($0.rawValue) } }
                                .pickerStyle(.segmented).frame(width: 220)
                            Spacer()
                            Text("🔥 \(s.streak)")
                        }
                        TextField("Notes", text: $s.notes, axis: .vertical).textFieldStyle(.roundedBorder)
                    }.padding(.vertical, 4)
                }.onDelete { store.data.sources.remove(atOffsets: $0) }
            }
        }.padding()
    }
}

struct PostView: View {
    @EnvironmentObject var store: Store
    @State private var text = ""
    @State private var day = 1
    @State private var font = "Helvetica Neue"
    @State private var size = 56.0
    let fonts = ["Helvetica Neue", "Georgia", "Menlo", "Avenir Next", "Futura", "Didot"]

    var card: some View {
        ZStack(alignment: .topLeading) {
            LinearGradient(colors: [.black, Color(red: 0.1, green: 0.1, blue: 0.3)], startPoint: .top, endPoint: .bottom)
            VStack(alignment: .leading, spacing: 40) {
                Text("Day \(day)").font(.custom(font, size: size * 1.6).bold()).foregroundStyle(.orange)
                Text(text).font(.custom(font, size: size)).foregroundStyle(.white)
                Spacer()
            }.padding(80)
        }.frame(width: 1080, height: 1350)
    }

    var body: some View {
        HStack(alignment: .top, spacing: 20) {
            VStack(alignment: .leading) {
                Stepper("Day \(day)", value: $day, in: 1...9999)
                Picker("Font", selection: $font) { ForEach(fonts, id: \.self) { Text($0) } }
                HStack { Text("Size"); Slider(value: $size, in: 28...96) }
                Button("Fill from today's checks") {
                    text = store.data.sources.compactMap { s in s.entry(on: Day.key()).map { "• \(s.name): \($0.headline)" } }.joined(separator: "\n")
                    day = max(store.globalStreak, 1)
                }
                TextEditor(text: $text).border(.quaternary)
                HStack {
                    Button("Save PNG…") { export(save: true) }
                    Button("Copy image") { export(save: false) }
                }
                Text("Video recording: next phase.").font(.caption).foregroundStyle(.secondary)
            }.frame(width: 340)
            card.scaleEffect(0.35, anchor: .topLeading).frame(width: 378, height: 473)
        }.padding()
    }

    @MainActor func export(save: Bool) {
        let r = ImageRenderer(content: card); r.scale = 1
        guard let img = r.nsImage, let tiff = img.tiffRepresentation, let rep = NSBitmapImageRep(data: tiff),
              let png = rep.representation(using: .png, properties: [:]) else { return }
        if save {
            let p = NSSavePanel(); p.nameFieldStringValue = "day-\(day).png"
            if p.runModal() == .OK, let u = p.url { try? png.write(to: u) }
        } else {
            NSPasteboard.general.clearContents(); NSPasteboard.general.writeObjects([img])
        }
    }
}

struct SettingsView: View {
    @EnvironmentObject var store: Store
    var body: some View {
        Form {
            Section("Why") { TextEditor(text: $store.data.why).frame(height: 80) }
            Button("Show onboarding again") { store.data.onboarded = false }
            Button("Reveal data folder") { NSWorkspace.shared.open(Store.dir) }
        }.padding().frame(width: 460)
    }
}
