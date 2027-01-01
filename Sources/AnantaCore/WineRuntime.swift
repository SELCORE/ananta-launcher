import Foundation

/// The Wine build this launcher installs: one exact file, known by its checksum.
public struct WineRelease: Sendable {
    public let name: String, url: URL, sha256: String
    public init(name: String, url: URL, sha256: String) { self.name = name; self.url = url; self.sha256 = sha256 }

    /// Silver Wine, made for Silver Palace. Whether ANANTA runs on it is not known yet. It has the Windows kernel functions that
    /// anti-cheat drivers ask for, so that they can load and do their work (docs/GAME-FACTS.ko.md).
    public static let pinned = WineRelease(
        name: "silver-wine-cx26.3.0-dxmt0.81-sp17",
        url: URL(string: "https://github.com/SELCORE/silver-palace-launcher/releases/download/wine-sp17/silver-wine-cx26.3.0-dxmt0.81-sp17.tar.xz")!,
        sha256: "b480caa4dc8a7ac86f10e7a70d59956b7e0581a8744fdc2351e1a6a4a714630e")
}

struct WineRuntime {
    let home: Home
    private let fm = FileManager.default
    init(_ home: Home) { self.home = home }

    private var nameFile: URL { home.wine.appending(path: ".ananta-runtime") }
    var wine: URL { home.wine.appending(path: "bin/wine") }
    var server: URL { home.wine.appending(path: "bin/wineserver") }
    var isReady: Bool { fm.isExecutableFile(atPath: wine.path) && fm.isExecutableFile(atPath: server.path) }
    var installedName: String? { isReady ? name(nameFile) : nil }
    var previousName: String? { name(home.previousWine.appending(path: nameFile.lastPathComponent)) }
    private func name(_ file: URL) -> String? {
        (try? String(contentsOf: file, encoding: .utf8)).map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
    }

    /// The two change places in one step, so going back can be undone the same way.
    func usePrevious() throws {
        guard previousName != nil, isReady, renamex_np(home.previousWine.path, home.wine.path, UInt32(RENAME_SWAP)) == 0 else {
            throw LauncherError("되돌릴 이전 Wine이 없어요.")
        }
    }

    /// Killed between the two renames of `install`: the old Wine is still there under its other name.
    func recover() throws {
        if !home.wine.exists, home.previousWine.exists { try fm.moveItem(at: home.previousWine, to: home.wine) }
    }

    /// `archive`: a file that is already here. The checksum is checked either way, before anything is unpacked.
    func install(_ release: WineRelease, archive: URL? = nil, keepPrevious: Bool = true, progress: @escaping ProgressReport) async throws {
        let file: URL
        if let archive { file = archive } else {
            file = home.cache.appending(path: release.url.lastPathComponent)
            if !file.exists {
                try await Download.fetch(release.url, to: file, accept: { $0?.scheme == "https" }, label: tr("게임 실행 도구 받기"), progress: progress)
            }
        }
        progress(tr("게임 실행 도구 확인"), nil)
        guard try Download.sha256(file) == release.sha256 else {
            if archive == nil { try? fm.removeItem(at: file) }   // so the next try downloads it again
            throw LauncherError("게임 실행 도구의 체크섬이 달라서 설치하지 않았어요. 다시 시도해 주세요.")
        }

        progress(tr("게임 실행 도구 풀기"), nil)
        let fresh = home.root.appending(path: "wine-new", directoryHint: .isDirectory)
        try? fm.removeItem(at: fresh)
        try home.make(fresh)
        defer { try? fm.removeItem(at: fresh) }
        let code = try await Program.run(URL(fileURLWithPath: "/usr/bin/tar"), ["-xf", file.path, "-C", fresh.path],
                                         log: home.logs.appending(path: "unpack.log"), within: 900)
        let unpacked = fresh.appending(path: "wine", directoryHint: .isDirectory)
        guard code == 0, fm.isExecutableFile(atPath: unpacked.appending(path: "bin/wine").path),
              fm.isExecutableFile(atPath: unpacked.appending(path: "bin/wineserver").path) else {
            throw LauncherError("게임 실행 도구를 풀지 못했어요. 디스크 공간을 확인해 주세요.")
        }
        try (release.name + "\n").write(to: unpacked.appending(path: ".ananta-runtime"), atomically: true, encoding: .utf8)

        try recover()
        if !keepPrevious, home.wine.exists {   // the same Wine again: the broken copy isn't worth keeping, the one before it is
            guard renamex_np(unpacked.path, home.wine.path, UInt32(RENAME_SWAP)) == 0 else { throw LauncherError("게임 실행 도구를 풀지 못했어요. 디스크 공간을 확인해 주세요.") }
        } else {
            try? fm.removeItem(at: home.previousWine)
            if home.wine.exists { try fm.moveItem(at: home.wine, to: home.previousWine) }
            do { try fm.moveItem(at: unpacked, to: home.wine) } catch { try? recover(); throw error }
        }
        if archive == nil { try? fm.removeItem(at: file) }   // 300 MB that nothing needs any more
    }

