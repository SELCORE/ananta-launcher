import AnantaCore
import SwiftUI
import UniformTypeIdentifiers

@main
struct AnantaLauncherApp: App {
    @StateObject private var model = Model()

    init() {
        // ANANTA_SNAPSHOT=<folder>: draws the screens into pictures without opening a window, and ends
        if let folder = ProcessInfo.processInfo.environment["ANANTA_SNAPSHOT"] { Snapshot.write(to: URL(fileURLWithPath: folder)) }
    }
    var body: some Scene {
        Window("Ananta Launcher", id: "main") { MainView(model: model) }
            .windowResizability(.contentSize)
            .windowStyle(.hiddenTitleBar)
    }
}

@MainActor
final class Model: ObservableObject {
    @Published var status: Launcher.Status?
    @Published var work: String?
    @Published var fraction: Double?
    @Published var error: String?
    /// `tr` reads the language from `Language.current`; this keeps it in step, and the screens are drawn again with the setting.
    @Published var settings = AnantaCore.Settings() { willSet { Language.current = newValue.language ?? .system() } }
    @Published var hero: Hero?
    @Published var antiCheats: [AntiCheat] = []
    @Published var daysLeft: Int?
    let launcher = Launcher()

    init() {
        do {
            let loaded = try AnantaCore.Settings.load(launcher.home)
            settings = loaded
            Language.current = loaded.language ?? .system()   // observers don't run inside init
        } catch { self.error = error.localizedDescription }
    }

    func refresh() async {
        let launcher = launcher
        do {
            let new = try await Task.detached { try launcher.status() }.value
            let changed = new.officialLauncher != status?.officialLauncher || new.wineRunning != status?.wineRunning
            if new != status { status = new }
            let days = launcher.profile.daysUntilRelease()
            if days != daysLeft { daysLeft = days }
            // the official launcher brings the game while it runs: look again when it came, started or ended
            if changed, new.officialLauncher != nil { antiCheats = await Task.detached(priority: .utility) { launcher.antiCheats() }.value }
        } catch { if self.error == nil { self.error = error.localizedDescription } }
    }
    func watch() async {
        while !Task.isCancelled { await refresh(); try? await Task.sleep(for: .seconds(3)) }
    }
    func loadHero() async {
        guard hero == nil, let file = await launcher.heroVideo() else { return }
        hero = await Hero.load(file)
    }

    private func perform(_ title: String, _ body: @escaping @Sendable (Launcher, @escaping ProgressReport) async throws -> Void) {
        guard work == nil else { return }
        work = title; fraction = nil; error = nil
        let launcher = launcher
        let progress: ProgressReport = { text, fraction in Task { @MainActor in if self.work != nil { self.work = text; self.fraction = fraction } } }
        Task {
            do { try await Task.detached { try await body(launcher, progress) }.value } catch { self.error = error.localizedDescription }
            settings = (try? AnantaCore.Settings.load(launcher.home)) ?? settings
            await refresh()
            work = nil
        }
    }

    func setUp() { perform(tr("준비하는 중")) { try await $0.setUp(progress: $1) } }
    func play() {
        perform(tr("공식 런처를 켜는 중")) { l, _ in
            try await l.play()
            if try Settings.load(l.home).hideOnPlay { await NSApp.hide(nil) }
        }
    }
    func stop() { perform(tr("끄는 중")) { l, _ in try await l.stop() } }
    func downloadAndInstall() {
        perform(tr("공식 설치 파일 받기")) { l, p in _ = try await l.install(l.downloadInstaller(progress: p), progress: p) }
    }
    func pickInstaller() { if let f = pick(tr("받아 둔 공식 PC 설치 파일을 골라 주세요.")) { perform(tr("설치하는 중")) { l, p in _ = try await l.install(f, progress: p) } } }
    func pickLauncher() {
        guard let f = pick(tr("설치된 공식 런처의 실행 파일을 골라 주세요."), in: launcher.home.driveC) else { return }
        perform(tr("저장하는 중")) { l, _ in try l.setOfficialLauncher(f) }
    }
    func saveSettings() { do { try settings.save(launcher.home) } catch { self.error = error.localizedDescription } }

    /// Opens the folder, or the nearest one above it that is there already.
    func open(_ folder: URL) {
        var f = folder
        while !FileManager.default.fileExists(atPath: f.path), f.pathComponents.count > 1 { f.deleteLastPathComponent() }
        NSWorkspace.shared.open(f)
    }
    private func pick(_ message: String, in folder: URL? = nil) -> URL? {
        let panel = NSOpenPanel()
        panel.message = message
        panel.allowedContentTypes = [UTType(filenameExtension: "exe") ?? .data]
        if let folder { panel.directoryURL = folder }
        return panel.runModal() == .OK ? panel.url : nil
    }
}
