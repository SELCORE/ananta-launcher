import Foundation

extension Launcher {
    /// Logs, settings and facts about this Mac in one zip, for asking somebody for help. Nothing is sent anywhere.
    public func report(version: String) async throws -> URL {
        let fm = FileManager.default, name = "ananta-report-\(Int(Date().timeIntervalSince1970))"
        let folder = home.cache.appending(path: name, directoryHint: .isDirectory), zip = home.root.appending(path: name + ".zip")
        try home.make(folder)
        defer { try? fm.removeItem(at: folder) }
        let s = try? status()
        let facts = ["launcher=\(version)", "macos=\(ProcessInfo.processInfo.operatingSystemVersionString)",
                     "chip=\(Self.sysctl("machdep.cpu.brand_string"))", "memory_gb=\(ProcessInfo.processInfo.physicalMemory >> 30)",
                     "free_gb=\((home.freeBytes ?? 0) >> 30)", "wine=\(s?.wine ?? "")", "d3dmetal=\(d3dMetalVersion ?? "")", "prefix=\(s?.prefixReady == true)",
                     "official_launcher=\(s?.officialLauncher ?? "")", "anti_cheats=\(antiCheats().map(\.rawValue).joined(separator: ","))"]
        try Self.scrub(facts.joined(separator: "\n") + "\n").write(to: folder.appending(path: "info.txt"), atomically: true, encoding: .utf8)
        let logs = (try? fm.contentsOfDirectory(at: home.logs, includingPropertiesForKeys: nil))?.filter { $0.pathExtension == "log" } ?? []
        for file in logs + [home.settings] {
            guard let handle = try? FileHandle(forReadingFrom: file) else { continue }
            defer { try? handle.close() }
            let end = (try? handle.seekToEnd()) ?? 0   // the end of a long log is what matters
            try? handle.seek(toOffset: end > 2 << 20 ? end - 2 << 20 : 0)
            let text = String(decoding: (try? handle.readToEnd()) ?? Data(), as: UTF8.self)
            try Self.scrub(text).write(to: folder.appending(path: file.lastPathComponent), atomically: true, encoding: .utf8)
        }
        guard try await Program.run(URL(fileURLWithPath: "/usr/bin/ditto"), ["-c", "-k", "--keepParent", folder.path, zip.path], within: 120) == 0 else {
            throw LauncherError("문제 보고 파일을 만들지 못했어요.")
        }
        return zip
    }

    /// Takes out the user's name, mail addresses and everything that looks like a login value.
    static func scrub(_ text: String, user: String = NSUserName(), folder: String = NSHomeDirectory()) -> String {
        var s = text.replacing(folder, with: "~")
        for prefix in ["/Users/", "\\Users\\", "\\users\\"] { s = s.replacing(prefix + user, with: prefix + "me") }
        s = s.replacing(/[A-Za-z0-9._%+\-]+@[A-Za-z0-9.\-]+\.[A-Za-z]{2,}/, with: "(mail)")
        s = s.replacing(/(?i)((?:token|key|secret|password|passwd|session|ticket|auth|sid|uid|sign)[A-Za-z_\-]*["']?\s*[=: ]\s*["']?)[^\s"'&,;]+/) { $0.1 + "(removed)" }
        return s.replacing(/[A-Za-z0-9+\/_\-]{40,}={0,2}/, with: "(removed)")
    }

    private static func sysctl(_ name: String) -> String {
        var size = 0
        guard sysctlbyname(name, nil, &size, nil, 0) == 0 else { return "" }
        var bytes = [CChar](repeating: 0, count: size)
        return sysctlbyname(name, &bytes, &size, nil, 0) == 0 ? String(cString: bytes) : ""
    }
}
