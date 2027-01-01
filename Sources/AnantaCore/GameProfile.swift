import Foundation

/// Everything that is specific to the game. This is the one file to fill in once the official PC launcher can be checked.
/// Empty means "not known yet": the launcher then asks the user to pick the file instead of guessing.
/// What has been found so far, and how sure it is: docs/GAME-FACTS.ko.md
public struct GameProfile: Sendable {
    public var name: String
    /// Official PC installer, https only.
    public var installerURL: URL?
    /// The download may only end up on this domain or below it.
    public var installerDomain: String?
    /// File names of the official launcher, looked for in drive_c after the installer ran.
    public var launcherExecutables: [String]
    /// File names of the game itself, to tell "game runs" from "official launcher runs".
    public var gameExecutables: [String]
    /// The game's name, site and news page in each language that has its own. The others get the English ones.
    public var local: [Language: Local]

    public struct Local: Sendable {
        public var name: String
        public var site: URL?
        public var news: URL?
        /// The official Discord server that this language's site links to.
        public var discord: URL?
        public init(name: String, site: String, news: String, discord: String) {
            self.name = name; self.site = URL(string: site); self.news = URL(string: news); self.discord = URL(string: discord)
        }
    }
    public func local(in language: Language) -> Local? { local[language] ?? local[.english] }

    /// The video on the official site's first page. Downloaded to the user's Mac, never part of the app or the repository.
    public var heroVideo: URL?
    public var releaseDay: DateComponents?

    public init(name: String, local: [Language: Local] = [:], heroVideo: URL? = nil,
                releaseDay: DateComponents? = nil, installerURL: URL? = nil, installerDomain: String? = nil,
                launcherExecutables: [String] = [], gameExecutables: [String] = []) {
        self.name = name
        self.local = local
        self.heroVideo = heroVideo
        self.releaseDay = releaseDay
        self.installerURL = installerURL
        self.installerDomain = installerDomain
        self.launcherExecutables = launcherExecutables
        self.gameExecutables = gameExecutables
    }

    /// 무한대 (ANANTA, NetEase Games / Naked Rain). Not released yet when this was written: what is empty can't be known.
    public static let ananta = GameProfile(
        name: "무한대",
        local: [
            .korean: Local(name: "무한대", site: "https://www.anantagame.com/kr/index.html", news: "https://www.anantagame.com/kr/news/",
                discord: "https://discord.gg/ananta"),
            .english: Local(name: "ANANTA", site: "https://www.anantagame.com/en/index.html", news: "https://www.anantagame.com/en/news/",
                discord: "https://discord.gg/ananta"),
            .japanese: Local(name: "ANANTA", site: "https://www.anantagame.com/jp/index.html", news: "https://www.anantagame.com/jp/news/",
                discord: "https://discord.gg/ananta-jp"),
            .simplifiedChinese: Local(name: "无限大", site: "https://ananta.163.com/index.html", news: "https://ananta.163.com/news/",
                discord: "https://discord.gg/ananta"),
            .traditionalChinese: Local(name: "無限大", site: "https://www.anantagame.com/zh-cht/index.html", news: "https://www.anantagame.com/zh-cht/news/",
                discord: "https://discord.gg/KedJu9DWay"),
        ],
        heroVideo: URL(string: "https://www.anantagame.com/2026/1208/6bfb41b36dbfc3eb9e72f3d2b54f165a.mp4"),
        releaseDay: DateComponents(calendar: Calendar(identifier: .gregorian), timeZone: TimeZone(identifier: "Asia/Seoul"), year: 2027, month: 1, day: 15)
    )

    /// Whole days until the release day in Korea; nil from that day on. The hour isn't official, so only the day counts.
    public func daysUntilRelease(from now: Date = .now) -> Int? {
        guard let releaseDay, let zone = releaseDay.timeZone, let day = releaseDay.date else { return nil }
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = zone
        let days = calendar.dateComponents([.day], from: calendar.startOfDay(for: now), to: day).day ?? 0
        return days > 0 ? days : nil
    }

    public var canDownloadInstaller: Bool { installerURL != nil && installerDomain != nil }
}
