import Foundation

/// The languages ANANTA itself lists (docs/GAME-FACTS.ko.md). The raw value is the macOS language code.
public enum Language: String, CaseIterable, Codable, Sendable {
    case korean = "ko", english = "en", japanese = "ja", simplifiedChinese = "zh-Hans", traditionalChinese = "zh-Hant"
    case french = "fr", german = "de", italian = "it", spanish = "es-ES", latinSpanish = "es-419", brazilianPortuguese = "pt-BR"
    case russian = "ru", polish = "pl", vietnamese = "vi", thai = "th", arabic = "ar"

    /// Its own name, so that people find it whatever language is on.
    public var name: String {
        switch self {
        case .korean: "한국어"
        case .english: "English"
        case .japanese: "日本語"
        case .simplifiedChinese: "简体中文"
        case .traditionalChinese: "繁體中文"
        case .french: "Français"
        case .german: "Deutsch"
        case .italian: "Italiano"
        case .spanish: "Español (España)"
        case .latinSpanish: "Español (Latinoamérica)"
        case .brazilianPortuguese: "Português (Brasil)"
        case .russian: "Русский"
        case .polish: "Polski"
        case .vietnamese: "Tiếng Việt"
        case .thai: "ไทย"
        case .arabic: "العربية"
        }
    }
    public var rightToLeft: Bool { self == .arabic }

    /// The first of the Mac's languages that is here, otherwise English.
    public static func system(_ preferred: [String] = Locale.preferredLanguages) -> Language {
        for code in preferred {
            let l = Locale.Language(identifier: code), region = l.region?.identifier
            switch l.languageCode?.identifier {
            case "zh": return l.script?.identifier == "Hant" || (l.script == nil && ["TW", "HK", "MO"].contains(region)) ? .traditionalChinese : .simplifiedChinese
            case "es": return region == nil || region == "ES" ? .spanish : .latinSpanish
            case "pt": return .brazilianPortuguese
            case let code?: if let found = Language(rawValue: code) { return found }
            case nil: break
            }
        }
        return .english
    }

    /// The language of every text from `tr`, the errors of the core included.
    public static var current: Language {
        get { lock.withLock { chosen } }
        set { lock.withLock { chosen = newValue } }
    }
    private static let lock = NSLock()
    private static var chosen = system()

    /// A day written out, with a year of our calendar and 0-9 in every language.
    public func day(_ date: Date, zone: TimeZone) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: rawValue.replacingOccurrences(of: "-", with: "_") + "@calendar=gregorian;numbers=latn")
        f.timeZone = zone
        if self == .thai { f.dateFormat = "d MMMM yyyy" } else { f.setLocalizedDateFormatFromTemplate("yMMMMd") }
        return f.string(from: date)
    }
}

/// `korean` in the current language. %1, %2 stand for `values`. The Korean text is the key of every table in Translations/;
/// a test fails when a language misses one.
public func tr(_ korean: String, _ values: String...) -> String { Translations.text(korean, values, Language.current) }

enum Translations {
    static func table(_ language: Language) -> [String: String]? {
        switch language {
        case .korean: nil
        case .english: en
        case .japanese: ja
        case .simplifiedChinese: zh_Hans
        case .traditionalChinese: zh_Hant
        case .french: fr
        case .german: de
        case .italian: it
        case .spanish: es_ES
        case .latinSpanish: es_419
        case .brazilianPortuguese: pt_BR
        case .russian: ru
        case .polish: pl
        case .vietnamese: vi
        case .thai: th
        case .arabic: ar
        }
    }
    static func text(_ korean: String, _ values: [String], _ language: Language) -> String {
        var text = table(language).map { $0[korean] ?? en[korean] ?? korean } ?? korean
        for (i, value) in values.enumerated().reversed() { text = text.replacingOccurrences(of: "%\(i + 1)", with: value) }
        return text
    }
}
