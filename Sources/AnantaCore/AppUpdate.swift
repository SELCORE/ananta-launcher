import Foundation

/// New versions of this launcher, from its releases on GitHub. Downloaded and checked while the app runs; put in place by
/// anantactl after the app has ended, so the app never changes under itself.
public struct AppUpdate: Sendable {
    public struct Release: Equatable, Sendable {
        public let version: String, url: URL, sha256: String
    }

    static let bundleID = "io.github.selcore.ananta-launcher"
    static let releases = "https://github.com/SELCORE/ananta-launcher/releases"
    static let feed = URL(string: "https://api.github.com/repos/SELCORE/ananta-launcher/releases?per_page=20")!

    public let home: Home, app: URL
    public init(home: Home, app: URL) { self.home = home; self.app = app }

    private var fm: FileManager { .default }
    private var folder: URL { home.root.appending(path: "update", directoryHint: .isDirectory) }
    var prepared: URL { folder.appending(path: "new.noindex/Ananta Launcher.app", directoryHint: .isDirectory) }
    var previous: URL { home.root.appending(path: "previous-app.noindex/Ananta Launcher.app", directoryHint: .isDirectory) }
    /// Lies there from the swap until the new app has started. Also how the helper tells the next start what went wrong.
    var unconfirmed: URL { folder.appending(path: "unconfirmed") }
    private var bad: URL { folder.appending(path: "bad") }
    /// A version that didn't start here. Not taken again without being asked.
    public var badVersion: String? { try? String(contentsOf: bad, encoding: .utf8) }
    private var problem: URL { folder.appending(path: "problem") }

    // MARK: - Versions

    static func info(_ app: URL, _ key: String) -> String? {
        (NSDictionary(contentsOf: app.appending(path: "Contents/Info.plist"))?[key]) as? String
    }
    public var current: String? { Self.info(app, "CFBundleShortVersionString") }
    /// What the update replaced last, to go back to.
    public var previousVersion: String? { Self.info(previous, "CFBundleShortVersionString") }
    public var preparedVersion: String? {
        Self.info(prepared, "CFBundleShortVersionString").flatMap { Self.isNewer($0, than: current) ? $0 : nil }
    }

    static func isNewer(_ a: String, than b: String?) -> Bool {
        guard let b else { return false }
        return a.compare(b, options: .numeric) == .orderedDescending
    }

    /// The newest release that has the zip with a checksum. Takes nothing that doesn't look exactly as expected.
    static func newest(in json: Data) throws -> Release? {
        struct Item: Decodable { let tag_name: String, draft: Bool, assets: [Asset] }
        struct Asset: Decodable { let name: String, digest: String?, browser_download_url: String }
        return try JSONDecoder().decode([Item].self, from: json).compactMap { item -> Release? in
            guard !item.draft, item.tag_name.wholeMatch(of: /v[0-9]+(\.[0-9]+){1,3}/) != nil,
                  let zip = item.assets.first(where: { $0.name == "AnantaLauncher.zip" }),
                  let digest = zip.digest, digest.wholeMatch(of: /sha256:[0-9a-f]{64}/) != nil,
                  zip.browser_download_url == "\(releases)/download/\(item.tag_name)/AnantaLauncher.zip",
                  let url = URL(string: zip.browser_download_url) else { return nil }
            return Release(version: String(item.tag_name.dropFirst()), url: url, sha256: String(digest.dropFirst(7)))
        }.max { isNewer($1.version, than: $0.version) }
    }

    /// nil: this is the newest one.
    public func check() async throws -> Release? {
        var request = URLRequest(url: Self.feed, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 20)
        request.setValue("application/vnd.github+json", forHTTPHeaderField: "Accept")
        guard let (data, response) = try? await URLSession.shared.data(for: request), (response as? HTTPURLResponse)?.statusCode == 200,
              let newest = try? Self.newest(in: data) else { throw LauncherError("새 버전을 확인하지 못했어요. 잠시 뒤에 다시 해 주세요.") }
        return Self.isNewer(newest.version, than: current) ? newest : nil
    }

