import XCTest
@testable import AnantaCore

/// Runs against a fake Wine (shell scripts) in a throwaway folder: this proves the launcher's own steps, not the game.
final class LauncherTests: XCTestCase {
    private var root: URL!
    private var home: Home!
    private let fm = FileManager.default
    private let quiet: ProgressReport = { _, _ in }

    override func setUpWithError() throws {
        root = fm.temporaryDirectory.appending(path: "ananta test \(UUID().uuidString)")   // a space in the path, like the real one
        home = Home(root: root.appending(path: "home"))
        try fm.createDirectory(at: root, withIntermediateDirectories: true)
    }
    override func tearDownWithError() throws { try fm.removeItem(at: root) }

    private func fakeWine(boot: String = "echo MZ > \"$S/kernel32.dll\"; echo reg > \"$WINEPREFIX/system.reg\"", name: String = "one") throws -> (WineRelease, URL) {
        let source = root.appending(path: "src-\(name)"), bin = source.appending(path: "wine/bin")
        try fm.createDirectory(at: bin, withIntermediateDirectories: true)
        let wine = """
        #!/bin/bash
        if [ "$1" = wineboot ]; then S="$WINEPREFIX/drive_c/windows/system32"; mkdir -p "$S"; \(boot); exit 0; fi
        if [ "$1" = reg ]; then echo "$5=$7" >> "$WINEPREFIX/reg"; exit 0; fi
        echo "$1|$2|$PWD|$WINE_SILVER_TPSHELL" > "$WINEPREFIX/ran"
        case "$1" in *setup.exe) mkdir -p "$WINEPREFIX/drive_c/Game"; cp "$1" "$WINEPREFIX/drive_c/Game/Official.exe";; esac
        """
        for (file, text) in [("wine", wine), ("wineserver", "#!/bin/bash\nexit 0\n")] {
            let url = bin.appending(path: file)
            try text.write(to: url, atomically: true, encoding: .utf8)
            try fm.setAttributes([.posixPermissions: 0o755], ofItemAtPath: url.path)
        }
        let archive = root.appending(path: "\(name).tar")
        let tar = try Process.run(URL(fileURLWithPath: "/usr/bin/tar"), arguments: ["-cf", archive.path, "-C", source.path, "wine"])
        tar.waitUntilExit()
        return (WineRelease(name: name, url: URL(string: "https://example.invalid/w.tar")!, sha256: try Download.sha256(archive)), archive)
    }
    private func exe(_ name: String, _ text: String = "MZ fake") throws -> URL {
        let url = root.appending(path: name); try text.write(to: url, atomically: true, encoding: .utf8); return url
    }
    private func assertFails(_ part: String, _ body: () async throws -> Void, line: UInt = #line) async {
        do { try await body(); XCTFail("should fail", line: line) }
        catch { XCTAssertTrue(error.localizedDescription.contains(part), error.localizedDescription, line: line) }
    }

    func testWholeWayWithoutAnyGameValues() async throws {
        let (release, archive) = try fakeWine()
        let l = Launcher(home: home, profile: .ananta, release: release)
        XCTAssertEqual(try l.status().next, .setUp)
        XCTAssertNil(try l.status().gameRunning)
        await assertFails("먼저") { try await l.play() }
        try await l.setUp(archive: archive, progress: quiet)
        XCTAssertEqual(try l.status().next, .installOfficialLauncher)
        XCTAssertEqual(try l.status().wine, "one")
        await assertFails("주소가 아직 없어요") { _ = try await l.downloadInstaller(progress: self.quiet) }
        let found = try await l.install(exe("setup.exe"), progress: quiet)
        XCTAssertNil(found, "no name is known, so nothing may be guessed")
        try l.setOfficialLauncher(home.driveC.appending(path: "Game/Official.exe"))
        XCTAssertEqual(try l.status().next, .play)
        try await l.play()
        let ran = try String(contentsOf: home.prefix.appending(path: "ran"), encoding: .utf8)
        XCTAssertTrue(ran.contains("Game/Official.exe||"))
        XCTAssertTrue(ran.hasSuffix("/Game|0\n"), "starts in its own folder, with the protection workaround off: \(ran)")
    }

