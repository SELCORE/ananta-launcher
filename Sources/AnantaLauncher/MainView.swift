import AnantaCore
import SwiftUI

/// Laid out like the first page of the official site: a dark bar on top, the video behind, and on the right the release date,
/// one big button and the smaller ways out below it.
struct MainView: View {
    @ObservedObject var model: Model
    @State var showSettings = false
    @State var showNews = false
    @AppStorage("newsSeen") private var newsSeen = ""
    @AppStorage("heroVideo") private var moving = true
    @Environment(\.openWindow) private var openWindow
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    static let size = CGSize(width: 960, height: 540)
    private static let barHeight: CGFloat = 46
    private var ready: Bool { model.status.map { $0.wine != nil && $0.prefixReady } ?? false }
    private var running: Bool { model.status?.wineRunning == true }
    private var covered: Bool { showSettings || showNews || model.askingForD3DMetal }
    private var idle: Bool { model.work == nil && !running }
    private var direction: LayoutDirection { Language.current.rightToLeft ? .rightToLeft : .leftToRight }
    private var buttonsOnRight: Bool { NSApp?.userInterfaceLayoutDirection == .rightToLeft }
    private var local: GameProfile.Local? { profile.local(in: Language.current) }
    private var profile: GameProfile { model.launcher.profile }

    var body: some View {
        VStack(spacing: 0) {
            topBar
            HStack(spacing: 0) {
                Spacer(minLength: 0)
                side.environment(\.layoutDirection, direction).frame(width: 340).padding(.trailing, 44)
            }
            .frame(maxHeight: .infinity)
            .overlay(alignment: .bottom) { if let error = model.error { errorBar(error).environment(\.layoutDirection, direction) } }
        }
        .disabled(covered)
        .frame(width: Self.size.width, height: Self.size.height)
        .background { background }
        .overlay {
            if showSettings { overlay(closeSettings) { SettingsPanel(model: model, moving: $moving, close: closeSettings) } }
            if showNews { overlay(closeNews) { NewsPanel(model: model, page: local?.news, close: closeNews) } }
            if model.askingForD3DMetal { overlay(closeLicense) { D3DMetalPanel(model: model, close: closeLicense) } }
        }
        .ignoresSafeArea()
        .frame(width: Self.size.width, height: Self.size.height - 28)   // the hidden title bar adds its 28 points again
        .foregroundStyle(.white)
        .environment(\.layoutDirection, .leftToRight)   // the picture stays as it is; only the texts turn around
        .preferredColorScheme(.dark)
        .focusEffectDisabled()
        .onChange(of: model.askingForD3DMetal) { if !model.askingForD3DMetal, model.work != nil { closeSettings() } }   // accepted: show the progress
        .onAppear { model.openWindow = { openWindow(id: "main") }; model.start() }
        .task { await model.loadHero() }
    }

    private var background: some View {
        ZStack {
            Backdrop()
            if let hero = model.hero {
                Image(nsImage: hero.still).resizable().scaledToFill()
                if moving && !reduceMotion { LoopingVideo(url: hero.video, playing: !running && !covered) }
            }
            // carries the text on the right, whatever the video shows there
            LinearGradient(stops: [.init(color: .clear, location: 0.5), .init(color: Ink.ground.opacity(0.6), location: 0.72),
                                   .init(color: Ink.ground.opacity(0.7), location: 1)], startPoint: .leading, endPoint: .trailing)
        }
        .frame(width: Self.size.width, height: Self.size.height - Self.barHeight)
        .clipped()
        .padding(.top, Self.barHeight)
        .background(Ink.bar)
        .accessibilityHidden(true)
    }

