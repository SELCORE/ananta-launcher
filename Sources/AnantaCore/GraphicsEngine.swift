import Foundation

/// What turns DirectX into Metal. DXMT lies in Wine already; D3DMetal is Apple's and comes after its license was accepted.
public enum GraphicsEngine: String, Codable, CaseIterable, Sendable {
    case d3dmetal, dxmt
    public var title: String { self == .d3dmetal ? "D3DMetal (DX11, DX12)" : "DXMT (DX10, DX11)" }
}

/// Apple's files from the Game Porting Toolkit, unchanged. Apple's license allows passing them on free of charge (2A(iii), 2C).
public struct D3DMetalRelease: Sendable {
    public let version: String, url: URL, sha256: String, license: URL, licenseSHA256: String, minimumMacOS: Int
    init(version: String, minimumMacOS: Int, sha256: String, licenseSHA256: String,
         from base: String = "https://github.com/SELCORE/silver-palace-launcher/releases/download/") {
        self.version = version; self.minimumMacOS = minimumMacOS; self.sha256 = sha256; self.licenseSHA256 = licenseSHA256
        url = URL(string: base + "d3dmetal-\(version)/gptk-\(version)-redist.tar.xz")!
        license = URL(string: base + "d3dmetal-\(version)/License.rtf")!
    }
    private static let all = [
        D3DMetalRelease(version: "4.0b4", minimumMacOS: 27, sha256: "d1584a694ef4b4d77b254f5154af0a71d123597a56562fd02e9598b8c272d713",
                        licenseSHA256: "5abb2d059be217663b00e8fd37e14411d374e11d17e3b744eebd49b8d17118c8"),
        D3DMetalRelease(version: "3.0", minimumMacOS: 15, sha256: "5a734e119e9f4190ecff42e9af5e7ae9ca3f5e0f151df869d2ced3f940abf130",
                        licenseSHA256: "5abb2d059be217663b00e8fd37e14411d374e11d17e3b744eebd49b8d17118c8"),
    ]
    /// The newest one that runs on this macOS.
    public static func newest(macOS: Int = ProcessInfo.processInfo.operatingSystemVersion.majorVersion) -> D3DMetalRelease? {
        all.first { $0.minimumMacOS <= macOS }
    }
}

struct D3DMetal {
    let home: Home
    private let fm = FileManager.default
    init(_ home: Home) { self.home = home }

    private var versionFile: URL { home.d3dmetal.appending(path: ".ananta-version") }
    var version: String? { line(versionFile) }
    private func line(_ file: URL) -> String? { (try? String(contentsOf: file, encoding: .utf8)).map { $0.trimmingCharacters(in: .whitespacesAndNewlines) } }

    private func fetch(_ url: URL, _ sha256: String, label: String, progress: @escaping ProgressReport) async throws -> URL {
        let file = home.cache.appending(path: sha256.prefix(12) + "-" + url.lastPathComponent)
        if !file.exists { try await Download.fetch(url, to: file, accept: { $0?.scheme == "https" }, label: label, progress: progress) }
        try check(file, sha256)
        return file
    }
    private func check(_ file: URL, _ sha256: String) throws {
        guard try Download.sha256(file) == sha256 else {
            if file.path.hasPrefix(home.cache.path) { try? fm.removeItem(at: file) }   // so the next try downloads it again
            throw Self.bad
        }
    }
    private static var bad: LauncherError { LauncherError("받은 파일이 올려 둔 것과 달라서 쓰지 않았어요. 다시 시도해 주세요.") }

    func license(_ release: D3DMetalRelease) async throws -> URL {
        try await fetch(release.license, release.licenseSHA256, label: tr("Apple 사용권 (D3DMetal)"), progress: { _, _ in })
    }

