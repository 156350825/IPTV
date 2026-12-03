import SwiftUI
import AVKit

struct PlayerView: View {
    let channel: Channel
    @Environment(\.dismiss) private var dismiss
    private let player: AVPlayer

    init(channel: Channel) {
        self.channel = channel
        if let url = URL(string: channel.url) {
            self.player = AVPlayer(playerItem: AVPlayerItem(url: url))
        } else {
            self.player = AVPlayer(playerItem: nil)
        }
    }

    var body: some View {
        NavigationStack {
            VideoPlayer(player: player)
                .ignoresSafeArea(edges: .top)
                .navigationTitle(channel.name)
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("完成") { dismiss() }
                    }
                }
                .onAppear { player.play() }
                .onDisappear { player.pause() }
        }
    }
}
