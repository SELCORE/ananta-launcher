import CryptoKit
import Foundation

public typealias ProgressReport = @Sendable (_ text: String, _ fraction: Double?) -> Void

enum Download {
    /// https only, and the server that really answers has to be on `domain`.
    static func isAllowed(_ url: URL?, domain: String) -> Bool {
        guard let url, url.scheme == "https", let host = url.host()?.lowercased() else { return false }
        return host == domain || host.hasSuffix("." + domain)
    }

    /// Downloads next to `file` and renames at the end, so a file with the final name is always complete.
    static func fetch(_ url: URL, to file: URL, accept: (URL?) -> Bool, label: String, progress: @escaping ProgressReport) async throws {
        guard accept(url) else { throw LauncherError("허용하지 않은 주소라서 받지 않았어요: %1", url.host() ?? url.absoluteString) }
        let watcher = Watcher { progress(label, $0) }
        let (temporary, response) = try await URLSession.shared.download(from: url, delegate: watcher)
        defer { try? FileManager.default.removeItem(at: temporary) }
        guard (response as? HTTPURLResponse)?.statusCode == 200 else { throw LauncherError("받지 못했어요 (%1). 인터넷 연결을 확인해 주세요.", label) }
        guard accept(response.url) else { throw LauncherError("예상과 다른 서버로 넘어가서 받지 않았어요: %1", response.url?.host() ?? "?") }
        guard response.expectedContentLength < 0 || response.expectedContentLength == temporary.fileBytes else {
            throw LauncherError("받은 파일의 크기가 맞지 않아요. 다시 시도해 주세요.")
        }
        try FileManager.default.createDirectory(at: file.deletingLastPathComponent(), withIntermediateDirectories: true)
        try? FileManager.default.removeItem(at: file)
        try FileManager.default.moveItem(at: temporary, to: file)
    }

    static func sha256(_ file: URL) throws -> String {
        let handle = try FileHandle(forReadingFrom: file)
        defer { try? handle.close() }
        var hash = SHA256()
        while let part = try handle.read(upToCount: 4 << 20), !part.isEmpty { hash.update(data: part) }
        return hash.finalize().map { String(format: "%02x", $0) }.joined()
    }

    private final class Watcher: NSObject, URLSessionTaskDelegate, @unchecked Sendable {
        private let report: @Sendable (Double) -> Void
        private var observation: NSKeyValueObservation?
        init(_ report: @escaping @Sendable (Double) -> Void) { self.report = report }
        func urlSession(_ session: URLSession, didCreateTask task: URLSessionTask) {
            observation = task.progress.observe(\.fractionCompleted) { [report] p, _ in report(p.fractionCompleted) }
        }
    }
}
