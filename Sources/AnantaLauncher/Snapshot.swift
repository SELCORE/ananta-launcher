import AnantaCore
import SwiftUI

/// Pictures of the screens for checking the layout. No window and no screen recording, so macOS asks for nothing.
@MainActor
enum Snapshot {
    static func write(to folder: URL) -> Never {
        Task {
            try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            let model = Model()
            await model.loadHero()
            await model.loadNews()
            typealias S = Launcher.Status
            let empty = S(wine: nil, prefixReady: false, officialLauncher: nil, wineRunning: false, gameRunning: nil, next: .setUp)
            let ready = S(wine: "w", prefixReady: true, officialLauncher: nil, wineRunning: false, gameRunning: nil, next: .installOfficialLauncher)
            let play = S(wine: "w", prefixReady: true, officialLauncher: "/a/OfficialLauncher.exe", wineRunning: false, gameRunning: nil, next: .play)
            let hero = model.hero
            for language in Language.allCases {
                let to = folder.appending(path: language.rawValue)
                try? FileManager.default.createDirectory(at: to, withIntermediateDirectories: true)
                model.settings.language = language
                await model.loadNews()
                model.hero = hero; model.antiCheats = [.neac]; model.daysLeft = 14
                model.status = empty; save(MainView(model: model), to, "1-first")
                model.work = tr("게임 실행 도구 받기"); model.fraction = 0.42; save(MainView(model: model), to, "2-working")
                model.work = nil; model.status = ready; model.error = LauncherError("게임 실행 도구의 체크섬이 달라서 설치하지 않았어요. 다시 시도해 주세요.").message
                save(MainView(model: model), to, "3-ready-error")
                model.error = nil; model.newVersion = "9.9.9"; save(MainView(model: model), to, "3-update"); model.newVersion = nil; model.daysLeft = nil; model.status = play; save(MainView(model: model), to, "4-play")
                save(NewsPanel(model: model, page: model.launcher.profile.local(in: language)?.news, close: {}).environment(\.colorScheme, .dark).foregroundStyle(.white), to, "7-news")
                save(D3DMetalPanel(model: model, close: {}, text: String(repeating: "License text. ", count: 200)).environment(\.colorScheme, .dark).foregroundStyle(.white), to, "8-license")
                for tab in SettingsPanel.Tab.allCases {
                    save(SettingsPanel(model: model, moving: .constant(true), close: {}, tab: tab).environment(\.colorScheme, .dark).foregroundStyle(.white), to, "5-settings-\(tab)")
                }
                model.hero = nil; model.status = ready; save(MainView(model: model), to, "6-no-video")
            }
            exit(0)
        }
        NSApplication.shared.setActivationPolicy(.prohibited)
        NSApplication.shared.run()
        exit(1)
    }
    private static func save(_ view: some View, _ folder: URL, _ name: String) {
        // in a window like the real one, because the hidden title bar moves things; it is never shown
        let host = NSHostingView(rootView: view)
        let window = NSWindow(contentRect: CGRect(origin: .zero, size: host.fittingSize),
                              styleMask: [.titled, .closable, .miniaturizable, .fullSizeContentView], backing: .buffered, defer: false)
        window.isReleasedWhenClosed = false
        window.titlebarAppearsTransparent = true
        window.titleVisibility = .hidden
        window.appearance = NSAppearance(named: .darkAqua)
        window.contentView = host
        window.setContentSize(MainView.size)
        host.layoutSubtreeIfNeeded()
        guard let frame = host.superview, let picture = frame.bitmapImageRepForCachingDisplay(in: frame.bounds) else { return }
        frame.cacheDisplay(in: frame.bounds, to: picture)
        if folder.lastPathComponent == "ko" { print(name, "content", host.fittingSize, "top inset", host.safeAreaInsets.top, "window", window.frame.size) }
        try? picture.representation(using: .png, properties: [:])?.write(to: folder.appending(path: name + ".png"))
    }
}