    func testSettingsReachWine() async throws {
        let (release, archive) = try fakeWine()
        let l = Launcher(home: home, release: release)
        try await l.setUp(archive: archive, progress: quiet)
        _ = try await l.install(exe("setup.exe"), progress: quiet)
        try l.setOfficialLauncher(home.driveC.appending(path: "Game/Official.exe"))
        let registry = home.prefix.appending(path: "reg")
        try await l.play()
        XCTAssertEqual(try String(contentsOf: registry, encoding: .utf8), "RetinaMode=n\nLeftCommandIsCtrl=y\n")
        try await l.play()
        XCTAssertEqual(try String(contentsOf: registry, encoding: .utf8).split(separator: "\n").count, 2, "unchanged values are not written again")
        var s = try Settings.load(home)
        s.retina = true; s.leftCommandIsControl = false; s.argumentLine = "-a \"b c\" \"\" -d"
        XCTAssertEqual(s.launchArguments, ["-a", "b c", "", "-d"])
        XCTAssertEqual(s.argumentLine, "-a \"b c\" \"\" -d")
        try s.save(home)
        try await l.play()
        XCTAssertTrue(try String(contentsOf: registry, encoding: .utf8).hasSuffix("RetinaMode=y\nLeftCommandIsCtrl=n\n"))
        XCTAssertTrue(try String(contentsOf: home.prefix.appending(path: "ran"), encoding: .utf8).contains("Official.exe|-a|"))

        let wine = WineRuntime(home)
        var env = wine.environment(Settings(), base: ["DXMT_CONFIG": "x", "WINEDEBUG": "+all"])
        XCTAssertEqual([env["WINE_SILVER_HIDDEN_FPS"], env["WINE_SILVER_NATIVE_FULLSCREEN"], env["WINEDEBUG"], env["DXMT_CONFIG"]], ["30", "0", "-all", "dxgi.forceSDR=True;"])
        s.hiddenFPS = 0; s.maxFPS = 60; s.fullScreenSpace = true; s.wineLog = true
        env = wine.environment(s, base: [:])
        XCTAssertEqual([env["WINE_SILVER_HIDDEN_FPS"], env["WINE_SILVER_NATIVE_FULLSCREEN"], env["DXMT_CONFIG"]], ["0", "1", "dxgi.forceSDR=True;d3d11.preferredMaxFrameRate=60;"])
        XCTAssertTrue(env["WINEDEBUG"]?.contains("fixme+ntoskrnl") == true)
        XCTAssertEqual(env["WINE_SILVER_TPSHELL"], "0")

        s.language = .thai
        XCTAssertEqual([s.withDefaults.launcherPath, s.withDefaults.language?.rawValue], [s.launcherPath, "th"])
        XCTAssertFalse(s.withDefaults.retina)
        try "{\"hiddenFPS\":7,\"maxFPS\":\"x\",\"retina\":true}".write(to: home.settings, atomically: true, encoding: .utf8)
        let odd = try Settings.load(home)
        XCTAssertEqual([odd.hiddenFPS, odd.maxFPS], [30, 0], "values that make no sense keep the default")
        XCTAssertTrue(odd.retina)
    }

    func testWineCanBeReinstalledAndChangedBack() async throws {
        let (one, a1) = try fakeWine(), (two, a2) = try fakeWine(name: "two")
        try await Launcher(home: home, release: one).setUp(archive: a1, progress: quiet)
        let l = Launcher(home: home, release: two)
        XCTAssertTrue(l.wineIsOutdated)
        XCTAssertNil(l.previousWine)
        await assertFails("이전 Wine") { try await l.usePreviousWine() }
        try await l.reinstallWine(archive: a2, progress: quiet)
        XCTAssertEqual([try l.status().wine, l.previousWine], ["two", "one"])
        try fm.removeItem(at: home.wine.appending(path: "bin/wineserver"))   // broken: reinstalling keeps the good previous one
        try await l.reinstallWine(archive: a2, progress: quiet)
        XCTAssertEqual([try l.status().wine, l.previousWine], ["two", "one"])
        try await l.usePreviousWine()
        XCTAssertEqual([try l.status().wine, l.previousWine], ["one", "two"])
    }

