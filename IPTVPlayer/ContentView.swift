import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var store: ChannelStore
    @State private var showingSettings = false
    @State private var selectedChannel: Channel?

    var body: some View {
        NavigationStack {
            Group {
                if store.channels.isEmpty {
                    VStack(spacing: 12) {
                        Image(systemName: "tv")
                            .font(.system(size: 52))
                            .foregroundStyle(.secondary)
                        Text("尚未导入频道")
                            .font(.title2)
                        Text("点击右上角导入 M3U8 播放列表，或手动添加频道。")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                    }
                } else {
                    List {
                        ForEach(store.channels) { channel in
                            Button {
                                selectedChannel = channel
                            } label: {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(channel.name)
                                        .font(.headline)
                                    Text(channel.group)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                    Text(channel.url)
                                        .font(.caption2)
                                        .foregroundStyle(.tertiary)
                                        .lineLimit(1)
                                }
                            }
                        }
                        .onDelete { offsets in
                            store.removeChannels(at: offsets)
                        }
                    }
                }
            }
            .navigationTitle("IPTV")
            .toolbar {
                Button("导入") { showingSettings = true }
            }
            .sheet(isPresented: $showingSettings) {
                SettingsView()
            }
            .sheet(item: $selectedChannel) { channel in
                PlayerView(channel: channel)
            }
        }
    }
}
