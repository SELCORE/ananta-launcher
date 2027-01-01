import AVFoundation
import SwiftUI

/// The official site's video, with one picture out of it for the moments it doesn't play.
struct Hero {
    let video: URL, still: NSImage

    static func load(_ video: URL) async -> Hero? {
        let generator = AVAssetImageGenerator(asset: AVURLAsset(url: video))
        generator.maximumSize = CGSize(width: 1920, height: 1080)
        guard let picture = try? await generator.image(at: CMTime(seconds: 2, preferredTimescale: 600)).image else { return nil }
        return Hero(video: video, still: NSImage(cgImage: picture, size: .zero))
    }
}

/// Loops without sound. Stands still while `playing` is off or the window can't be seen, so it costs nothing during a game.
struct LoopingVideo: NSViewRepresentable {
    let url: URL
    let playing: Bool

    func makeNSView(context: Context) -> PlayerView { PlayerView(url) }
    func updateNSView(_ view: PlayerView, context: Context) { view.wanted = playing; view.apply() }
    static func dismantleNSView(_ view: PlayerView, coordinator: ()) { view.player.pause() }

    final class PlayerView: NSView {
        let player = AVQueuePlayer()
        var wanted = false
        private let looper: AVPlayerLooper
        private var observer: NSObjectProtocol?

        init(_ url: URL) {
            looper = AVPlayerLooper(player: player, templateItem: AVPlayerItem(url: url))
            super.init(frame: .zero)
            let picture = AVPlayerLayer(player: player)
            picture.videoGravity = .resizeAspectFill
            layer = picture
            wantsLayer = true
            player.isMuted = true
            player.preventsDisplaySleepDuringVideoPlayback = false
        }
        required init?(coder: NSCoder) { fatalError() }
        deinit { if let observer { NotificationCenter.default.removeObserver(observer) } }

        override func viewDidMoveToWindow() {
            super.viewDidMoveToWindow()
            if let observer { NotificationCenter.default.removeObserver(observer) }
            observer = window.map {
                NotificationCenter.default.addObserver(forName: NSWindow.didChangeOcclusionStateNotification, object: $0, queue: .main) { [weak self] _ in self?.apply() }
            }
            apply()
        }
        override func hitTest(_ point: NSPoint) -> NSView? { nil }
        func apply() {
            if wanted, window?.occlusionState.contains(.visible) == true { player.play() } else { player.pause() }
        }
    }
}