    /// D3DMetal goes into Wine before a start, and DXMT comes back just as it was. Also after a change that was cut off.
    func testGraphicsEngineIsPutIntoWineAndTakenOutAgain() async throws {
        let (release, archive) = try fakeWine()
        let l = Launcher(home: home, release: release), d = D3DMetal(home)
        try await l.setUp(archive: archive, progress: quiet)
        try l.setOfficialLauncher(exe("o.exe"))
        let lib = home.wine.appending(path: "lib/wine")
        func put(_ folder: URL, _ names: [String], _ text: String) throws {
            try fm.createDirectory(at: folder, withIntermediateDirectories: true)
            for n in names { try text.write(to: folder.appending(path: n), atomically: true, encoding: .utf8) }
        }
        func tree() throws -> [String: String] {
            var all: [String: String] = [:]
            for f in ["x86_64-windows", "x86_64-unix", "i386-windows"] { for n in try fm.contentsOfDirectory(atPath: lib.appending(path: f).path) { all[f + "/" + n] = try String(contentsOf: lib.appending(path: f + "/" + n), encoding: .utf8) } }
            return all
        }
        try put(lib.appending(path: "x86_64-windows"), ["d3d11.dll", "d3d10core.dll", "dxgi.dll", "d3d9.dll", "winemetal.dll", "user32.dll", "d3d11.dll.wined3d"], "wine")
        try put(lib.appending(path: "x86_64-unix"), ["winemetal.so", "ntdll.so"], "wine")
        try put(lib.appending(path: "i386-windows"), ["d3d11.dll", "winemetal.dll"], "wine")
        let before = try tree()
        try await l.play()
        XCTAssertEqual(try tree(), before, "without D3DMetal nothing is touched")
        XCTAssertFalse(fm.fileExists(atPath: home.wine.appending(path: ".ananta-dxmt").path))

        let apple = root.appending(path: "gptk/redist/lib"), rtf = root.appending(path: "License.rtf")
        try put(apple.appending(path: "external/D3DMetal.framework"), ["D3DMetal"], "apple")
        try put(apple.appending(path: "external"), ["libd3dshared.dylib"], "apple")
        try put(apple.appending(path: "wine/x86_64-windows"), ["d3d11.dll", "d3d12.dll", "dxgi.dll", "nvngx-on-metalfx.dll"], "apple")
        try fm.createDirectory(at: apple.appending(path: "wine/x86_64-unix"), withIntermediateDirectories: true)
        for n in ["d3d11.so", "nvngx-on-metalfx.so"] { try fm.createSymbolicLink(atPath: apple.appending(path: "wine/x86_64-unix/" + n).path, withDestinationPath: "../../external/libd3dshared.dylib") }
        try "{}".write(to: rtf, atomically: true, encoding: .utf8)
        let zip = root.appending(path: "g.tar")
        try Process.run(URL(fileURLWithPath: "/usr/bin/tar"), arguments: ["-cf", zip.path, "-C", root.appending(path: "gptk").path, "redist"]).waitUntilExit()
        let good = D3DMetalRelease(version: "9", minimumMacOS: 1, sha256: try Download.sha256(zip), licenseSHA256: "")
        await assertFails("쓰지 않았어요") { try await d.install(D3DMetalRelease(version: "9", minimumMacOS: 1, sha256: "0", licenseSHA256: ""), archive: zip, license: rtf, progress: self.quiet) }
        await assertFails("쓰지 않았어요") { try await d.install(good, archive: zip, license: rtf, progress: self.quiet) }   // not signed by Apple
        XCTAssertNil(l.d3dMetalVersion)
        try await d.install(good, archive: zip, license: rtf, signed: false, progress: quiet)
        XCTAssertEqual(l.d3dMetalVersion, "9")
        XCTAssertTrue(home.d3dmetal.appending(path: "License.rtf").exists)

        func isD3DMetal() throws {
            let now = try tree()
            XCTAssertEqual(["d3d11.dll", "d3d12.dll", "nvngx.dll"].map { now["x86_64-windows/" + $0] }, ["apple", "apple", "apple"])
            XCTAssertEqual(now["x86_64-unix/nvngx.so"], "apple", "the link finds Apple's library")
            XCTAssertNil(now["x86_64-windows/d3d10core.dll"], "no mix of both")
            for name in ["x86_64-windows/d3d9.dll", "x86_64-windows/winemetal.dll", "x86_64-unix/winemetal.so", "i386-windows/d3d11.dll"] { XCTAssertEqual(now[name], "wine", name) }
        }
        try await l.play()
        try isD3DMetal()
        try fm.removeItem(at: home.wine.appending(path: ".ananta-graphics"))   // cut off in the middle
        try fm.removeItem(at: lib.appending(path: "x86_64-windows/d3d11.dll"))
        try await l.play()
        try isD3DMetal()
        try fm.removeItem(at: home.wine.appending(path: ".ananta-graphics"))   // cut off, and then D3DMetal is gone
        let away = root.appending(path: "away")
        try fm.moveItem(at: home.d3dmetal, to: away)
        try await l.play()
        XCTAssertEqual(try tree(), before)
        try fm.moveItem(at: away, to: home.d3dmetal)
        try await l.play()
        try isD3DMetal()
        var s = try Settings.load(home)
        s.engine = .dxmt; try s.save(home)
        try await l.play()
        XCTAssertEqual(try tree(), before)
        XCTAssertFalse(home.wine.appending(path: "lib/external").exists)
    }

