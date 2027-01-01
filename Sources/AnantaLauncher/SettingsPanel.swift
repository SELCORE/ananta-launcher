import AnantaCore
import SwiftUI

struct SettingsPanel: View {
    @ObservedObject var model: Model
    @Binding var moving: Bool
    let close: () -> Void
    @State var tab = Tab.general
    @State private var arguments = ""

    enum Tab: String, CaseIterable {
        case general, graphics, input, game, advanced
        var title: String { switch self { case .general: tr("일반"); case .graphics: tr("그래픽"); case .input: tr("조작"); case .game: tr("게임"); case .advanced: tr("고급") } }
        var icon: String { switch self { case .general: "gearshape"; case .graphics: "sparkles"; case .input: "keyboard"; case .game: "gamecontroller.fill"; case .advanced: "wrench.and.screwdriver" } }
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 8) {
                Image(systemName: "gearshape.fill").font(.system(size: 14))
                Text(tr("설정")).font(.system(size: 15, weight: .bold))
                Spacer()
                Button(action: close) { Image(systemName: "xmark").font(.system(size: 14, weight: .light)).frame(width: 28, height: 28).contentShape(Rectangle()) }
                    .buttonStyle(.plain).keyboardShortcut(.cancelAction).accessibilityLabel(tr("닫기"))
            }
            .padding(.leading, 18).padding(.trailing, 12).frame(height: 48)
            HStack(alignment: .top, spacing: 16) {
                VStack(spacing: 4) { ForEach(Tab.allCases, id: \.self, content: side) }.frame(width: 150)
                VStack(alignment: .leading, spacing: 0) { content }
                    .background(.white.opacity(0.05), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                    .frame(maxWidth: .infinity, alignment: .top)
            }
            .padding(.horizontal, 12)
            Spacer(minLength: 0)
        }
        .font(.system(size: 13))
        .environment(\.layoutDirection, Language.current.rightToLeft ? .rightToLeft : .leftToRight)
        .frame(width: 700, height: 360)
        .background(Ink.panel, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).strokeBorder(.white.opacity(0.12)))
        .onChange(of: model.settings) { model.saveSettings() }
    }

    private func side(_ t: Tab) -> some View {
        Button { tab = t } label: {
            HStack(spacing: 10) {
                Image(systemName: t.icon).frame(width: 18)
                Text(t.title).fontWeight(.medium).lineLimit(1).minimumScaleFactor(0.7)
                Spacer()
            }
            .padding(.horizontal, 10).frame(height: 34)
            .background(.white.opacity(tab == t ? 0.14 : 0), in: RoundedRectangle(cornerRadius: 7, style: .continuous))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .foregroundStyle(.white.opacity(tab == t ? 1 : 0.7))
        .accessibilityAddTraits(tab == t ? .isSelected : [])
    }

    @ViewBuilder private var content: some View {
        switch tab {
        case .general:
            row(tr("언어")) {
                picker($model.settings.language, [nil] + Language.allCases) { $0?.name ?? tr("시스템 언어") }
            }
            line
            row(tr("배경 영상 움직이기")) { toggle($moving) }
            line
            row(tr("게임을 켜면 런처 숨기기")) { toggle($model.settings.hideOnPlay) }
            line
            row(tr("버전")) { value(Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "-") }
        case .graphics:
            row(tr("Retina 해상도 (선명하지만 더 무거워요)")) { toggle($model.settings.retina) }
            line
            row(tr("Metal HUD 보이기 (FPS)")) { toggle($model.settings.metalHUD) }
            line
            row(tr("게임이 안 보일 때 FPS")) { picker($model.settings.hiddenFPS, Settings.hiddenFPSChoices, fps) }
            line
            row(tr("DX11 프레임 제한")) { picker($model.settings.maxFPS, Settings.maxFPSChoices, fps) }
            line
            row(tr("맥 전체 화면 쓰기 (새 데스크톱에서)")) { toggle($model.settings.fullScreenSpace) }
            note(tr("바꾼 설정은 다음에 켤 때부터 적용돼요."))
        case .input:
            row(tr("왼쪽 Command 키를 Ctrl로 쓰기")) { toggle($model.settings.leftCommandIsControl) }
            note(tr("바꾼 설정은 다음에 켤 때부터 적용돼요."))
        case .game:
            row(tr("공식 런처")) {
                value(model.settings.launcherPath.map { ($0 as NSString).lastPathComponent } ?? tr("아직 없어요"))
                Button(tr("고르기…")) { model.pickLauncher() }.disabled(model.work != nil || model.status?.prefixReady != true)
            }
            line
            row(tr("실행 인자")) {
                TextField("", text: $arguments).textFieldStyle(.roundedBorder).frame(width: 240).environment(\.layoutDirection, .leftToRight)
                    .onAppear { arguments = model.settings.argumentLine }
                    .onChange(of: arguments) { model.settings.argumentLine = arguments }
            }
            line
            row(tr("안티치트")) {
                value(model.status?.officialLauncher == nil ? tr("게임을 설치하면 확인해요") : model.antiCheats.isEmpty ? tr("찾은 것 없음") : model.antiCheats.map(\.rawValue).joined(separator: ", "))
            }
            note(tr("이 런처는 안티치트를 끄거나 속이지 않아요. 게임사가 맥을 지원하지 않아서 계정이 제재될 수 있어요. 같은 넷이즈의 마블 라이벌즈도 2025년 1월에 맥 사용자를 정지했다가 풀어 준 적이 있어요."))
        case .advanced:
            row("Wine") { value(model.status?.wine ?? tr("아직 없어요")) }
            line
            row(tr("자세한 Wine 기록 (문제를 찾을 때만)")) { toggle($model.settings.wineLog) }
            line
            row(tr("데이터 폴더")) {
                Button(tr("로그 폴더")) { model.open(model.launcher.home.logs) }
                Button(tr("Finder에서 보기")) { model.open(model.launcher.home.root) }
            }
            line
            row(tr("설정")) { Button(tr("기본값으로 되돌리기")) { model.settings = model.settings.withDefaults; moving = true } }
        }
    }
    private func fps(_ n: Int) -> String { n == 0 ? tr("제한 없음") : "\(n) FPS" }

    private var line: some View { Divider().padding(.horizontal, 14) }
    private func value(_ text: String) -> some View { Text(text).foregroundStyle(.white.opacity(0.65)).lineLimit(1).truncationMode(.middle) }
    private func note(_ text: String) -> some View {
        Text(text).font(.system(size: 12)).foregroundStyle(.white.opacity(0.7)).fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading).padding(.horizontal, 14).padding(.bottom, 12)
    }
    private func picker<V: Hashable>(_ value: Binding<V>, _ choices: [V], _ name: @escaping (V) -> String) -> some View {
        Picker("", selection: value) { ForEach(choices, id: \.self) { Text(verbatim: name($0)).tag($0) } }.labelsHidden().fixedSize()
    }
    private func row<C: View>(_ title: String, @ViewBuilder _ control: () -> C) -> some View {
        HStack(spacing: 10) { Text(title).lineLimit(1).minimumScaleFactor(0.8); Spacer(); control() }.padding(.horizontal, 14).frame(height: 44)
    }
    private func toggle(_ value: Binding<Bool>) -> some View { Toggle("", isOn: value).labelsHidden().toggleStyle(.switch).controlSize(.small) }
}