    // MARK: - Getting it

    public func prepare(_ release: Release, progress: @escaping ProgressReport) async throws {
        if preparedVersion == release.version, (try? await verify(prepared, version: release.version)) != nil { return }
        let zip = home.cache.appending(path: "AnantaLauncher.zip")
        try await Download.fetch(release.url, to: zip, accept: { Download.isAllowed($0, domain: "github.com") || Download.isAllowed($0, domain: "githubusercontent.com") },
                                 label: tr("새 버전 받기"), progress: progress)
        defer { try? fm.removeItem(at: zip) }
        try await unpack(zip, release)
    }

    func unpack(_ zip: URL, _ release: Release) async throws {
        guard try Download.sha256(zip) == release.sha256 else { throw LauncherError("받은 새 버전이 올린 파일과 달라서 쓰지 않았어요.") }
        let new = prepared.deletingLastPathComponent()
        try? fm.removeItem(at: new)
        try home.make(new)
        do {
            guard try await Program.run(URL(fileURLWithPath: "/usr/bin/ditto"), ["-x", "-k", zip.path, new.path], within: 120) == 0 else { throw LauncherError("") }
            try await verify(prepared, version: release.version)
        } catch {
            try? fm.removeItem(at: new)
            throw LauncherError("새 버전이 이 맥에서 돌지 않아서 바꾸지 않았어요.")
        }
    }

    /// This launcher, this version, whole, and it really runs on this Mac.
    private func verify(_ app: URL, version: String) async throws {
        let tool = app.appending(path: "Contents/MacOS/anantactl")
        guard Self.info(app, "CFBundleIdentifier") == Self.bundleID, Self.info(app, "CFBundleShortVersionString") == version,
              try await Program.run(URL(fileURLWithPath: "/usr/bin/codesign"), ["--verify", "--deep", "--strict", app.path], within: 60) == 0,
              try await Program.run(tool, ["version"], within: 30) == 0 else { throw LauncherError("") }
    }

    // MARK: - Putting it in place

    public enum Source: String, Sendable { case prepared, previous }

    private func needPlace() throws {
        let parent = app.deletingLastPathComponent().path
        guard Self.info(app, "CFBundleIdentifier") == Self.bundleID, !app.path.contains("/AppTranslocation/"), fm.isWritableFile(atPath: parent) else {
            throw LauncherError("런처를 응용 프로그램 폴더로 옮긴 뒤 다시 열어 주세요.")
        }
    }

    /// Starts the helper, which waits until the app (`pid`) has ended. The caller ends the app right after.
    public func startHelper(_ source: Source, pid: Int32, reopen: Bool) throws {
        try needPlace()
        try home.make(folder)
        let helper = folder.appending(path: "anantactl")   // a copy: the one in the app is about to be moved
        try? fm.removeItem(at: helper)
        try fm.copyItem(at: app.appending(path: "Contents/MacOS/anantactl"), to: helper)
        var env = ProcessInfo.processInfo.environment
        env["ANANTA_HOME"] = home.root.path
        _ = try Program.start(helper, ["finish-update", app.path, source.rawValue, String(pid), reopen ? "open" : "quiet"], environment: env, folder: nil,
                              log: home.logs.appending(path: "update.log"))
    }

    public struct Starter: Sendable {
        var open: @Sendable (URL) -> Void
        var isRunning: @Sendable (URL) -> Bool
        /// Seconds the new app gets to start.
        var patience = 30.0
        public static let real = Starter(
            open: { _ = try? Program.start(URL(fileURLWithPath: "/usr/bin/open"), [$0.path], environment: nil, folder: nil, log: nil) },
            isRunning: { app in
                let tool = app.appending(path: "Contents/MacOS/AnantaLauncher").path
                return (try? Program.commandLines().contains { $0 == tool || $0.hasPrefix(tool + " ") }) ?? true
            })
    }