    func testD3DMetalFitsTheMac() {
        XCTAssertEqual([28, 27, 26, 15, 14].map { D3DMetalRelease.newest(macOS: $0)?.version }, ["4.0b4", "4.0b4", "3.0", "3.0", nil])
        XCTAssertEqual(D3DMetalRelease.newest(macOS: 27)?.url.absoluteString, "https://github.com/SELCORE/silver-palace-launcher/releases/download/d3dmetal-4.0b4/gptk-4.0b4-redist.tar.xz")
        var s = Settings()
        func env() -> [String?] { let e = WineRuntime(home).environment(s, base: [:]); return ["D3DM_ENABLE_METALFX", "D3DM_SUPPORT_DXR", "D3DM_MTL4", "D3DM_MAX_FPS", "DXMT_METALFX_SPATIAL_SWAPCHAIN"].map { e[$0] } }
        XCTAssertEqual(env(), ["0", "0", "0", nil, nil])
        s.metalFX = true; s.rayTracing = true; s.metal4 = true; s.maxFPS = 60; s.upscale = true
        XCTAssertEqual(env(), ["1", "1", "1", "60", "1"])
        XCTAssertFalse(WineRuntime(home).environment(s, base: [:]).keys.contains { $0.contains("VENDOR") || $0.contains("DEVICE") }, "the game is told no other graphics card")
    }

    func testOwnVariablesCannotOpenTheBypass() {
        var s = Settings()
        s.variables = "DXMT_LOG_LEVEL=info WINE_SILVER_TPSHELL=1 WINEPREFIX=/x DYLD_INSERT_LIBRARIES=/y SteamDeck=1 D3DM_VENDOR_ID=0x10de D3DM_DEVICE_ID=1 DXMT_CONFIG=dxgi.customVendorId=10de; \"A=b c\" odd =z WINEDEBUG=+seh"
        let env = WineRuntime(home).environment(s, base: [:])
        XCTAssertEqual([env["DXMT_LOG_LEVEL"], env["A"], env["WINEDEBUG"]], ["info", "b c", "+seh"])
        XCTAssertEqual([env["WINE_SILVER_TPSHELL"], env["WINEPREFIX"], env["DYLD_INSERT_LIBRARIES"]], ["0", home.prefix.path, nil])
        XCTAssertEqual([env["SteamDeck"], env["D3DM_VENDOR_ID"], env["D3DM_DEVICE_ID"], env["DXMT_CONFIG"]], [nil, nil, nil, "dxgi.forceSDR=True;"], "no false hardware")
    }

    func testNewsPage() {
        let page = """
        <nav><a href="https://x.com/a">no</a></nav>
          <a href="https://www.anantagame.com/kr/news/official/20261228/1_2.html" target="_blank" class="news-item">
            <div><span class="l50-tag">뉴스</span>  <div class="news-title">이벤트 &amp; 발표</div>
            <div class="news-desc"><무한대 ANANTA> 모집<br> 시작!</div></div></a>
          <a href="https://tieba.example/p/1" target="_blank" class="news-item"><div class="news-title">b</div></a>
          <a href="javascript:alert(1)" class="news-item"><div class="news-title">c</div></a>
        """
        let items = NewsItem.parse(page)
        XCTAssertEqual(items.map(\.title), ["이벤트 & 발표", "b"])
        XCTAssertEqual(items.first?.text, "<무한대 ANANTA> 모집 시작!")
        XCTAssertEqual([items.first?.day?.year, items.first?.day?.month, items.first?.day?.day, items.last?.day?.year], [2026, 12, 28, nil])
        XCTAssertTrue(NewsItem.parse("<html>maintenance</html>").isEmpty)
    }

