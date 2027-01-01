import Foundation
import AnantaCore

setvbuf(stdout, nil, _IOLBF, 0)
let usage = """
anantactl status                 지금 상태 (key=value)
anantactl setup [wine.tar.xz]    Wine과 Windows 환경 준비 (파일을 주면 내려받지 않아요)
anantactl install [설치파일.exe]  공식 설치 파일 실행
anantactl set-launcher <exe>     공식 런처 실행 파일 정하기
anantactl anti-cheat             설치된 게임에 든 안티치트 이름 (보기만 해요)
anantactl play | stop            공식 런처 켜기 | 이 런처의 Wine 끄기
ANANTA_HOME=<폴더> 로 데이터 폴더를 바꿀 수 있어요.
"""
let launcher = Launcher()
if let chosen = (try? Settings.load(launcher.home))?.language { Language.current = chosen }
let words = Array(CommandLine.arguments.dropFirst())
let file = words.dropFirst().first.map { URL(fileURLWithPath: $0) }
@Sendable func progress(_ text: String, _ fraction: Double?) { print("progress=\(text)") }

do {
    switch words.first {
    case "status":
        let s = try launcher.status()
        print("home=\(launcher.home.root.path)")
        print("wine=\(s.wine ?? "")")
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
    case "anti-cheat": for a in launcher.antiCheats() { print("anti_cheat=\(a.rawValue)") }
    case "play": try await launcher.play()
    case "stop": try await launcher.stop()
    default: print(usage); exit(words.isEmpty ? 0 : 2)
    }
} catch {
    FileHandle.standardError.write(Data((tr("오류: %1", error.localizedDescription) + "\n").utf8))
    exit(1)
}
