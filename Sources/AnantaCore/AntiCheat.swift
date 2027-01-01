import Foundation

/// Which anti-cheat came with the game, to tell the user the truth about it. This launcher only reads file names here. It never
/// removes, replaces, blocks or deceives an anti-cheat.
public enum AntiCheat: String, CaseIterable, Sendable {
    case neac = "NetEase NEAC Protect"
    case netease = "NetEase NEP"
    case ace = "Anti-Cheat Expert (ACE)"
    case eac = "Easy Anti-Cheat"
    case battlEye = "BattlEye"

    /// The names other tools look for (docs/GAME-FACTS.ko.md). Games put a prefix before NetEase's, such as OWNeacClient.exe.
    private func matches(_ name: String) -> Bool {
        switch self {
        case .neac: return ["neacclient.exe", "neacinterface.dll", "neacloader.exe"].contains { name.hasSuffix($0) } || (name.hasPrefix("neacsafe") && name.hasSuffix(".sys"))
        case .netease: return name == "nep2.dll"
        case .ace: return name.hasPrefix("ace-") || name.hasPrefix("sguard") || name == "anticheatexpert"
        case .eac: return name.hasPrefix("easyanticheat")
        case .battlEye: return name.hasPrefix("beservice") || name == "battleye"
        }
    }

    static func find(in folder: URL) -> [AntiCheat] {
        guard let files = FileManager.default.enumerator(at: folder, includingPropertiesForKeys: nil) else { return [] }
        var found = Set<AntiCheat>()
        for case let file as URL in files {
            let name = file.lastPathComponent.lowercased()
            if name == "windows", files.level == 1 { files.skipDescendants(); continue }   // Wine's own files
            for kind in allCases where kind.matches(name) { found.insert(kind) }
        }
        // drivers can also be installed into Windows itself
        let drivers = (try? FileManager.default.contentsOfDirectory(atPath: folder.appending(path: "windows/system32/drivers").path)) ?? []
        for name in drivers { for kind in allCases where kind.matches(name.lowercased()) { found.insert(kind) } }
        return allCases.filter(found.contains)
    }
}
