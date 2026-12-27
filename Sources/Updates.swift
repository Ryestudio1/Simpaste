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
    enum Failure:Error { case limited, invalid, offline, unreachable }
    static func releaseTag(_ url:URL?) throws -> String {
        guard let url, url.scheme == "https", url.host == page.host,
              url.pathComponents.dropLast().elementsEqual(page.deletingLastPathComponent().appendingPathComponent("tag").pathComponents),
              version(url.lastPathComponent) != nil else { throw Failure.invalid }
        return url.lastPathComponent
    }
    static func latest(using session:URLSession) async throws -> String {
        var request = URLRequest(url:endpoint,cachePolicy:.reloadIgnoringLocalCacheData,timeoutInterval:8)
        request.setValue("Simpaste",forHTTPHeaderField:"User-Agent")
        var limited = false
        do {
            let (data,response) = try await session.data(for:request)
            guard let http = response as? HTTPURLResponse else { throw Failure.invalid }
            limited = http.statusCode == 429 || (http.statusCode == 403 && http.value(forHTTPHeaderField:"X-RateLimit-Remaining") == "0")
            guard http.statusCode == 200, http.url?.host == endpoint.host,
                  let tag = try? JSONDecoder().decode(Release.self,from:data).tag_name,
                  version(tag) != nil else { throw Failure.invalid }
            return tag
        } catch {
            try Task.checkCancellation()
            // GitHub redirects /latest to the latest published stable tag even when
            // the unauthenticated API quota is exhausted. No page scraping needed.
            request.url = page
            request.httpMethod = "HEAD"
            do {
                let (_,response) = try await session.data(for:request)
                guard let http = response as? HTTPURLResponse, http.statusCode == 200 else { throw Failure.unreachable }
                return try releaseTag(http.url)
            } catch let error as URLError where error.code == .notConnectedToInternet {
                throw Failure.offline
            } catch {
                if limited { throw Failure.limited }
                throw (error as? Failure) ?? .unreachable
            }
        }
    }
    static func check(current:String) async throws -> String? {
        let config = URLSessionConfiguration.ephemeral
        config.timeoutIntervalForResource = 12
        let session = URLSession(configuration:config)
        defer { session.finishTasksAndInvalidate() }
        let tag = try await latest(using:session)
        guard let local = version(current), let remote = version(tag) else { throw Failure.invalid }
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
                    } catch ReleaseCheck.Failure.limited {
                        message = L("GitHub 检查次数已达上限，备用发布页也无法访问。请稍后重试。")
                    } catch ReleaseCheck.Failure.offline {
                        message = L("当前处于离线状态，请联网后重试。")
                    } catch ReleaseCheck.Failure.invalid {
                        message = L("无法识别发布版本，请查看 GitHub 发布页。")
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
