import Foundation

enum PlaylistParser {
    static func parse(text: String, baseURL: URL?) -> [Channel] {
        let lines = text.components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }

        var channels: [Channel] = []
        var pendingName: String?
        var pendingGroup: String?

        for line in lines {
            if line.isEmpty || line.hasPrefix("#EXTM3U") { continue }

            if line.hasPrefix("#EXTINF") {
                let info = parseExtInf(line)
                pendingName = info.name
                pendingGroup = info.group
                continue
            }

            if line.hasPrefix("#") { continue }

            guard let url = resolvedURL(line, base: baseURL),
                  let scheme = url.scheme?.lowercased(),
                  scheme == "http" || scheme == "https" else { continue }

            var name = url.lastPathComponent
            if let candidate = pendingName, !candidate.isEmpty { name = candidate }
            let group = (pendingGroup?.isEmpty == false) ? pendingGroup! : "未分组"

            channels.append(Channel(name: name, group: group, url: url.absoluteString))
            pendingName = nil
            pendingGroup = nil
        }

        return channels
    }

    private static func parseExtInf(_ line: String) -> (name: String?, group: String?) {
        let parts = line.split(separator: ",", maxSplits: 1, omittingEmptySubsequences: false)
        let meta = parts.first.map(String.init) ?? ""
        let rawName = parts.count > 1 ? String(parts[1]).trimmingCharacters(in: .whitespaces) : ""
        let tvgName = attribute("tvg-name", in: meta)
        let group = attribute("group-title", in: meta)
        let name = rawName.isEmpty ? tvgName : rawName
        return (name, group)
    }

    private static func attribute(_ key: String, in meta: String) -> String? {
        let pattern = key + "=\"([^\"]*)\""
        guard let regex = try? NSRegularExpression(pattern: pattern, options: []),
              let match = regex.firstMatch(in: meta, options: [], range: NSRange(meta.startIndex..., in: meta)),
              let range = Range(match.range(at: 1), in: meta) else { return nil }
        let value = String(meta[range])
        return value.isEmpty ? nil : value
    }

    private static func resolvedURL(_ string: String, base: URL?) -> URL? {
        if let url = URL(string: string), url.scheme != nil { return url }
        guard let base = base else { return nil }
        return URL(string: string, relativeTo: base)?.absoluteURL
    }
}
