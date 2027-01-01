import Foundation

/// The data folder and the names in it. Separate from Silver Palace Launcher's folder on purpose.
public struct Home: Sendable {
    public let root: URL
    public init(root: URL) { self.root = root }

    /// ANANTA_HOME wins, so tests and trials never touch the real data.
    public static func standard(environment: [String: String] = ProcessInfo.processInfo.environment) -> Home {
        if let path = environment["ANANTA_HOME"], !path.isEmpty { return Home(root: URL(fileURLWithPath: path, isDirectory: true)) }
        return Home(root: URL.applicationSupportDirectory.appending(path: "Ananta Launcher", directoryHint: .isDirectory))
    }

    public var settings: URL { root.appending(path: "settings.json") }
    public var wine: URL { root.appending(path: "wine", directoryHint: .isDirectory) }
    public var previousWine: URL { root.appending(path: "wine-previous", directoryHint: .isDirectory) }
    var d3dmetal: URL { root.appending(path: "d3dmetal", directoryHint: .isDirectory) }
    public var prefix: URL { root.appending(path: "prefix", directoryHint: .isDirectory) }
    public var driveC: URL { prefix.appending(path: "drive_c", directoryHint: .isDirectory) }
    public var cache: URL { root.appending(path: "cache", directoryHint: .isDirectory) }
    public var logs: URL { root.appending(path: "logs", directoryHint: .isDirectory) }
    /// Free space where the data is, with what macOS clears when it is needed.
    var freeBytes: Int64? {
        var folder = root
        while !folder.exists, folder.pathComponents.count > 1 { folder.deleteLastPathComponent() }
        return (try? folder.resourceValues(forKeys: [.volumeAvailableCapacityForImportantUsageKey]))?.volumeAvailableCapacityForImportantUsage
    }
    var lock: URL { root.appending(path: ".lock") }

    func make(_ folder: URL) throws { try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true) }

    /// Only one change at a time, also between the app and anantactl. The system drops the lock when the process ends.
    func changing<T>(_ body: () async throws -> T) async throws -> T {
        try make(root)
        let fd = open(lock.path, O_RDWR | O_CREAT | O_CLOEXEC, 0o644)
        guard fd >= 0 else { throw LauncherError("데이터 폴더에 쓸 수 없어요: %1", root.path) }
        defer { close(fd) }
        guard flock(fd, LOCK_EX | LOCK_NB) == 0 else { throw LauncherError("다른 작업이 진행 중이에요. 끝난 뒤 다시 시도해 주세요.") }
        return try await body()
    }
}

extension URL {
    var exists: Bool { FileManager.default.fileExists(atPath: path) }
    var fileBytes: Int64 { ((try? FileManager.default.attributesOfItem(atPath: path))?[.size] as? Int64) ?? 0 }
}