    private var topBar: some View {
        HStack(spacing: 24) {
            HStack(alignment: .firstTextBaseline, spacing: 7) {
                Text(local?.name ?? profile.name).font(.system(size: 17, weight: .black))
                Text("LAUNCHER").font(.system(size: 9.5, weight: .bold)).tracking(2).foregroundStyle(.white.opacity(0.65))
            }
            HStack(spacing: 22) {
                if local?.news != nil {
                    Button(tr("소식")) { withAnimation(.easeOut(duration: 0.2)) { showNews = true }; newsSeen = model.news.first?.url.absoluteString ?? newsSeen }
                        .overlay(alignment: .topTrailing) {
                            if let first = model.news.first, first.url.absoluteString != newsSeen { Circle().fill(Ink.cyan).frame(width: 6, height: 6).offset(x: 8) }
                        }
                }
                Button(tr("기록")) { model.open(model.launcher.home.logs) }
                Button(tr("설정")) { withAnimation(.easeOut(duration: 0.2)) { showSettings = true } }.keyboardShortcut(",", modifiers: .command)
            }
            .buttonStyle(.plain).font(.system(size: 13, weight: .medium)).foregroundStyle(.white.opacity(0.8))
            Spacer()
            if let new = model.newVersion {
                Button { model.replaceApp(with: .prepared) } label: {
                    Label(tr("v%1로 업데이트", new), systemImage: "arrow.down.circle.fill").font(.system(size: 11.5, weight: .bold)).lineLimit(1)
                        .padding(.horizontal, 9).padding(.vertical, 4).background(Ink.blue, in: Capsule())
                }
                .buttonStyle(.plain).disabled(model.work != nil).help(tr("런처를 껐다가 새 버전으로 다시 열어요."))
            }
            Text(tr("비공식")).font(.system(size: 10.5, weight: .semibold)).padding(.horizontal, 7).padding(.vertical, 3).background(.white.opacity(0.14), in: Capsule())
            HStack(spacing: 6) {
                Circle().fill(running ? Ink.ready : .white.opacity(0.5)).frame(width: 7, height: 7)
                Text(model.status?.gameRunning == true ? tr("게임 실행 중") : running ? tr("켜져 있어요") : tr("대기 중")).font(.system(size: 12, weight: .semibold))
            }
        }
        .environment(\.layoutDirection, direction)
        .padding(.leading, buttonsOnRight ? 20 : 88).padding(.trailing, buttonsOnRight ? 88 : 20)   // leaves room for the window buttons
        .frame(height: Self.barHeight)
    }

    // MARK: - Right side

    private var side: some View {
        VStack(spacing: 20) {
            headline.shadow(color: Ink.ground.opacity(0.5), radius: 4, y: 1)
            VStack(spacing: 10) {
                mainButton
                if let work = model.work { progress(work) } else {
                    Text(subtitle).font(.system(size: 12.5)).foregroundStyle(.white.opacity(0.85)).multilineTextAlignment(.center)
                        .lineLimit(3).minimumScaleFactor(0.8)
                }
            }
            .frame(height: 104, alignment: .top)
            chips
            steps
        }
    }

    @ViewBuilder private var headline: some View {
        if let days = model.daysLeft, let day = profile.releaseDay, let date = day.date, let zone = day.timeZone {
            VStack(spacing: 2) {
                Text(tr("글로벌 출시까지 %1일", String(days))).font(.system(size: 20, weight: .bold)).lineLimit(1).minimumScaleFactor(0.6)
                bigDate(Language.current.day(date, zone: zone)).lineLimit(1).minimumScaleFactor(0.4)
            }
        } else {
            let name = local?.name ?? profile.name
            VStack(spacing: 2) {
                Text(name).font(.system(size: 54, weight: .black)).lineLimit(1).minimumScaleFactor(0.5)
                if name != "ANANTA" { Text("ANANTA").font(.system(size: 13, weight: .bold)).tracking(9) }
            }
        }
    }
    /// The numbers large and what is between them small, in the order the language writes them.
    private func bigDate(_ text: String) -> Text {
        var parts: [(number: Bool, text: String)] = []
        for c in text {
            if let last = parts.last, last.number == c.isNumber { parts[parts.count - 1].text.append(c) } else { parts.append((c.isNumber, String(c))) }
        }
        return parts.reduce(Text(verbatim: "")) { done, part in
            done + Text(verbatim: part.text).font(part.number ? .system(size: 66, weight: .heavy).width(.compressed) : .system(size: 22, weight: .bold))
        }
    }

    @ViewBuilder private var mainButton: some View {
        if model.work != nil { BigButton(title: tr("진행 중"), enabled: false) {} }
        else if running { BigButton(title: tr("끄기")) { model.stop() } }
        else {
            switch model.status?.next {
            case .setUp: BigButton(title: tr("준비 시작")) { model.setUp() }
            case .installOfficialLauncher:
                if model.daysLeft != nil, let site = local?.site { BigButton(title: tr("공식 사이트 열기")) { NSWorkspace.shared.open(site) } }
                else if profile.canDownloadInstaller { BigButton(title: tr("공식 런처 설치")) { model.downloadAndInstall() } }
                else { BigButton(title: tr("설치 파일 고르기")) { model.pickInstaller() } }
            case .play: BigButton(title: tr("게임 시작")) { model.play() }
            case nil: BigButton(title: tr("확인 중"), enabled: false) {}
            }
        }
    }

