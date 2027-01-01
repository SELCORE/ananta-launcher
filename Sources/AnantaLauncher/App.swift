import AnantaCore
import SwiftUI
import UniformTypeIdentifiers

@main
struct AnantaLauncherApp: App {
    /// Not observed here: only the views follow it. A scene that depends on it is redone with every change.
    private let model = Model()
    @NSApplicationDelegateAdaptor private var delegate: Delegate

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

final class Delegate: NSObject, NSApplicationDelegate {
    /// With the icon in the menu bar the app goes on without its window.
    func applicationShouldTerminateAfterLastWindowClosed(_ app: NSApplication) -> Bool {
        (try? AnantaCore.Settings.load(.standard()).menuBar) != true
    }
}

/// The icon in the menu bar. AppKit's own: MenuBarExtra makes the scenes depend on the model, and SwiftUI then updated them in
/// an endless loop until the app crashed.
@MainActor
final class MenuBarIcon: NSObject, NSMenuDelegate {
    private unowned let model: Model
    private var item: NSStatusItem?
    init(_ model: Model) { self.model = model }

    func show(_ on: Bool) {
        if on, item == nil {
            let new = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
            new.button?.image = NSImage(systemSymbolName: "infinity", accessibilityDescription: "Ananta Launcher")
            new.menu = NSMenu()
            new.menu?.autoenablesItems = false
            new.menu?.delegate = self
            item = new
        } else if !on, let old = item { NSStatusBar.system.removeStatusItem(old); item = nil }
    }

