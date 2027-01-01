import XCTest
@testable import AnantaCore

/// Changes small fake apps in a throwaway folder. Nothing is downloaded and no app is opened.
final class UpdateTests: XCTestCase {
    private var root: URL!
    private var update: AppUpdate!
    private let fm = FileManager.default

    override func setUpWithError() throws {
        root = fm.temporaryDirectory.appending(path: "ananta update \(UUID().uuidString)")
        try fm.createDirectory(at: root, withIntermediateDirectories: true)
        update = AppUpdate(home: Home(root: root.appending(path: "home")), app: root.appending(path: "Apps/Ananta Launcher.app"))
    }
    override func tearDownWithError() throws { try fm.removeItem(at: root) }

    @discardableResult
    private func app(_ version: String, at place: URL, id: String = AppUpdate.bundleID, runs: Bool = true) throws -> URL {
        let tools = place.appending(path: "Contents/MacOS")
        try fm.createDirectory(at: tools, withIntermediateDirectories: true)
        let info: NSDictionary = ["CFBundleIdentifier": id, "CFBundleShortVersionString": version, "CFBundleExecutable": "AnantaLauncher", "CFBundlePackageType": "APPL"]
        try info.write(to: place.appending(path: "Contents/Info.plist"))
        for tool in ["anantactl", "AnantaLauncher"] {
            let file = tools.appending(path: tool)
            try "#!/bin/bash\nexit \(runs ? 0 : 1)\n".write(to: file, atomically: true, encoding: .utf8)
            try fm.setAttributes([.posixPermissions: 0o755], ofItemAtPath: file.path)
            try sign(file)
        }
        try sign(place)
        return place
    }
    private func sign(_ url: URL) throws {
        let p = try Process.run(URL(fileURLWithPath: "/usr/bin/codesign"), arguments: ["--force", "-s", "-", url.path])
        p.waitUntilExit()
        XCTAssertEqual(p.terminationStatus, 0)
    }
    private func zip(_ app: URL) throws -> URL {
        let file = root.appending(path: "a.zip")
        let p = try Process.run(URL(fileURLWithPath: "/usr/bin/ditto"), arguments: ["-c", "-k", "--keepParent", app.path, file.path])
        p.waitUntilExit()
        return file
    }
    private func release(_ version: String, _ zip: URL) throws -> AppUpdate.Release { .init(version: version, url: AppUpdate.feed, sha256: try Download.sha256(zip)) }
    private final class Opened: @unchecked Sendable { var count = 0 }
    /// `works`: versions that start. A new app that starts takes the mark away, like the real one.
    private func starter(_ opened: Opened, works: [String]) -> AppUpdate.Starter {
        let update = update!
        return .init(open: { app in
            opened.count += 1
            if let v = AppUpdate.info(app, "CFBundleShortVersionString"), works.contains(v) { try? FileManager.default.removeItem(at: update.unconfirmed) }
        }, isRunning: { _ in false }, patience: 0.3)
    }
    private func prepare(_ version: String) async throws {
        let file = try zip(app(version, at: root.appending(path: "new \(version)/Ananta Launcher.app")))
        try await update.unpack(file, release(version, file))
    }

