import AnantaCore
import SwiftUI

struct SettingsPanel: View {
    @ObservedObject var model: Model
    @Binding var moving: Bool
    let close: () -> Void
    @State var tab = Tab.general

    enum Tab: String, CaseIterable {
        case general, graphics, game
        var title: String { switch self { case .general: tr("일반"); case .graphics: tr("그래픽"); case .game: tr("게임") } }
        var icon: String { switch self { case .general: "gearshape"; case .graphics: "sparkles"; case .game: "gamecontroller.fill" } }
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
                Text(t.title).fontWeight(.medium)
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
                Picker("", selection: $model.settings.language) {
                    Text(tr("시스템 언어")).tag(Language?.none)
                    Divider()
                    ForEach(Language.allCases, id: \.self) { Text(verbatim: $0.name).tag(Language?.some($0)) }
                }
                .labelsHidden().fixedSize()
            }
            Divider().padding(.horizontal, 14)
            row(tr("배경 영상 움직이기")) { toggle($moving) }
            Divider().padding(.horizontal, 14)
            row(tr("데이터 폴더")) { Button(tr("Finder에서 보기")) { model.open(model.launcher.home.root) } }
        case .graphics:
            row(tr("Metal HUD 보이기 (FPS)")) { toggle($model.settings.metalHUD) }
        case .game:
            row(tr("공식 런처")) {
                Text(model.settings.launcherPath.map { ($0 as NSString).lastPathComponent } ?? tr("아직 없어요"))
                    .foregroundStyle(.white.opacity(0.65)).lineLimit(1).truncationMode(.middle)
                Button(tr("고르기…")) { model.pickLauncher() }.disabled(model.work != nil || model.status?.prefixReady != true)
            }
            Divider().padding(.horizontal, 14)
            row(tr("안티치트")) {
                Text(model.status?.officialLauncher == nil ? tr("게임을 설치하면 확인해요") : model.antiCheats.isEmpty ? tr("찾은 것 없음") : model.antiCheats.map(\.rawValue).joined(separator: ", "))
                    .foregroundStyle(.white.opacity(0.65)).lineLimit(1)
            }
            Text(tr("이 런처는 안티치트를 끄거나 속이지 않아요. 게임사가 맥을 지원하지 않아서 계정이 제재될 수 있어요. 같은 넷이즈의 마블 라이벌즈도 2025년 1월에 맥 사용자를 정지했다가 풀어 준 적이 있어요."))
                .font(.system(size: 12)).foregroundStyle(.white.opacity(0.7)).fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 14).padding(.bottom, 12)
        }
    }
    private func row<C: View>(_ title: String, @ViewBuilder _ control: () -> C) -> some View {
        HStack(spacing: 10) { Text(title); Spacer(); control() }.padding(.horizontal, 14).frame(height: 44)
    }
    private func toggle(_ value: Binding<Bool>) -> some View { Toggle("", isOn: value).labelsHidden().toggleStyle(.switch).controlSize(.small) }
}
