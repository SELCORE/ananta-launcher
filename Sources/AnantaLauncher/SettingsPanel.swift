import AnantaCore
import SwiftUI

struct SettingsPanel: View {
    @ObservedObject var model: Model
    @Binding var moving: Bool
    let close: () -> Void
    @State var tab = Tab.general
    @State private var arguments = ""

    enum Tab: String, CaseIterable {
        case general, graphics, performance, input, game, advanced
        var title: String { switch self { case .general: tr("일반"); case .graphics: tr("그래픽"); case .performance: tr("성능"); case .input: tr("조작"); case .game: tr("게임"); case .advanced: tr("고급") } }
        var icon: String { switch self { case .general: "gearshape"; case .graphics: "sparkles"; case .performance: "speedometer"; case .input: "keyboard"; case .game: "gamecontroller.fill"; case .advanced: "wrench.and.screwdriver" } }
    }

    var body: some View {
        Panel(title: tr("설정"), icon: "gearshape.fill", close: close) {
            HStack(alignment: .top, spacing: 16) {
                VStack(spacing: 4) { ForEach(Tab.allCases, id: \.self, content: side) }.frame(width: 150)
                VStack(alignment: .leading, spacing: 0) { content }
                    .background(.white.opacity(0.05), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                    .frame(maxWidth: .infinity, alignment: .top)
            }
        }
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
            row(tr("메뉴 막대에 아이콘 보이기")) { toggle($model.settings.menuBar) }
            line
            row(tr("런처 자동 업데이트")) { toggle($model.settings.autoUpdate) }
            line
            row(tr("버전")) {
                value([model.update.current ?? "-", model.newVersion == nil ? model.notice : nil].compactMap { $0 }.joined(separator: " · "))
                if let old = model.update.previousVersion { Button(tr("v%1로 되돌리기", old)) { model.replaceApp(with: .previous) } }
                if let new = model.newVersion { Button(tr("v%1로 업데이트", new)) { model.replaceApp(with: .prepared) } }
                else { Button(tr("지금 확인")) { model.checkForUpdate() } }
            }
            .disabled(model.work != nil)
        case .graphics:
            row(tr("Retina 해상도 (선명하지만 더 무거워요)")) { toggle($model.settings.retina) }
            line
            row(tr("Metal HUD 보이기 (FPS)")) { toggle($model.settings.metalHUD) }
            line
            row(tr("맥 전체 화면 쓰기 (새 데스크톱에서)")) { toggle($model.settings.fullScreenSpace) }
            line
            row(tr("게임 중에는 화면 끄지 않기")) { toggle($model.settings.keepAwake) }
            note(tr("바꾼 설정은 다음에 켤 때부터 적용돼요."))
        case .performance:
            let d3dmetal = model.launcher.d3dMetalVersion != nil
            row(tr("그래픽 엔진")) {
                if d3dmetal { picker($model.settings.engine, GraphicsEngine.allCases, \.title) }
                else {
                    value(GraphicsEngine.dxmt.title)
                    if D3DMetalRelease.newest() != nil { Button(tr("D3DMetal 받기")) { model.askingForD3DMetal = true }.disabled(model.work != nil || model.status?.wineRunning == true) }
                }
            }
            line
            row(tr("프레임 제한")) { picker($model.settings.maxFPS, Settings.maxFPSChoices, fps) }
            line
            row(tr("게임이 안 보일 때 FPS")) { picker($model.settings.hiddenFPS, Settings.hiddenFPSChoices, fps) }
            line
            if d3dmetal, model.settings.engine == .d3dmetal {
                row(tr("게임의 DLSS를 MetalFX로 돌리기")) { toggle($model.settings.metalFX) }
                line
                row(tr("레이 트레이싱 (DX12, 많이 무거워요)")) { toggle($model.settings.rayTracing) }
                line
                row(tr("Metal 4로 그리기 (DX12, 멈출 수 있어요)")) { toggle($model.settings.metal4) }
            } else {
                row(tr("MetalFX로 화면 키우기 (선명하지만 더 무거워요)")) { toggle($model.settings.upscale) }
            }
            note(tr("아직 무한대로 확인하지 못한 설정이에요. 다음에 켤 때부터 적용돼요."))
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
            row("Wine") {
                value(model.status?.wine.map { $0.components(separatedBy: "-").last ?? $0 } ?? tr("아직 없어요")).help(model.status?.wine ?? "")
                if model.launcher.previousWine != nil { Button(tr("이전 Wine으로")) { model.usePreviousWine() } }
                if model.status?.wine != nil { Button(model.launcher.wineIsOutdated ? tr("Wine 업데이트") : tr("다시 설치")) { model.reinstallWine() } }
            }
            .disabled(model.work != nil || model.status?.wineRunning == true)
            line
            row(tr("환경 변수")) {
                TextField("", text: $model.settings.variables, prompt: Text(verbatim: "NAME=value")).textFieldStyle(.roundedBorder).frame(width: 240)
                    .environment(\.layoutDirection, .leftToRight)
            }
            line
            row(tr("자세한 Wine 기록 (문제를 찾을 때만)")) { toggle($model.settings.wineLog) }
            line
            row(tr("데이터 폴더")) {
                Button(tr("로그 폴더")) { model.open(model.launcher.home.logs) }
                Button(tr("Finder에서 보기")) { model.open(model.launcher.home.root) }
            }
            line
            row(tr("문제 보고")) { Button(tr("파일 만들기")) { model.makeReport() }.disabled(model.work != nil) }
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
