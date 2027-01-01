import Foundation

/// The Wine prefix.
struct WindowsEnvironment {
    let home: Home
    private let fm = FileManager.default
    init(_ home: Home) { self.home = home }

    /// Lies there while the prefix is being made. Wine creates drive_c long before it is done, so a prefix that was cut off
    /// looks fine without this (Silver Palace Launcher issue #17).
    private var making: URL { home.prefix.appending(path: ".ananta-making") }
    var isReady: Bool {
        home.driveC.appending(path: "windows/system32/kernel32.dll").fileBytes > 0 && !making.exists
            && home.prefix.appending(path: "system.reg").fileBytes > 0
    }

    /// The settings that Wine keeps in its registry. Written only when they changed, and only while nothing runs in this Wine.
    /// A failure doesn't stop the start: the values are tried again with the next one.
    func apply(_ settings: Settings, with runtime: WineRuntime) async throws {
        let values = [("RetinaMode", settings.retina), ("LeftCommandIsCtrl", settings.leftCommandIsControl)]
        let wanted = values.map { "\($0)=\($1)" }.joined(separator: "\n"), applied = home.prefix.appending(path: ".ananta-applied")
        guard (try? String(contentsOf: applied, encoding: .utf8)) != wanted else { return }
        try? fm.removeItem(at: applied)
        for (name, on) in values {
            let code = try? await Program.run(runtime.wine, ["reg", "add", #"HKCU\Software\Wine\Mac Driver"#, "/v", name, "/d", on ? "y" : "n", "/f"],
                                              environment: runtime.environment(settings), log: home.logs.appending(path: "settings.log"), within: 60)
            guard code == 0 else { return }
        }
        try? wanted.write(to: applied, atomically: true, encoding: .utf8)
    }

    /// Puts the chosen engine's files into Wine and lets Windows' system folder follow (wineboot -u).
    func apply(_ engine: GraphicsEngine, of d3dmetal: D3DMetal, with runtime: WineRuntime) async throws {
        guard d3dmetal.needsChange(engine) else { return }
        let log = home.logs.appending(path: "graphics.log")
        var env = runtime.environment(Settings())
        env["WINEDLLOVERRIDES"] = "mscoree,mshtml="
        env["WINEDEBUG"] = "err+all,fixme-all"
        do {
            try d3dmetal.put(engine)
            guard try await Program.run(runtime.wine, ["wineboot", "-u"], environment: env, log: log, within: 300) == 0 else { throw LauncherError("") }
            try await Program.run(runtime.server, ["-w"], environment: env, within: 60)
            try d3dmetal.done(engine)
        } catch {
            _ = try? await Program.run(runtime.server, ["-k"], environment: env, within: 10)
            throw LauncherError("그래픽 엔진을 바꾸지 못했어요. 로그: %1", log.path)
        }
    }

    func make(with runtime: WineRuntime, progress: @escaping ProgressReport) async throws {
        guard !isReady else { return }
        progress(tr("Windows 환경 만들기 (1~2분)"), nil)
        if home.prefix.exists {   // half made: set it aside instead of deleting, something may have been installed into it
            try fm.moveItem(at: home.prefix, to: home.root.appending(path: "prefix-broken-\(Int(Date().timeIntervalSince1970))"))
        }
        try home.make(home.prefix)
        try Data().write(to: making)
        var env = runtime.environment(Settings())
        env["WINEDLLOVERRIDES"] = "mscoree,mshtml="   // no Mono/Gecko windows: they would wait for a click
        env["WINEDEBUG"] = "err+all,fixme-all"
        let log = home.logs.appending(path: "wineboot.log")
        do {
            let code = try await Program.run(runtime.wine, ["wineboot", "-i"], environment: env, log: log, within: 600)
            // wineserver writes the registry when it ends
            try await Program.run(runtime.server, ["-w"], environment: env, within: 120)
            guard code == 0 else { throw LauncherError("") }
            try fm.removeItem(at: making)
            guard isReady else { try? Data().write(to: making); throw LauncherError("") }
        } catch {
            _ = try? await Program.run(runtime.server, ["-k"], environment: env, within: 10)
            throw LauncherError("Windows 환경을 만들지 못했어요. 로그: %1", log.path)
        }
    }
}