    func testOnlyExactReleasesCount() throws {
        func item(_ tag: String, asset: String = "AnantaLauncher.zip", digest: String? = "sha256:" + String(repeating: "a", count: 64), url: String? = nil, draft: Bool = false) -> String {
            let link = url ?? "https://github.com/SELCORE/ananta-launcher/releases/download/\(tag)/AnantaLauncher.zip"
            return "{\"tag_name\":\"\(tag)\",\"draft\":\(draft),\"assets\":[{\"name\":\"\(asset)\",\"digest\":\(digest.map { "\"\($0)\"" } ?? "null"),\"browser_download_url\":\"\(link)\"}]}"
        }
        func newest(_ items: String...) throws -> String? { try AppUpdate.newest(in: Data("[\(items.joined(separator: ","))]".utf8))?.version }
        XCTAssertEqual(try newest(item("v0.9.0"), item("v0.10.0"), item("v0.2.0")), "0.10.0")
        XCTAssertNil(try newest(item("v1.0", digest: nil), item("v1.0", draft: true), item("v1.0", asset: "x.zip"), item("../v1"), item("v1.0", url: "https://example.com/AnantaLauncher.zip")))
        XCTAssertNil(try newest())
        XCTAssertTrue(AppUpdate.isNewer("0.10.0", than: "0.9.9"))
        XCTAssertFalse(AppUpdate.isNewer("0.3.0", than: "0.3.0"))
    }

    func testUpdateAndBackAgain() async throws {
        try app("1.0", at: update.app)
        try await prepare("1.1")
        XCTAssertEqual(update.preparedVersion, "1.1")
        let opened = Opened()
        try await update.finish(.prepared, pid: nil, reopen: true, starter: starter(opened, works: ["1.0", "1.1"]))
        XCTAssertEqual([update.current, update.previousVersion, update.preparedVersion], ["1.1", "1.0", nil])
        try await update.finish(.previous, pid: nil, reopen: false, starter: starter(opened, works: []))
        XCTAssertEqual([update.current, update.previousVersion], ["1.0", "1.1"])
        XCTAssertEqual(opened.count, 1)
        XCTAssertNil(update.takeProblem())
        XCTAssertEqual(try fm.contentsOfDirectory(atPath: update.app.deletingLastPathComponent().path), ["Ananta Launcher.app"], "nothing is left lying around")
    }

    func testAnAppThatDoesNotStartIsTakenBack() async throws {
        try app("1.0", at: update.app)
        try await prepare("1.1")
        let opened = Opened()
        try await update.finish(.prepared, pid: nil, reopen: true, starter: starter(opened, works: ["1.0"]))
        XCTAssertEqual([update.current, update.previousVersion, update.badVersion], ["1.0", nil, "1.1"])
        XCTAssertEqual(opened.count, 3, "two tries and the old one")
        XCTAssertTrue(update.takeProblem()?.contains("되돌렸어요") == true)
        XCTAssertNil(update.takeProblem(), "told once")
    }

    func testAnAppThatCrashesSoonIsTakenBack() async throws {
        try app("1.0", at: update.app)
        try await prepare("1.1")
        let asked = Opened()   // runs at the first two looks after each start, then it is gone
        let crashes = AppUpdate.Starter(open: { _ in asked.count = 0 }, isRunning: { _ in asked.count += 1; return asked.count > 1 && asked.count < 4 }, patience: 20)
        let start = ContinuousClock.now
        try await update.finish(.prepared, pid: nil, reopen: true, starter: crashes)
        XCTAssertEqual([update.current, update.badVersion], ["1.0", "1.1"])
        XCTAssertLessThan(ContinuousClock.now - start, .seconds(15), "no need to wait out the patience")
    }

    func testBadFilesChangeNothing() async throws {
        try app("1.0", at: update.app)
        let good = try zip(app("1.1", at: root.appending(path: "a/Ananta Launcher.app")))
        func fails(_ zip: URL, _ release: AppUpdate.Release, line: UInt = #line) async {
            do { try await update.unpack(zip, release); XCTFail("should fail", line: line) } catch {}
            XCTAssertNil(update.preparedVersion, line: line)
        }
        await fails(good, .init(version: "1.1", url: AppUpdate.feed, sha256: String(repeating: "0", count: 64)))
        try await fails(good, release("1.2", good))   // says another version than it is
        let other = try zip(app("1.1", at: root.appending(path: "b/Ananta Launcher.app"), id: "com.example.other"))
        try await fails(other, release("1.1", other))
        let dead = try zip(app("1.1", at: root.appending(path: "c/Ananta Launcher.app"), runs: false))
        try await fails(dead, release("1.1", dead))
        let changed = try app("1.1", at: root.appending(path: "d/Ananta Launcher.app"))
        try "more".write(to: changed.appending(path: "Contents/extra"), atomically: true, encoding: .utf8)
        let broken = try zip(changed)
        try await fails(broken, release("1.1", broken))
        do { try await update.finish(.prepared, pid: nil, reopen: false, starter: starter(Opened(), works: [])); XCTFail("nothing prepared") } catch {}
        XCTAssertEqual(update.current, "1.0")
    }

    func testARunningAppIsLeftAlone() async throws {
        try app("1.0", at: update.app)
        try await prepare("1.1")
        try await update.finish(.prepared, pid: 999_999, reopen: true, starter: .init(open: { _ in }, isRunning: { _ in true }))
        XCTAssertEqual([update.current, update.preparedVersion], ["1.0", "1.1"])
    }
}
