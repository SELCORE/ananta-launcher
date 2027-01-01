import AppKit   // reads the license, which is RTF

/// What the app and anantactl can do. Both go through here, so they can't behave differently.
public struct Launcher: Sendable {
    public let home: Home, profile: GameProfile, release: WineRelease
    public init(home: Home = .standard(), profile: GameProfile = .ananta, release: WineRelease = .pinned) {
        self.home = home; self.profile = profile; self.release = release
    }

    public enum Step: String, Sendable { case setUp, installOfficialLauncher, play }
    public struct Status: Equatable, Sendable {
        public var wine: String?
        public var prefixReady: Bool
        public var officialLauncher: String?
        public var wineRunning: Bool
        public var gameRunning: Bool?   // nil: the game's file name is not known yet
        public var next: Step

        public init(wine: String?, prefixReady: Bool, officialLauncher: String?, wineRunning: Bool, gameRunning: Bool?, next: Step) {
            self.wine = wine; self.prefixReady = prefixReady; self.officialLauncher = officialLauncher
            self.wineRunning = wineRunning; self.gameRunning = gameRunning; self.next = next
        }
    }

    private var runtime: WineRuntime { WineRuntime(home) }
    private var windows: WindowsEnvironment { WindowsEnvironment(home) }
    private var d3dmetal: D3DMetal { D3DMetal(home) }

    public func status() throws -> Status {
        let settings = try Settings.load(home)
        let running = try Program.commandLines()
        let ready = runtime.isReady && windows.isReady
        let official = settings.launcherPath.flatMap { FileManager.default.fileExists(atPath: $0) ? $0 : nil }
        return Status(wine: runtime.installedName, prefixReady: windows.isReady, officialLauncher: official,
                      wineRunning: wineRuns(running),
                      gameRunning: profile.gameExecutables.isEmpty ? nil : wineRuns(running) && Self.runs(profile.gameExecutables, in: running),
                      next: !ready ? .setUp : official == nil ? .installOfficialLauncher : .play)
    }

    private func wineRuns(_ lines: [String]) -> Bool {
        let roots = Set([home.wine.path, home.wine.resolvingSymlinksInPath().path])
        return lines.contains { line in line.contains("bin/wineserver") && roots.contains { line.hasPrefix($0 + "/") } }
    }
    /// A Windows program's command line starts with its own path; a name inside another program's arguments doesn't count.
    static func runs(_ names: [String], in lines: [String]) -> Bool {
        lines.contains { line in
            let l = line.lowercased()
            let windowsPath = l.dropFirst().hasPrefix(":\\") || l.dropFirst().hasPrefix(":/") || l.hasPrefix("/")
            guard windowsPath, let end = l.range(of: ".exe") else { return false }
            let file = l[..<end.upperBound].split(whereSeparator: { $0 == "\\" || $0 == "/" }).last.map(String.init)
            return names.contains { $0.lowercased() == file }
        }
    }

    private func needStopped() throws {
        if wineRuns(try Program.commandLines()) { throw LauncherError("게임이나 공식 런처가 켜져 있어요. 끈 뒤 다시 시도해 주세요.") }
    }
    private func needReady() throws {
        guard runtime.isReady, windows.isReady else { throw LauncherError("먼저 게임 실행 도구를 준비해 주세요.") }
    }

    /// Wine unpacked, its archive, and the Windows environment, with room to spare.
    private static let neededBytes: Int64 = 4 << 30

    /// A launcher update can come with another Wine.
    public var wineIsOutdated: Bool { runtime.installedName.map { $0 != release.name } ?? false }
    /// The Wine from before the last change, to go back to.
    public var previousWine: String? { runtime.previousName }

    /// Downloads and unpacks Wine again. The Windows environment and the game stay.
    public func reinstallWine(archive: URL? = nil, progress: @escaping ProgressReport) async throws {
        try await home.changing {
            try needStopped()
            try await runtime.install(release, archive: archive, keepPrevious: wineIsOutdated, progress: progress)
        }
    }
    public func usePreviousWine() async throws {
        try await home.changing { try needStopped(); try runtime.usePrevious() }
    }

    /// nil: not downloaded yet.
    public var d3dMetalVersion: String? { d3dmetal.version }
    /// Apple's license, for reading before `installD3DMetal`.
    public func d3dMetalLicense() async throws -> String {
        guard let release = D3DMetalRelease.newest() else { throw LauncherError("D3DMetal은 macOS 15부터 돼요.") }
        let data = try Data(contentsOf: await d3dmetal.license(release))
        return try NSAttributedString(data: data, options: [.documentType: NSAttributedString.DocumentType.rtf], documentAttributes: nil).string
    }
    /// Only after the user has accepted Apple's license.
    public func installD3DMetal(progress: @escaping ProgressReport) async throws {
        guard let release = D3DMetalRelease.newest() else { throw LauncherError("D3DMetal은 macOS 15부터 돼요.") }
        try await home.changing {
            try needStopped()
            try await d3dmetal.install(release, archive: nil, license: d3dmetal.license(release), progress: progress)
            var settings = try Settings.load(home)
            settings.engine = .d3dmetal
            try settings.save(home)
        }
    }