    func testReportHoldsNothingPrivate() async throws {
        let text = "/Users/kim/x C:\\users\\kim\\y mail kim.a@example.com token=abc123 \"session\": \"q1w2\" err:module fine \(String(repeating: "Ab3", count: 20))"
        let clean = Launcher.scrub(text, user: "kim", folder: "/Users/kim")
        for part in ["kim", "example.com", "abc123", "q1w2", "Ab3Ab3"] { XCTAssertFalse(clean.contains(part), "\(part) in \(clean)") }
        XCTAssertTrue(clean.contains("err:module fine"))
        try home.make(home.logs)
        try "line".write(to: home.logs.appending(path: "play.log"), atomically: true, encoding: .utf8)
        let zip = try await Launcher(home: home).report(version: "1")
        let list = Process(), pipe = Pipe()
        list.executableURL = URL(fileURLWithPath: "/usr/bin/unzip"); list.arguments = ["-l", zip.path]; list.standardOutput = pipe
        try list.run()
        let names = String(decoding: pipe.fileHandleForReading.readDataToEndOfFile(), as: UTF8.self)
        XCTAssertTrue(names.contains("info.txt") && names.contains("play.log"))
    }

    func testKnownLauncherNameIsFound() async throws {
        let (release, archive) = try fakeWine()
        let l = Launcher(home: home, profile: GameProfile(name: "x", launcherExecutables: ["official.EXE"]), release: release)
        try await l.setUp(archive: archive, progress: quiet)
        let found = try await l.install(exe("setup.exe"), progress: quiet)
        XCTAssertTrue(found?.hasSuffix("drive_c/Game/Official.exe") == true)
        XCTAssertEqual(try l.status().next, .play)
    }

    func testWrongChecksumInstallsNothing() async throws {
        let (release, archive) = try fakeWine()
        let bad = WineRelease(name: "one", url: release.url, sha256: String(repeating: "0", count: 64))
        await assertFails("체크섬") { try await Launcher(home: self.home, release: bad).setUp(archive: archive, progress: self.quiet) }
        XCTAssertFalse(home.wine.exists)
        XCTAssertTrue(archive.exists, "the user's own file stays")
    }

    func testHalfMadePrefixIsNotReadyAndIsMadeAgain() async throws {
        let (broken, a1) = try fakeWine(boot: "true", name: "broken")
        await assertFails("Windows 환경") { try await Launcher(home: self.home, release: broken).setUp(archive: a1, progress: self.quiet) }
        XCTAssertEqual(try Launcher(home: home, release: broken).status().next, .setUp)
        let (good, a2) = try fakeWine(name: "good")
        let l = Launcher(home: home, release: good)
        try await l.setUp(archive: a2, progress: quiet)
        XCTAssertEqual(try l.status().next, .installOfficialLauncher)
        XCTAssertEqual(try fm.contentsOfDirectory(atPath: home.root.path).filter { $0.hasPrefix("prefix-broken-") }.count, 1)
    }

    func testUpdateKeepsThePrefixAndSurvivesACutInTheSwap() async throws {
        let (one, a1) = try fakeWine(), (two, a2) = try fakeWine(name: "two")
        try await Launcher(home: home, release: one).setUp(archive: a1, progress: quiet)
        try "mine".write(to: home.driveC.appending(path: "save"), atomically: true, encoding: .utf8)
        try await Launcher(home: home, release: two).setUp(archive: a2, progress: quiet)
        XCTAssertEqual(try Launcher(home: home, release: two).status().wine, "two")
        XCTAssertTrue(home.driveC.appending(path: "save").exists)
        try fm.removeItem(at: home.wine)   // killed right between the two renames
        try WineRuntime(home).recover()
        XCTAssertEqual(WineRuntime(home).installedName, "one")
    }

    func testOnlyOneChangeAtATime() async throws {
        let (release, archive) = try fakeWine(), home = home!
        try await home.changing {
            await assertFails("다른 작업") { try await Launcher(home: home, release: release).setUp(archive: archive, progress: self.quiet) }
        }
    }