    /// Next to Wine, not into it: `apply` does that before a start. Apple's signature is checked as well as the checksum.
    func install(_ release: D3DMetalRelease, archive: URL?, license: URL, signed: Bool = true, progress: @escaping ProgressReport) async throws {
        let file: URL
        if let archive { file = archive; try check(file, release.sha256) }
        else { file = try await fetch(release.url, release.sha256, label: tr("D3DMetal 받기"), progress: progress) }
        let fresh = home.root.appending(path: "d3dmetal-new", directoryHint: .isDirectory)
        try? fm.removeItem(at: fresh)
        try home.make(fresh)
        defer { try? fm.removeItem(at: fresh) }
        let log = home.logs.appending(path: "unpack.log")
        guard try await Program.run(URL(fileURLWithPath: "/usr/bin/tar"), ["-xf", file.path, "-C", fresh.path], log: log, within: 300) == 0 else { throw Self.bad }
        let lib = fresh.appending(path: "redist/lib")
        if signed {
            let code = try await Program.run(URL(fileURLWithPath: "/usr/bin/codesign"),
                                             ["-v", "-R=anchor apple", lib.appending(path: "external/D3DMetal.framework").path], log: log, within: 120)
            guard code == 0 else { throw Self.bad }
        }
        // Apple's Read Me: these two carry DLSS over to MetalFX once they have their real names
        for (folder, end) in [("x86_64-windows", "dll"), ("x86_64-unix", "so")] {
            let d = lib.appending(path: "wine/" + folder), from = d.appending(path: "nvngx-on-metalfx." + end), to = d.appending(path: "nvngx." + end)
            if isThere(from) { try? fm.removeItem(at: to); try fm.moveItem(at: from, to: to) }
        }
        try? fm.removeItem(at: lib.appending(path: "License.rtf"))
        try fm.copyItem(at: license, to: lib.appending(path: "License.rtf"))   // has to stay with the files
        try (release.version + "\n").write(to: lib.appending(path: versionFile.lastPathComponent), atomically: true, encoding: .utf8)
        try? fm.removeItem(at: home.d3dmetal)
        try fm.moveItem(at: lib, to: home.d3dmetal)
        if archive == nil { try? fm.removeItem(at: file) }
    }

    // MARK: - Into Wine

    /// What the two engines have in common. Not winemetal: DXMT's 32-bit half, which D3DMetal doesn't replace, needs it.
    /// Not d3d9 either: D3DMetal has none, and Qt programs don't start without it.
    private static let names: Set = ["d3d10", "d3d10_1", "d3d10core", "d3d11", "d3d12", "d3d12core", "dxgi", "atidxx64", "nvapi64", "nvngx"]
    private static let folders = ["x86_64-windows", "x86_64-unix"]
    private var mark: URL { home.wine.appending(path: ".ananta-graphics") }
    private var originals: URL { home.wine.appending(path: ".ananta-dxmt", directoryHint: .isDirectory) }
    private var external: URL { home.wine.appending(path: "lib/external", directoryHint: .isDirectory) }

    /// D3DMetal only once it is there.
    func engine(for settings: Settings) -> GraphicsEngine { version == nil ? .dxmt : settings.engine }
    private func wanted(_ engine: GraphicsEngine) -> String { engine == .dxmt ? "dxmt" : "d3dmetal \(version ?? "")" }
    func needsChange(_ engine: GraphicsEngine) -> Bool { (line(mark) ?? (originals.exists ? "cut off" : "dxmt")) != wanted(engine) }

    /// Puts the engine's files into Wine. Only while nothing runs in it. The mark is away during the change and written by
    /// `done` at the very end, so a change that was cut off is done again at the next start.
    func put(_ engine: GraphicsEngine) throws {
        let wine = home.wine.appending(path: "lib/wine")
        try? fm.removeItem(at: mark)
        if !originals.exists {   // Wine as it was unpacked. Under its real name only when it is complete
            let copy = home.wine.appending(path: ".ananta-dxmt-new", directoryHint: .isDirectory)
            try? fm.removeItem(at: copy)
            for folder in Self.folders {
                try home.make(copy.appending(path: folder))
                for file in try files(wine.appending(path: folder)) { try fm.copyItem(at: file, to: copy.appending(path: folder + "/" + file.lastPathComponent)) }
            }
            try fm.moveItem(at: copy, to: originals)
        }
        let source = engine == .dxmt ? originals : home.d3dmetal.appending(path: "wine")
        for folder in Self.folders {
            for file in try files(wine.appending(path: folder)) { try fm.removeItem(at: file) }
            for file in try files(source.appending(path: folder)) { try fm.copyItem(at: file, to: wine.appending(path: folder + "/" + file.lastPathComponent)) }
        }
        try? fm.removeItem(at: external)
        if engine == .d3dmetal { try fm.copyItem(at: home.d3dmetal.appending(path: "external"), to: external) }
    }
    func done(_ engine: GraphicsEngine) throws { try wanted(engine).write(to: mark, atomically: true, encoding: .utf8) }

    private func files(_ folder: URL) throws -> [URL] {
        guard folder.exists else { return [] }
        return try fm.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil)
            .filter { ["dll", "so"].contains($0.pathExtension) && Self.names.contains($0.deletingPathExtension().lastPathComponent) }
    }
    /// Also true for a link whose target is somewhere else.
    private func isThere(_ file: URL) -> Bool { (try? fm.attributesOfItem(atPath: file.path)) != nil }
}
