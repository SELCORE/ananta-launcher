import Foundation

/// One entry of the official site's news page.
public struct NewsItem: Identifiable, Equatable, Sendable {
    public let title: String, text: String, url: URL
    /// From the address; posts on other sites have none.
    public let day: DateComponents?
    public var id: URL { url }

    /// The newest ones of a page like https://www.anantagame.com/en/news/. Empty when the page looks different one day.
    static func parse(_ html: String) -> [NewsItem] {
        html.matches(of: /<a\s+href="(https:\/\/[^"]+)"[^>]*class="news-item"[^>]*>(.*?)<\/a>/.dotMatchesNewlines()).compactMap { match in
            let body = String(match.2)
            guard let url = URL(string: String(match.1)), url.host() != nil,
                  let title = body.firstMatch(of: /<div class="news-title">(.*?)<\/div>/.dotMatchesNewlines()).map({ plain($0.1) }), !title.isEmpty else { return nil }
            let text = body.firstMatch(of: /<div class="news-desc">(.*?)<\/div>/.dotMatchesNewlines()).map { plain($0.1) } ?? ""
            let day = url.path().firstMatch(of: /\/(20[0-9]{2})([0-9]{2})([0-9]{2})\//).map {
                DateComponents(timeZone: .gmt, year: Int($0.1), month: Int($0.2), day: Int($0.3))
            }
            return NewsItem(title: title, text: text, url: url, day: day)
        }
    }
    /// Angle brackets stay: the site writes <ANANTA> into its texts.
    private static func plain(_ text: Substring) -> String {
        var s = text.replacing(/<br\s*\/?>/, with: " ")
        for (code, sign) in [("&lt;", "<"), ("&gt;", ">"), ("&quot;", "\""), ("&#39;", "'"), ("&nbsp;", " "), ("&amp;", "&")] { s = s.replacing(code, with: sign) }
        return s.split(whereSeparator: \.isWhitespace).joined(separator: " ")
    }
}

extension Launcher {
    /// nil: the page couldn't be read.
    public func news(in language: Language) async -> [NewsItem]? {
        guard let page = profile.local(in: language)?.news,
              let (data, response) = try? await URLSession.shared.data(for: URLRequest(url: page, timeoutInterval: 20)),
              (response as? HTTPURLResponse)?.statusCode == 200 else { return nil }
        let items = NewsItem.parse(String(decoding: data, as: UTF8.self))
        return items.isEmpty ? nil : items
    }
}
