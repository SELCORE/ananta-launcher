import Foundation
import AnantaCore

setvbuf(stdout, nil, _IOLBF, 0)
let launcher = Launcher()
if let chosen = (try? Settings.load(launcher.home))?.language { Language.current = chosen }
let usage = [
    ("status", tr("지금 상태 (key=value)")),
    ("setup [wine.tar.xz]", tr("Wine과 Windows 환경 준비 (파일을 주면 내려받지 않아요)")),
    ("install [setup.exe]", tr("공식 설치 파일 실행")),
    ("set-launcher <exe>", tr("공식 런처 실행 파일 정하기")),
    ("d3dmetal [--accept]", tr("D3DMetal의 Apple 사용권 보기 (--accept: 동의하고 받기)")),
    ("anti-cheat", tr("설치된 게임에 든 안티치트 이름 (보기만 해요)")),
    ("report", tr("문제 보고 파일 만들기 (보내지는 않아요)")),
    ("update", tr("런처를 새 버전으로 바꾸기")),
    ("play | stop", tr("공식 런처 켜기 | 이 런처의 Wine 끄기")),
].map { "anantactl " + $0.padding(toLength: 22, withPad: " ", startingAt: 0) + $1 }.joined(separator: "\n") + "\nANANTA_HOME=<folder>             " + tr("데이터 폴더 바꾸기")
let words = Array(CommandLine.arguments.dropFirst())
let file = words.dropFirst().first.map { URL(fileURLWithPath: $0) }
/// The app that this tool lies in
let app = (Bundle.main.executableURL ?? URL(fileURLWithPath: "/")).resolvingSymlinksInPath().deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
let version = NSDictionary(contentsOf: app.appending(path: "Contents/Info.plist"))?["CFBundleShortVersionString"] as? String ?? "-"
@Sendable func progress(_ text: String, _ fraction: Double?) { print("progress=\(text)") }

do {
    switch words.first {
    case "status":
        let s = try launcher.status()
        print("home=\(launcher.home.root.path)")
        print("wine=\(s.wine ?? "")")
        print("d3dmetal=\(launcher.d3dMetalVersion ?? "")")
        print("prefix=\(s.prefixReady ? 1 : 0)")
        print("official_launcher=\(s.officialLauncher ?? "")")
        print("wine_running=\(s.wineRunning ? 1 : 0)")
        print("game_running=\(s.gameRunning.map { $0 ? "1" : "0" } ?? "unknown")")
        print("next=\(s.next.rawValue)")
    case "setup": try await launcher.setUp(archive: file, progress: progress)
    case "install":
        let installer: URL
        if let file { installer = file } else { installer = try await launcher.downloadInstaller(progress: progress) }
        print("official_launcher=\(try await launcher.install(installer, progress: progress) ?? "")")
    case "set-launcher":
        guard let file else { print(usage); exit(2) }
        try launcher.setOfficialLauncher(file)
    case "d3dmetal":
        if words.dropFirst().first == "--accept" { try await launcher.installD3DMetal(progress: progress); print("d3dmetal=\(launcher.d3dMetalVersion ?? "")") }
        else { print(try await launcher.d3dMetalLicense()) }
    case "anti-cheat": for a in launcher.antiCheats() { print("anti_cheat=\(a.rawValue)") }
    case "version": print(version)
    case "report": print("report=\(try await launcher.report(version: version).path)")
    case "update":
        let update = AppUpdate(home: launcher.home, app: app)
        guard let new = try await update.check() else { print("update=none"); break }
        try await update.prepare(new, progress: progress)
        try await update.finish(.prepared, pid: nil, reopen: false)
        print("update=\(new.version)")
    case "finish-update":   // only for the app: AppUpdate.startHelper
        guard words.count == 5, let source = AppUpdate.Source(rawValue: words[2]), let pid = Int32(words[3]) else { exit(2) }
        try await AppUpdate(home: launcher.home, app: URL(fileURLWithPath: words[1])).finish(source, pid: pid, reopen: words[4] == "open")
    case "play": try await launcher.play()
    case "stop": try await launcher.stop()
    default: print(usage); exit(words.isEmpty ? 0 : 2)
    }
} catch {
    FileHandle.standardError.write(Data((tr("오류: %1", error.localizedDescription) + "\n").utf8))
    exit(1)
}
