import Foundation
import Combine

final class ChannelStore: ObservableObject {
    @Published var channels: [Channel] = []
    @Published var errorMessage: String?

    private let storageKey = "iptv.channels.v1"

    init() {
        if UserDefaults.standard.data(forKey: storageKey) == nil {
            let bundled = bundledChannels()
            if !bundled.isEmpty {
                channels = bundled
                save()
            }
        } else {
            load()
        }
    }

    func importPlaylist(urlString: String) async {
        let trimmed = urlString.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let url = URL(string: trimmed),
              let scheme = url.scheme?.lowercased(),
              scheme == "http" || scheme == "https" else {
            setError("请输入有效的 http(s) 播放列表地址")
            return
        }

        do {
            let (data, response) = try await URLSession.shared.data(from: url)
            if let status = (response as? HTTPURLResponse)?.statusCode, status != 200 {
                throw NSError(domain: "IPTV", code: status,
                              userInfo: [NSLocalizedDescriptionKey: "HTTP \(status)"])
            }
            let text = String(data: data, encoding: .utf8) ?? String(decoding: data, as: UTF8.self)
            let parsed = PlaylistParser.parse(text: text, baseURL: url)
            guard !parsed.isEmpty else {
                throw NSError(domain: "IPTV", code: -1,
                              userInfo: [NSLocalizedDescriptionKey: "未解析到可用频道"])
            }
            await MainActor.run {
                self.channels = parsed
                self.errorMessage = nil
                self.save()
            }
        } catch {
            setError("导入失败：\(error.localizedDescription)")
        }
    }

    func addChannel(name: String, url: String) {
        let channelName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let channelURL = url.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !channelName.isEmpty, !channelURL.isEmpty,
              URL(string: channelURL)?.scheme != nil else {
            setError("频道名称与地址不能为空，且地址需包含协议")
            return
        }
        channels.append(Channel(name: channelName, url: channelURL))
        errorMessage = nil
        save()
    }

    func removeChannels(at offsets: IndexSet) {
        channels = channels.enumerated()
            .filter { !offsets.contains($0.offset) }
            .map { $0.element }
        save()
    }

    func resetToBundled() {
        let bundled = bundledChannels()
        guard !bundled.isEmpty else {
            setError("未找到内置频道列表")
            return
        }
        channels = bundled
        errorMessage = nil
        save()
    }

    private func bundledChannels() -> [Channel] {
        guard let url = Bundle.main.url(forResource: "channels", withExtension: "m3u"),
              let text = try? String(contentsOf: url, encoding: .utf8) else { return [] }
        return PlaylistParser.parse(text: text, baseURL: nil)
    }

    private func load() {
        guard let data = UserDefaults.standard.data(forKey: storageKey),
              let decoded = try? JSONDecoder().decode([Channel].self, from: data) else { return }
        channels = decoded
    }

    private func save() {
        guard let data = try? JSONEncoder().encode(channels) else { return }
        UserDefaults.standard.set(data, forKey: storageKey)
    }

    private func setError(_ message: String) {
        DispatchQueue.main.async {
            self.errorMessage = message
        }
    }
}
