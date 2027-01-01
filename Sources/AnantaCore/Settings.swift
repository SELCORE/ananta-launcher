import Foundation

public struct Settings: Codable, Equatable, Sendable {
    /// The .exe that Play starts: the official launcher. nil until it is found or picked.
    public var launcherPath: String?
    public var launchArguments: [String] = []
    public var metalHUD = false
    /// nil: the Mac's language.
    public var language: Language?

    public init() {}

    /// A key that is missing keeps its default, so a newer version can add settings.
    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        launcherPath = try c.decodeIfPresent(String.self, forKey: .launcherPath)
        launchArguments = try c.decodeIfPresent([String].self, forKey: .launchArguments) ?? []
        metalHUD = try c.decodeIfPresent(Bool.self, forKey: .metalHUD) ?? false
        language = (try? c.decodeIfPresent(String.self, forKey: .language)).flatMap { $0 }.flatMap(Language.init)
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