    /// The helper's part. What was there before is kept as the previous version. When the new app doesn't start, the old one comes back.
    public func finish(_ source: Source, pid: Int32?, reopen: Bool, starter: Starter = .real) async throws {
        if let pid {
            for _ in 0..<600 where kill(pid, 0) == 0 { try? await Task.sleep(for: .milliseconds(100)) }
            guard kill(pid, 0) != 0 else { return }
        }
        guard !starter.isRunning(app) else {   // opened again in the meantime: not under its feet, next time
            if pid == nil { throw LauncherError("런처를 끈 뒤 다시 시도해 주세요.") }
            return
        }
        do {
            try await home.changing {
                try needPlace()
                let from = source == .prepared ? prepared : previous
                guard let version = Self.info(from, "CFBundleShortVersionString"), (try? await verify(from, version: version)) != nil else {
                    throw LauncherError("새 버전이 이 맥에서 돌지 않아서 바꾸지 않았어요.")
                }
                try await swapIn(from)
                if source == .prepared { try? fm.removeItem(at: prepared.deletingLastPathComponent()) }
            }
        } catch {
            try? error.localizedDescription.write(to: problem, atomically: true, encoding: .utf8)
            if reopen { starter.open(app) }
            throw error
        }
        guard reopen else { return }
        try home.make(folder)
        try Data().write(to: unconfirmed)
        for _ in 0..<2 { if await starts(starter) { return } }   // twice: the Mac may be busy, or the user closed it at once
        try? fm.removeItem(at: unconfirmed)
        try? current?.write(to: bad, atomically: true, encoding: .utf8)
        try await home.changing {
            try await swapIn(previous)
            try? fm.removeItem(at: previous)   // the one that didn't start: nothing to go back to
        }
        try? tr("새 버전이 켜지지 않아서 원래 버전으로 되돌렸어요.").write(to: problem, atomically: true, encoding: .utf8)
        starter.open(app)
    }

    private func starts(_ starter: Starter) async -> Bool {
        starter.open(app)
        let end = ContinuousClock.now + .seconds(starter.patience)
        var seen = false
        while ContinuousClock.now < end {
            if !unconfirmed.exists { return true }
            let running = starter.isRunning(app)
            if seen, !running { try? await Task.sleep(for: .milliseconds(300)); return !unconfirmed.exists }   // came and went
            seen = seen || running
            try? await Task.sleep(for: .milliseconds(250))
        }
        return !unconfirmed.exists || starter.isRunning(app)   // slow, but alive
    }

    /// Both apps change places in one step, so there is an app at every moment. The one that was there becomes the previous one.
    private func swapIn(_ new: URL) async throws {
        let stage = app.deletingLastPathComponent().appending(path: ".Ananta Launcher.update.app", directoryHint: .isDirectory)
        try? fm.removeItem(at: stage)
        try fm.copyItem(at: new, to: stage)
        var swapped = false
        for _ in 0..<15 where !swapped {   // macOS holds on to an app that has just ended or come
            swapped = renamex_np(stage.path, app.path, UInt32(RENAME_SWAP)) == 0
            if !swapped { try? await Task.sleep(for: .milliseconds(200)) }
        }
        guard swapped else { try? fm.removeItem(at: stage); throw LauncherError("런처를 바꾸지 못했어요. 릴리스 페이지에서 직접 받아 주세요.") }
        try? fm.removeItem(at: previous)
        try? home.make(previous.deletingLastPathComponent())
        do { try fm.moveItem(at: stage, to: previous) } catch { try? fm.removeItem(at: stage) }
    }

    /// Called by the app once it has run for a while, or when the user quits it.
    public func confirmStart() { try? fm.removeItem(at: unconfirmed) }
    /// What went wrong with the last update, once.
    public func takeProblem() -> String? {
        defer { try? fm.removeItem(at: problem) }
        return try? String(contentsOf: problem, encoding: .utf8)
    }
}