    /// Made anew each time it opens, so it always shows how things are.
    func menuNeedsUpdate(_ menu: NSMenu) {
        menu.removeAllItems()
        func add(_ title: String, _ action: Selector, _ enabled: Bool = true) {
            let entry = menu.addItem(withTitle: title, action: action, keyEquivalent: "")
            entry.target = self
            entry.isEnabled = enabled
        }
        if model.status?.wineRunning == true { add(tr("끄기"), #selector(stop), model.work == nil) }
        else { add(tr("게임 시작"), #selector(play), model.work == nil && model.status?.next == .play) }
        add(tr("런처 열기"), #selector(open))
        menu.addItem(.separator())
        add(tr("런처 종료"), #selector(quit))
    }
    @objc private func play() { model.play() }
    @objc private func stop() { model.stop() }
    @objc private func open() { model.openWindow?(); NSApp.activate() }
    @objc private func quit() { NSApp.terminate(nil) }
}

@MainActor
final class Model: ObservableObject {
    @Published var status: Launcher.Status?
    @Published var work: String?
    @Published var fraction: Double?
    @Published var error: String?
    /// `tr` reads the language from `Language.current`; this keeps it in step, and the screens are drawn again with the setting.
    @Published var settings = AnantaCore.Settings() { willSet { Language.current = newValue.language ?? .system() } didSet { menuBarIcon.show(settings.menuBar) } }
    @Published var hero: Hero?
    @Published var antiCheats: [AntiCheat] = []
    @Published var daysLeft: Int?
    /// A new version that is downloaded and checked, or only found when getting it by itself is off.
    @Published var newVersion: String?
    @Published var news: [NewsItem] = []
    @Published var notice: String?
    /// Apple's license is on the screen.
    @Published var askingForD3DMetal = false
    let launcher = Launcher()
    let update: AppUpdate
    private lazy var menuBarIcon = MenuBarIcon(self)
    /// Brings the window back after it was closed.
    var openWindow: (() -> Void)?
    private var found: AppUpdate.Release?
    private var replacing = false
    private var started = false
    private var awake: NSObjectProtocol?
    private var newsLanguage: Language?

    init() {
        update = AppUpdate(home: launcher.home, app: Bundle.main.bundleURL)
        do {
            let loaded = try AnantaCore.Settings.load(launcher.home)
            settings = loaded
            Language.current = loaded.language ?? .system()   // observers don't run inside init
        } catch { self.error = error.localizedDescription }
    }

    // MARK: - New versions and news

    /// Once the window is there. A problem of the last update is told here.
    func start() {
        guard !started else { return }
        started = true
        menuBarIcon.show(settings.menuBar)
        Task { await watch() }
        Task { await lookAround() }
    }
    private func lookAround() async {
        if let problem = update.takeProblem() { error = problem }
        Task {   // a version that crashes right after its start must not count as good
            try? await Task.sleep(for: .seconds(8))
            update.confirmStart()
        }
        NotificationCenter.default.addObserver(forName: NSApplication.willTerminateNotification, object: nil, queue: .main) { _ in
            MainActor.assumeIsolated {
                self.update.confirmStart()
                guard !self.replacing, self.settings.autoUpdate, self.update.preparedVersion != nil else { return }
                try? self.update.startHelper(.prepared, pid: getpid(), reopen: false)
            }
        }
        while !Task.isCancelled {
            if settings.autoUpdate { await lookForUpdate() }
            await loadNews()
            try? await Task.sleep(for: .seconds(6 * 3600))
        }
    }
    /// By itself it stays quiet about problems: no internet is nothing to bother anybody with.
    private func lookForUpdate() async {
        let update = update
        guard let release = try? await update.check(), release.version != update.badVersion else { return }
        found = release
        if (try? await Task.detached(priority: .utility) { try await update.prepare(release) { _, _ in } }.value) != nil { newVersion = release.version }
    }
    func checkForUpdate() {
        let update = update
        notice = nil
        perform(tr("새 버전 확인")) { _, progress in
            let release = try await update.check()
            await MainActor.run { self.found = release; self.newVersion = release?.version; if release == nil { self.notice = tr("최신 버전이에요") } }
            if let release { try await update.prepare(release, progress: progress) }
        }
    }
    /// Ends the app; the helper puts the other version in place and opens it.
    func replaceApp(with source: AppUpdate.Source) {
        let update = update, release = found
        perform(tr("런처를 바꾸는 중")) { _, progress in
            if source == .prepared, let release { try await update.prepare(release, progress: progress) }
            try await MainActor.run {
                // going back would be undone at once otherwise
                if source == .previous { self.settings.autoUpdate = false; self.saveSettings() }
                try update.startHelper(source, pid: getpid(), reopen: true)
                self.replacing = true
                NSApp.terminate(nil)
            }
        }
    }

    func loadNews() async {
        let language = Language.current
        if newsLanguage != language { news = [] }   // not the other language's
        if let items = await launcher.news(in: language), language == .current { news = items; newsLanguage = language }
    }
    func loadNewsIfNeeded() async { if newsLanguage != .current { await loadNews() } }

    func refresh() async {
        let launcher = launcher
        do {
            let new = try await Task.detached { try launcher.status() }.value
            let changed = new.officialLauncher != status?.officialLauncher || new.wineRunning != status?.wineRunning
            if new != status { status = new }
            let wanted = new.wineRunning && settings.keepAwake
            if wanted, awake == nil { awake = ProcessInfo.processInfo.beginActivity(options: [.idleDisplaySleepDisabled, .userInitiated], reason: "the game runs") }
            if !wanted, let token = awake { ProcessInfo.processInfo.endActivity(token); awake = nil }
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
            if !NSApp.isActive { NSApp.requestUserAttention(.informationalRequest) }   // one hop in the Dock: done
        }
    }

    func reinstallWine() { perform(tr("게임 실행 도구 받기")) { try await $0.reinstallWine(progress: $1) } }
    /// The button under Apple's license.
    func acceptD3DMetal() {
        askingForD3DMetal = false
        perform(tr("D3DMetal 받기")) { try await $0.installD3DMetal(progress: $1) }
    }
    func usePreviousWine() { perform(tr("이전 Wine으로 바꾸는 중")) { l, _ in try await l.usePreviousWine() } }
    func makeReport() {
        perform(tr("문제 보고 파일 만드는 중")) { [version = update.current ?? "-"] l, _ in
            let file = try await l.report(version: version)
            await MainActor.run { NSWorkspace.shared.activateFileViewerSelecting([file]) }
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