    private var subtitle: String {
        if running { return tr("끄기를 누르면 공식 런처와 게임이 같이 꺼져요.") }
        switch model.status?.next {
        case .setUp: return tr("게임 실행 도구(약 300MB)를 미리 받아 준비해요.")
        case .installOfficialLauncher:
            if model.daysLeft != nil { return tr("맥은 준비됐어요. 공식 PC 설치 파일이 나오면 여기서 설치해요.") }
            return profile.canDownloadInstaller ? tr("공식 사이트에서 받아 설치해요.") : tr("받아 둔 공식 PC 설치 파일을 골라 주세요.")
        case .play:
            return model.antiCheats.isEmpty ? tr("공식 런처가 열리면 거기서 게임을 시작해 주세요.")
                : tr("안티치트: %1\n맥에서는 계정이 제재될 수 있어요.", model.antiCheats.map(\.rawValue).joined(separator: ", "))
        case nil: return tr("상태를 확인하고 있어요.")
        }
    }

    private func progress(_ work: String) -> some View {
        VStack(spacing: 5) {
            Group { if let f = model.fraction { ProgressView(value: f) } else { ProgressView() } }.progressViewStyle(.linear).tint(Ink.cyan).frame(width: 236)
            Text(model.fraction.map { "\(work) \(Int($0 * 100))%" } ?? work).font(.system(size: 12, weight: .medium)).monospacedDigit().lineLimit(1)
        }
    }

    /// Two in a row at most: with three, the longer languages don't fit.
    private var chips: some View {
        let installing = model.status?.next == .installOfficialLauncher, mainOpensSite = installing && model.daysLeft != nil
        return VStack(spacing: 8) {
            HStack(spacing: 8) {
                if let site = local?.site, !mainOpensSite { Button(tr("공식 사이트")) { NSWorkspace.shared.open(site) } }
                if let discord = local?.discord { Button("Discord") { NSWorkspace.shared.open(discord) } }
            }
            if installing {
                HStack(spacing: 8) {
                    if mainOpensSite { Button(tr("설치 파일 고르기")) { model.pickInstaller() }.disabled(!idle) }
                    Button(tr("설치된 런처")) { model.pickLauncher() }.disabled(!idle).help(tr("설치된 공식 런처의 실행 파일을 골라 주세요."))
                }
            } else if model.status?.next == .play, model.launcher.d3dMetalVersion == nil, D3DMetalRelease.newest() != nil {
                Button(tr("D3DMetal 받기")) { model.askingForD3DMetal = true }.disabled(!idle || running).help(tr("D3DMetal은 DX12 게임에 필요한 Apple의 파일이에요. 고치지 않은 그대로 무료로 나눠요. 읽고 동의하면 받아요."))
            }
        }
        .buttonStyle(Chip())
    }

    private var steps: some View {
        let hasLauncher = model.status?.officialLauncher != nil
        return HStack(spacing: 18) {
            step(ready ? tr("실행 도구 준비됨") : tr("실행 도구 없음"), ready, next: !ready)
            step(hasLauncher ? tr("공식 런처 준비됨") : tr("공식 런처 없음"), hasLauncher, next: ready && model.daysLeft == nil)
        }
        .font(.system(size: 12, weight: .medium))
    }
    private func step(_ title: String, _ done: Bool, next: Bool) -> some View {
        HStack(spacing: 6) {
            Circle().fill(done ? Ink.ready : next ? Ink.waiting : .white.opacity(0.4)).frame(width: 7, height: 7)
            Text(title).lineLimit(1).minimumScaleFactor(0.8).foregroundStyle(.white.opacity(0.9))
        }
    }

    private func errorBar(_ error: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: "exclamationmark.triangle.fill").foregroundStyle(Ink.waiting)
            Text(error).font(.system(size: 12.5, weight: .medium)).lineLimit(3).textSelection(.enabled).frame(maxWidth: .infinity, alignment: .leading)
            Button { model.error = nil } label: { Image(systemName: "xmark").frame(width: 24, height: 24).contentShape(Rectangle()) }
                .buttonStyle(.plain).accessibilityLabel(tr("닫기"))
        }
        .padding(.horizontal, 14).padding(.vertical, 7)
        .background(Ink.panel.opacity(0.95), in: RoundedRectangle(cornerRadius: 6, style: .continuous))
        .padding(.horizontal, 16).padding(.bottom, 12)
    }

    private func overlay(_ close: @escaping () -> Void, @ViewBuilder _ panel: () -> some View) -> some View {
        ZStack {
            Color.black.opacity(0.55).contentShape(Rectangle()).onTapGesture(perform: close)
            panel()
        }
        .transition(.opacity)
    }
    private func closeSettings() { withAnimation(.easeIn(duration: 0.16)) { showSettings = false } }
    private func closeLicense() { withAnimation(.easeIn(duration: 0.16)) { model.askingForD3DMetal = false } }
    private func closeNews() { withAnimation(.easeIn(duration: 0.16)) { showNews = false } }
}
