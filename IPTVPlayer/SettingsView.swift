import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var store: ChannelStore
    @Environment(\.dismiss) private var dismiss

    @State private var playlistURL = ""
    @State private var channelName = ""
    @State private var channelURL = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("导入 M3U8 播放列表") {
                    TextField("https://example.com/list.m3u8", text: $playlistURL)
                        .textInputAutocapitalization(.never)
                        .keyboardType(.URL)
                    Button("导入并替换列表") {
                        Task { await store.importPlaylist(urlString: playlistURL) }
                    }
                }

                Section("手动添加单个频道") {
                    TextField("频道名称", text: $channelName)
                    TextField("M3U8 地址", text: $channelURL)
                        .textInputAutocapitalization(.never)
                        .keyboardType(.URL)
                    Button("添加") {
                        store.addChannel(name: channelName, url: channelURL)
                        if store.errorMessage == nil {
                            channelName = ""
                            channelURL = ""
                        }
                    }
                }

                Section("内置列表") {
                    Button("恢复内置频道列表") {
                        store.resetToBundled()
                    }
                }

                if let error = store.errorMessage {
                    Section("提示") {
                        Text(error)
                            .foregroundStyle(.red)
                    }
                }
            }
            .navigationTitle("频道设置")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("完成") { dismiss() }
                }
            }
        }
    }
}