    func environment(_ settings: Settings, base: [String: String] = ProcessInfo.processInfo.environment) -> [String: String] {
        var env = base.filter { !$0.key.hasPrefix("DYLD_") && !$0.key.hasPrefix("WINE") }
        let lib = home.wine.appending(path: "lib").path
        env["WINEPREFIX"] = home.prefix.path
        env["WINEDEBUG"] = settings.wineLog ? "-all,err+all,fixme+ntoskrnl" : "-all"
        env["WINEMSYNC"] = "1"
        env["WINEESYNC"] = "1"
        env["WINE_SILVER_TPSHELL"] = "0"   // stays off: it gives a protection module false answers, that is a bypass
        env["ROSETTA_ADVERTISE_AVX"] = "1"
        env["DYLD_FALLBACK_LIBRARY_PATH"] = "\(lib):\(lib)/external:/usr/lib"
        env["DYLD_FALLBACK_FRAMEWORK_PATH"] = "\(lib)/external"
        env["MTL_HUD_ENABLED"] = settings.metalHUD ? "1" : "0"
        env["WINE_SILVER_HIDDEN_FPS"] = String(settings.hiddenFPS)
        env["WINE_SILVER_NATIVE_FULLSCREEN"] = settings.fullScreenSpace ? "1" : "0"
        // SDR only: DXMT calls an XDR screen HDR10, and games that draw HDR on it look washed out
        env["DXMT_CONFIG"] = "dxgi.forceSDR=True;" + (settings.maxFPS > 0 ? "d3d11.preferredMaxFrameRate=\(settings.maxFPS);" : "")
        if settings.upscale { env["DXMT_METALFX_SPATIAL_SWAPCHAIN"] = "1" }
        // what each one does: Apple's Read Me of the Game Porting Toolkit. Ray tracing is on by itself from M3 on, so "0" has to be said
        env["D3DM_ENABLE_METALFX"] = settings.metalFX ? "1" : "0"
        env["D3DM_SUPPORT_DXR"] = settings.rayTracing ? "1" : "0"
        env["D3DM_MTL4"] = settings.metal4 ? "1" : "0"
        if settings.maxFPS > 0 { env["D3DM_MAX_FPS"] = String(settings.maxFPS) }
        for word in Settings.words(settings.variables) {
            guard let at = word.firstIndex(of: "="), at != word.startIndex else { continue }
            let name = String(word[..<at])
            if !Self.fixed.contains(name), !["DYLD_", "D3DM_DEVICE_"].contains(where: name.hasPrefix), !word.contains("dxgi.custom") { env[name] = String(word[word.index(after: at)...]) }
        }
        return env
    }
    /// Not for the user's own variables: where the data is, the bypass that stays off, and everything that tells the game it runs
    /// on other hardware (docs/GAME-FACTS.ko.md).
    private static let fixed: Set = ["WINEPREFIX", "WINE_SILVER_TPSHELL", "SteamDeck", "D3DM_VENDOR_ID"]
}
