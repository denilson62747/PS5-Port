import SwiftUI
import AVFoundation

// GAMEPORT X: intro em vídeo ao abrir o app
struct LCIntroOverlay: ViewModifier {
    private static var alreadyPlayed = false

    @State private var player: AVPlayer? = LCIntroOverlay.makePlayer()
    @Environment(\.scenePhase) private var scenePhase

    private static func makePlayer() -> AVPlayer? {
        guard !alreadyPlayed,
              let url = Bundle(for: LCIntroLayerView.self).url(forResource: "gameport_intro", withExtension: "mp4")
        else { return nil }
        return AVPlayer(url: url)
    }

    func body(content: Content) -> some View {
        content.overlay(
            Group {
                if let player {
                    ZStack(alignment: .bottomTrailing) {
                        Color.black.ignoresSafeArea()
                        LCIntroVideo(player: player).ignoresSafeArea()
                        Button("Pular") { finish() }
                            .font(.headline)
                            .foregroundColor(.white)
                            .padding(.horizontal, 18)
                            .padding(.vertical, 10)
                            .background(Capsule().fill(Color.black.opacity(0.6)))
                            .padding(20)
                    }
                    .onAppear { player.play() }
                    .onChange(of: scenePhase) { phase in
                        if phase == .active { player.play() }
                    }
                    .onReceive(NotificationCenter.default.publisher(for: .AVPlayerItemDidPlayToEndTime)) { note in
                        if (note.object as? AVPlayerItem) === player.currentItem { finish() }
                    }
                    .onReceive(NotificationCenter.default.publisher(for: .AVPlayerItemFailedToPlayToEndTime)) { note in
                        if (note.object as? AVPlayerItem) === player.currentItem { finish() }
                    }
                }
            }
        )
    }

    private func finish() {
        LCIntroOverlay.alreadyPlayed = true
        player?.pause()
        player = nil
    }
}

private final class LCIntroLayerView: UIView {
    override class var layerClass: AnyClass { AVPlayerLayer.self }
}

private struct LCIntroVideo: UIViewRepresentable {
    let player: AVPlayer

    func makeUIView(context: Context) -> LCIntroLayerView {
        let view = LCIntroLayerView()
        let layer = view.layer as? AVPlayerLayer
        layer?.player = player
        layer?.videoGravity = .resizeAspect
        return view
    }

    func updateUIView(_ uiView: LCIntroLayerView, context: Context) {}
}
