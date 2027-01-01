import AnantaCore
import SwiftUI

/// The box that the settings and the news lie in.
struct Panel<Content: View>: View {
    let title: String, icon: String
    let close: () -> Void
    @ViewBuilder let content: Content

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 8) {
                Image(systemName: icon).font(.system(size: 14))
                Text(title).font(.system(size: 15, weight: .bold))
                Spacer()
                Button(action: close) { Image(systemName: "xmark").font(.system(size: 14, weight: .light)).frame(width: 28, height: 28).contentShape(Rectangle()) }
                    .buttonStyle(.plain).keyboardShortcut(.cancelAction).accessibilityLabel(tr("닫기"))
            }
            .padding(.leading, 18).padding(.trailing, 12).frame(height: 48)
            content.padding(.horizontal, 12)
            Spacer(minLength: 0)
        }
        .font(.system(size: 13))
        .environment(\.layoutDirection, Language.current.rightToLeft ? .rightToLeft : .leftToRight)
        .frame(width: 700, height: 360)
        .background(Ink.panel, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).strokeBorder(.white.opacity(0.12)))
    }
}

/// The official site's news, in the site's own words. A click opens the article in the browser.
struct NewsPanel: View {
    @ObservedObject var model: Model
    let page: URL?
    let close: () -> Void
    private static let shown = 5

    var body: some View {
        Panel(title: tr("소식"), icon: "newspaper.fill", close: close) {
            VStack(spacing: 10) {
                if model.news.isEmpty {
                    Text(tr("소식을 불러오지 못했어요.")).foregroundStyle(.white.opacity(0.7)).frame(maxWidth: .infinity).frame(height: 120)
                } else {
                    VStack(spacing: 0) {
                        ForEach(Array(model.news.prefix(Self.shown).enumerated()), id: \.offset) { i, item in
                            if i > 0 { Divider().padding(.horizontal, 14) }
                            Link(destination: item.url) { row(item) }.buttonStyle(.plain)
                        }
                    }
                    .background(.white.opacity(0.05), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                }
                if let page { Link(tr("공식 뉴스 전체 보기"), destination: page).font(.system(size: 12, weight: .semibold)).tint(Ink.cyan) }
            }
        }
        .task { await model.loadNewsIfNeeded() }
    }

    private func row(_ item: NewsItem) -> some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(verbatim: item.title).fontWeight(.semibold)
                if !item.text.isEmpty { Text(verbatim: item.text).font(.system(size: 12)).foregroundStyle(.white.opacity(0.7)) }
            }
            .lineLimit(1)
            Spacer(minLength: 0)
            if let day = item.day, let date = Calendar(identifier: .gregorian).date(from: day) {
                Text(verbatim: Language.current.day(date, zone: .gmt)).font(.system(size: 12)).foregroundStyle(.white.opacity(0.6)).fixedSize()
            }
        }
        .padding(.horizontal, 14).frame(height: 46).contentShape(Rectangle())
    }
}