    /// Wine and the Windows environment. Does only what is missing. `archive`: a Wine archive that is already on this Mac.
    public func setUp(archive: URL? = nil, progress: @escaping ProgressReport) async throws {
        try await home.changing {
            try needStopped()
            guard FileManager.default.fileExists(atPath: "/Library/Apple/usr/libexec/oah/libRosettaRuntime") else {
                throw LauncherError("Rosetta 2가 필요해요. 터미널에서 실행해 주세요: softwareupdate --install-rosetta")
            }
            if let free = home.freeBytes, free < Self.neededBytes {
                throw LauncherError("디스크 공간이 모자라요. %1GB 넘게 비워 주세요.", String(Self.neededBytes >> 30))
            }
            try runtime.recover()
            if runtime.installedName != release.name { try await runtime.install(release, archive: archive, progress: progress) }
            try await windows.make(with: runtime, progress: progress)
            progress(tr("준비가 끝났어요"), 1)
        }
    }

    public func downloadInstaller(progress: @escaping ProgressReport) async throws -> URL {
        guard let url = profile.installerURL, let domain = profile.installerDomain else {
            throw LauncherError("공식 설치 파일 주소가 아직 없어요. 받아 둔 설치 파일을 직접 골라 주세요.")
        }
        let file = home.cache.appending(path: "official-installer.exe")
        try await Download.fetch(url, to: file, accept: { Download.isAllowed($0, domain: domain) }, label: tr("공식 설치 파일 받기"), progress: progress)
        try Self.checkWindowsProgram(file)
        return file
    }

    /// Runs the official installer. The user clicks through it and accepts its terms.
    /// Answers the official launcher when it was found by name, otherwise the user has to pick it.
    public func install(_ installer: URL, progress: @escaping ProgressReport) async throws -> String? {
        try Self.checkWindowsProgram(installer)
        return try await home.changing {
            try needReady(); try needStopped()
            progress(tr("공식 설치 창에서 설치를 마쳐 주세요"), nil)
            let log = home.logs.appending(path: "installer.log")
            do {
                try await Program.run(runtime.wine, [installer.path], environment: runtime.environment(Settings.load(home)),
                                      folder: installer.deletingLastPathComponent(), log: log, within: 6 * 3600)
            } catch is Program.TimedOut { throw LauncherError("설치가 너무 오래 걸려서 멈췄어요. 로그: %1", log.path) }
            guard let found = findOfficialLauncher() else { return nil }
            try remember(found)
            return found.path
        }
    }

    /// The video for the first screen: the one on this Mac, or downloaded once. nil without one: the app draws its own background.
    public func heroVideo() async -> URL? {
        guard let url = profile.heroVideo, let host = url.host() else { return nil }
        let file = home.cache.appending(path: "art/" + url.lastPathComponent)   // the name changes when the site changes the video
        if !file.exists { try? await Download.fetch(url, to: file, accept: { Download.isAllowed($0, domain: host) }, label: "", progress: { _, _ in }) }
        return file.exists ? file : nil
    }

    /// The anti-cheats whose files lie in the Windows drive. Only looks. Slow with a whole game in there, so not part of `status`.
    public func antiCheats() -> [AntiCheat] { AntiCheat.find(in: home.driveC) }

    func findOfficialLauncher() -> URL? {
        let names = Set(profile.launcherExecutables.map { $0.lowercased() })
        guard !names.isEmpty, let files = FileManager.default.enumerator(at: home.driveC, includingPropertiesForKeys: nil) else { return nil }
        for case let file as URL in files {
            if file.lastPathComponent.lowercased() == "windows", file.deletingLastPathComponent().lastPathComponent == "drive_c" { files.skipDescendants() }
            else if names.contains(file.lastPathComponent.lowercased()) { return file }
        }
        return nil
    }

    public func setOfficialLauncher(_ file: URL) throws {
        try Self.checkWindowsProgram(file)
        try remember(file)
    }
    private func remember(_ file: URL) throws {
        var settings = try Settings.load(home)
        settings.launcherPath = file.path
        try settings.save(home)
    }

    /// Starts the official launcher and returns. The game itself is started there, by the user: this launcher never reads or
    /// passes on login values, changes game files, or touches the anti-cheat.
    public func play() async throws {
        try await home.changing {
            try needReady()
            let settings = try Settings.load(home)
            guard let path = settings.launcherPath, FileManager.default.fileExists(atPath: path) else {
                throw LauncherError("공식 런처를 찾지 못했어요. 설치하거나 실행 파일을 골라 주세요.")
            }
            try needStopped()
            try await windows.apply(d3dmetal.engine(for: settings), of: d3dmetal, with: runtime)
            try await windows.apply(settings, with: runtime)
            let file = URL(fileURLWithPath: path)
            let process = try Program.start(runtime.wine, [path] + settings.launchArguments, environment: runtime.environment(settings),
                                            folder: file.deletingLastPathComponent(), log: home.logs.appending(path: "play.log"))
            try? await Task.sleep(for: .seconds(1))
            if !process.isRunning, process.terminationStatus != 0 {
                throw LauncherError("공식 런처가 바로 꺼졌어요. 로그: %1", home.logs.appending(path: "play.log").path)
            }
        }
    }

    /// Ends everything in this launcher's Wine, and only there.
    public func stop() async throws {
        guard runtime.isReady else { return }
        try await Program.run(runtime.server, ["-k"], environment: runtime.environment(Settings()), within: 15)
    }

    static func checkWindowsProgram(_ file: URL) throws {
        let head = (try? FileHandle(forReadingFrom: file)).flatMap { h -> Data? in defer { try? h.close() }; return try? h.read(upToCount: 2) }
        guard head == Data("MZ".utf8) else { throw LauncherError("Windows 실행 파일(.exe)이 아니에요: %1", file.lastPathComponent) }
    }
}
