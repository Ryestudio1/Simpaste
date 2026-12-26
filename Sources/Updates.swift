import SwiftUI

struct ReleaseCheck {
    static let page = URL(string:"https://github.com/Ryestudio1/Simpaste/releases/latest")!
    static let endpoint = URL(string:"https://api.github.com/repos/Ryestudio1/Simpaste/releases/latest")!
    struct Release:Decodable { let tag_name:String }
    static func version(_ tag:String) -> [Int]? {
        let name = tag.hasPrefix("v") ? String(tag.dropFirst()) : tag
        let parts = name.split(separator:".",omittingEmptySubsequences:false)
        let values = parts.compactMap { Int($0) }
        guard values.count == 3, parts.count == 3, values.allSatisfy({ $0 >= 0 }) else { return nil }
        return values
    }
    static func check(current:String) async throws -> String? {
        var request = URLRequest(url:endpoint,cachePolicy:.reloadIgnoringLocalCacheData,timeoutInterval:12)
        request.setValue("Simpaste",forHTTPHeaderField:"User-Agent")
        let session = URLSession(configuration:.ephemeral)
        defer { session.finishTasksAndInvalidate() }
        let (data,response) = try await session.data(for:request)
        guard (response as? HTTPURLResponse)?.statusCode == 200 else { throw URLError(.badServerResponse) }
        let tag = try JSONDecoder().decode(Release.self,from:data).tag_name
        guard let local = version(current), let remote = version(tag) else { throw URLError(.cannotParseResponse) }
        return local.lexicographicallyPrecedes(remote) ? tag : nil
    }
}

struct UpdateButton:View {
    let current = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? ""
    @State private var busy = false
    @State private var message = ""
    @State private var showing = false
    var body:some View {
        VStack(alignment:.leading,spacing:6) {
            Text(L("版本 ") + current).font(.caption).foregroundStyle(.secondary)
            Button {
                busy = true
                Task { @MainActor in
                    do {
                        if let tag = try await ReleaseCheck.check(current:current) {
                            message = L("发现新版本 ") + tag + L("。请前往 GitHub 下载安装包，退出后替换原应用。")
                        } else { message = L("当前版本 ") + current + L(" 已是最新或高于公开版本。") }
                    } catch { message = L("暂时无法检查更新，请稍后重试或查看 GitHub 发布页。") }
                    busy = false
                    showing = true
                }
            } label: {
                Label(busy ? L("正在检查…") : L("检查更新"),systemImage:"arrow.clockwise")
            }.disabled(busy).controlSize(.small)
            .help(L("手动访问 GitHub Releases，不发送剪贴板内容"))
            .alert(L("Simpaste 更新"),isPresented:$showing) {
                Button(L("查看发布页")) { NSWorkspace.shared.open(ReleaseCheck.page) }
                Button(L("关闭"),role:.cancel) {}
            } message: { Text(message) }
        }.padding(.vertical,8).padding(.leading,6)
    }
}