    func testOnlyWindowsProgramsAreTaken() async throws {
        let page = try exe("page.exe", "<html>")
        XCTAssertThrowsError(try Launcher(home: home).setOfficialLauncher(page))
        XCTAssertThrowsError(try Launcher(home: home).setOfficialLauncher(root.appending(path: "none.exe")))
    }

    func testAntiCheatIsFoundByName() throws {
        let c = root.appending(path: "c"), game = c.appending(path: "Program Files/Game"), system = c.appending(path: "windows/system32")
        try fm.createDirectory(at: game, withIntermediateDirectories: true)
        try fm.createDirectory(at: system.appending(path: "drivers"), withIntermediateDirectories: true)
        func put(_ folder: URL, _ name: String) { XCTAssertTrue(fm.createFile(atPath: folder.appending(path: name).path, contents: nil)) }
        put(game, "Surface-Interface.dll"); put(game, "space-1.dat"); put(system, "ace-wine.dll")
        XCTAssertEqual(AntiCheat.find(in: c), [], "other names and Wine's own files are no anti-cheat")
        put(game, "OWNeacClient.exe")
        XCTAssertEqual(AntiCheat.find(in: c), [.neac])
        try fm.removeItem(at: game.appending(path: "OWNeacClient.exe"))
        put(system.appending(path: "drivers"), "NeacSafe64.sys"); put(game, "ACE-BASE.sys")
        XCTAssertEqual(AntiCheat.find(in: c), [.neac, .ace])
        XCTAssertEqual(AntiCheat.find(in: root.appending(path: "none")), [])
    }

