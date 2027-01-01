import Foundation

/// What the user can choose. Wine reads all of it at a start, so a change counts from the next one.
public struct Settings: Codable, Equatable, Sendable {
    /// The .exe that Play starts: the official launcher. nil until it is found or picked.
    public var launcherPath: String?
    public var launchArguments: [String] = []
    /// nil: the Mac's language.
    public var language: Language?
    public var hideOnPlay = false
    /// An icon in the menu bar to start and stop from.
    public var menuBar = false
    /// Looks for new versions of the launcher, gets them, and puts them in place when the app quits.
    public var autoUpdate = true
    /// The display stays on while the official launcher or the game runs.
    public var keepAwake = false

    public var metalHUD = false
    /// Every pixel of the screen: sharper and slower.
    public var retina = false
    /// Frames a second while the game's window can't be seen. 0: no limit.
    public var hiddenFPS = 30
    public static let hiddenFPSChoices = [15, 30, 60, 0]
    /// The most frames a second. 0: no limit.
    public var maxFPS = 0
    public static let maxFPSChoices = [0, 30, 60, 120]
    /// Counts once D3DMetal is there; until then it is DXMT.
    public var engine = GraphicsEngine.d3dmetal
    // For D3DMetal. All three start off: each has frozen or ended Silver Palace on some Macs.
    /// The game is offered DLSS, and Apple's MetalFX does the work.
    public var metalFX = false
    public var rayTracing = false
    public var metal4 = false
    /// For DXMT: MetalFX doubles the size of the finished picture.
    public var upscale = false
    /// Full screen goes into a Space of its own, as with Mac apps.
    public var fullScreenSpace = false

    public var leftCommandIsControl = true
    /// Errors of Wine and the kernel functions it lacks, in logs/play.log.
    public var wineLog = false

    /// More environment variables for Wine: NAME=value, with spaces between them.
    public var variables = ""

    public init() {}

    /// A key that is missing or makes no sense keeps its default, so versions can add and change settings.
    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        func read<T: Decodable>(_ key: CodingKeys, _ value: inout T) { if let v = try? c.decodeIfPresent(T.self, forKey: key) { value = v } }
        launcherPath = (try? c.decodeIfPresent(String.self, forKey: .launcherPath)) ?? nil
        language = (try? c.decodeIfPresent(String.self, forKey: .language)).flatMap { $0 }.flatMap(Language.init)
        read(.launchArguments, &launchArguments)
        read(.hideOnPlay, &hideOnPlay)
        read(.menuBar, &menuBar)
        read(.autoUpdate, &autoUpdate)
        read(.keepAwake, &keepAwake)
        read(.variables, &variables)
        read(.metalHUD, &metalHUD)
        read(.retina, &retina)
        read(.hiddenFPS, &hiddenFPS)
        read(.maxFPS, &maxFPS)
        read(.engine, &engine)
        read(.metalFX, &metalFX)
        read(.rayTracing, &rayTracing)
        read(.metal4, &metal4)
        read(.upscale, &upscale)
        read(.fullScreenSpace, &fullScreenSpace)
        read(.leftCommandIsControl, &leftCommandIsControl)
        read(.wineLog, &wineLog)
        if !Self.hiddenFPSChoices.contains(hiddenFPS) { hiddenFPS = Settings().hiddenFPS }
        if !Self.maxFPSChoices.contains(maxFPS) { maxFPS = Settings().maxFPS }
    }

    /// Everything as it was, except what was found out or chosen once: the official launcher and the language.
    public var withDefaults: Settings {
        var s = Settings()
        s.launcherPath = launcherPath
        s.language = language
        return s
    }

    /// The arguments as one line to edit. An argument with a space is in double quotes.
    public var argumentLine: String {
        get { launchArguments.map { $0.contains(" ") || $0.isEmpty ? "\"\($0)\"" : $0 }.joined(separator: " ") }
        set { launchArguments = Self.words(newValue) }
    }
    static func words(_ line: String) -> [String] {
        var words: [String] = [], word = "", started = false, quoted = false
        for c in line {
            if c == "\"" { quoted.toggle(); started = true }
            else if c.isWhitespace, !quoted { if started { words.append(word); word = ""; started = false } }
            else { word.append(c); started = true }
        }
        if started { words.append(word) }
        return words
    }

    public static func load(_ home: Home) throws -> Settings {
        guard home.settings.exists else { return Settings() }
        do { return try JSONDecoder().decode(Settings.self, from: Data(contentsOf: home.settings)) }
        catch { throw LauncherError("설정 파일을 읽지 못했어요: %1", home.settings.path) }
    }

    public func save(_ home: Home) throws {
        try home.make(home.root)
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes]
        try encoder.encode(self).write(to: home.settings, options: .atomic)
    }
}