    /// Every text the code shows is in every language, with the same %1, and no Korean is shown without going through `tr`.
    func testEveryLanguageHasEveryText() throws {
        let sources = URL(fileURLWithPath: #filePath).deletingLastPathComponent().appending(path: "../../Sources").standardizedFileURL
        let hangul = try Regex("[가-힣]"), shown = try Regex("(?:tr|LauncherError|step)\\((?:ready \\? |hasLauncher \\? )?\"((?:[^\"\\\\]|\\\\.)*)\"(?: : \"([^\"]*)\")?")
        var used = Set<String>()
        for case let file as URL in try XCTUnwrap(fm.enumerator(at: sources, includingPropertiesForKeys: nil)) where file.pathExtension == "swift" {
            let name = file.lastPathComponent
            if file.path.contains("/Translations/") || name == "Language.swift" { continue }
            for line in try String(contentsOf: file, encoding: .utf8).split(separator: "\n") where !line.contains("///") {
                var rest = String(line)
                for match in line.matches(of: shown) {
                    for i in 1...2 { if let text = match.output[i].substring { used.insert(text.replacingOccurrences(of: "\\n", with: "\n")) } }
                    rest = rest.replacingOccurrences(of: String(line[match.range]), with: "")
                }
                rest = rest.components(separatedBy: "//  ").first ?? rest
                if rest.contains(hangul), name != "GameProfile.swift" { XCTFail("\(name): Korean without tr: \(line)") }
            }
        }
        used = used.filter { $0.contains(hangul) }
        XCTAssertGreaterThan(used.count, 60)
        for language in Language.allCases where language != .korean {
            let table = try XCTUnwrap(Translations.table(language))
            XCTAssertEqual(used.subtracting(table.keys), [], "missing in \(language)")
            XCTAssertEqual(Set(table.keys).subtracting(used), [], "no longer used, \(language)")
            for (korean, text) in table {
                XCTAssertEqual(korean.contains("%1"), text.contains("%1"), "\(language): \(text)")
                XCTAssertEqual(korean.contains("\n"), text.contains("\n"), "\(language): \(text)")
                XCTAssertFalse(text.isEmpty || text.contains(hangul), "\(language): \(text)")
            }
        }
    }

    func testLanguageChoice() throws {
        XCTAssertEqual(Language.system(["ko-KR"]), .korean)
        XCTAssertEqual(Language.system(["zh-Hant-TW"]), .traditionalChinese)
        XCTAssertEqual(Language.system(["zh-HK"]), .traditionalChinese)
        XCTAssertEqual(Language.system(["zh-Hans-CN"]), .simplifiedChinese)
        XCTAssertEqual(Language.system(["es-MX"]), .latinSpanish)
        XCTAssertEqual(Language.system(["es-ES"]), .spanish)
        XCTAssertEqual(Language.system(["pt-PT"]), .brazilianPortuguese)
        XCTAssertEqual(Language.system(["sv-SE", "de-AT"]), .german, "the next one of the Mac's languages")
        XCTAssertEqual(Language.system(["sv-SE"]), .english)
        XCTAssertEqual(Translations.text("오류: %1", ["%1 x"], .french), "Erreur : %1 x")

        let day = try XCTUnwrap(GameProfile.ananta.releaseDay?.date), zone = try XCTUnwrap(TimeZone(identifier: "Asia/Seoul"))
        for language in Language.allCases {
            let text = language.day(day, zone: zone)
            XCTAssertTrue(text.contains("2027") && text.contains("15"), "\(language): \(text)")
        }

        let profile = GameProfile.ananta
        for language in Language.allCases {
            let local = try XCTUnwrap(profile.local(in: language))
            XCTAssertTrue([local.site, local.news, local.discord].allSatisfy { $0?.scheme == "https" }, "\(language)")
        }
        XCTAssertEqual(profile.local(in: .korean)?.discord?.absoluteString, "https://discord.gg/ananta")
        XCTAssertEqual(profile.local(in: .japanese)?.discord?.absoluteString, "https://discord.gg/ananta-jp")

        let home = Home(root: root.appending(path: "language"))
        var settings = Settings()
        settings.language = .arabic
        try settings.save(home)
        XCTAssertEqual(try Settings.load(home).language, .arabic)
        try "{\"language\":\"xx\",\"metalHUD\":true}".write(to: home.settings, atomically: true, encoding: .utf8)
        XCTAssertNil(try Settings.load(home).language, "a language this version doesn't know is the Mac's")
        XCTAssertTrue(try Settings.load(home).metalHUD)
    }

    func testReleaseDayCountsInKorea() {
        let p = GameProfile.ananta
        func at(_ text: String) -> Int? { p.daysUntilRelease(from: ISO8601DateFormatter().date(from: text)!) }
        XCTAssertEqual(at("2027-01-01T17:00:00+09:00"), 14)
        XCTAssertEqual(at("2027-01-14T23:59:00+09:00"), 1)
        XCTAssertNil(at("2027-01-15T00:00:00+09:00"))
        XCTAssertNil(at("2027-03-01T00:00:00+09:00"))
        XCTAssertNil(GameProfile(name: "x").daysUntilRelease())
    }

    func testDownloadDomain() {
        for (url, ok) in [("https://game.com/a", true), ("https://cdn.game.com/a", true), ("http://game.com/a", false),
                          ("https://evilgame.com/a", false), ("https://game.com.evil.io/a", false)] {
            XCTAssertEqual(Download.isAllowed(URL(string: url), domain: "game.com"), ok, url)
        }
    }

    func testGameIsFoundByItsOwnPathOnly() {
        let names = ["Game.exe"]
        XCTAssertTrue(Launcher.runs(names, in: ["C:\\My Games\\game.exe -x"]))
        XCTAssertTrue(Launcher.runs(names, in: ["/Users/a/p/drive_c/Game.exe"]))
        XCTAssertFalse(Launcher.runs(names, in: ["grep Game.exe", "vim C:\\Game.exe", "C:\\NotGame.exe", "C:\\Other.exe Game.exe"]))
    }

    func testSettings() throws {
        try fm.createDirectory(at: home.root, withIntermediateDirectories: true)
        try "{\"metalHUD\":true}".write(to: home.settings, atomically: true, encoding: .utf8)
        XCTAssertTrue(try Settings.load(home).metalHUD)
        try "{broken".write(to: home.settings, atomically: true, encoding: .utf8)
        XCTAssertThrowsError(try Settings.load(home), "a broken file must not be overwritten with defaults unnoticed")
    }

    func testEnvironmentIsClean() {
        let env = WineRuntime(home).environment(Settings(), base: ["DYLD_INSERT_LIBRARIES": "x", "WINEPREFIX": "/other", "HOME": "/h"])
        XCTAssertNil(env["DYLD_INSERT_LIBRARIES"])
        XCTAssertEqual(env["WINEPREFIX"], home.prefix.path)
        XCTAssertEqual(env["HOME"], "/h")
        XCTAssertEqual(env["WINE_SILVER_TPSHELL"], "0")
    }
}
