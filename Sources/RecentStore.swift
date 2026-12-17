import Foundation

// One file per clip so a new copy never rewrites the entire image history.
final class RecentStore {
    let directory:URL
    private let queue = DispatchQueue(label:"studio.rye.Simpaste.recents",qos:.utility)
    private let fm = FileManager.default
    private var saved = [UUID:Date]()
    var report:((String)->Void)?

    init(beside file:URL) {
        directory = file.deletingLastPathComponent().appendingPathComponent("Recents",isDirectory:true)
    }
    private func path(_ id:UUID) -> URL {
        directory.appendingPathComponent(id.uuidString + ".plist")
    }
    private func files() throws -> [URL] {
        guard fm.fileExists(atPath:directory.path) else { return [] }
        return try fm.contentsOfDirectory(at:directory,includingPropertiesForKeys:nil)
            .filter { $0.pathExtension == "plist" && UUID(uuidString:$0.deletingPathExtension().lastPathComponent) != nil }
    }
    func restore(excluding stars:Set<UUID>) -> [Clip] {
        queue.sync {
            var clips = [Clip]()
            do {
                for url in try files() {
                    let id = UUID(uuidString:url.deletingPathExtension().lastPathComponent)!
                    saved[id] = .distantPast
                    guard !stars.contains(id) else { continue }
                    guard let data = try? Data(contentsOf:url,options:.mappedIfSafe),
                          let clip = try? PropertyListDecoder().decode(Clip.self,from:data),
                          clip.id == id, !clip.favorite else {
                        report?("部分历史记录已损坏，无法恢复")
                        continue
                    }
                    saved[id] = clip.date
                    clips.append(clip)
                }
            } catch { report?("无法读取本地历史记录") }
            return clips
        }
    }
    func update(_ clips:[Clip]) {
        queue.async { [self] in
            let ids = Set(clips.map(\.id))
            var failed = false
            for id in saved.keys.filter({ !ids.contains($0) }) {
                do {
                    if fm.fileExists(atPath:path(id).path) { try fm.removeItem(at:path(id)) }
                    saved[id] = nil
                } catch { failed = true }
            }
            for clip in clips where saved[clip.id] != clip.date {
                do {
                    try fm.createDirectory(at:directory,withIntermediateDirectories:true,attributes:[.posixPermissions:0o700])
                    let encoder = PropertyListEncoder()
                    encoder.outputFormat = .binary
                    try encoder.encode(clip).write(to:path(clip.id),options:.atomic)
                    saved[clip.id] = clip.date
                } catch { failed = true }
            }
            if failed { DispatchQueue.main.async { self.report?("本地历史未完全同步，请检查磁盘空间和权限") } }
        }
    }
    func flush() { queue.sync {} }
    func clear() {
        queue.sync {
            do {
                for url in try files() { try fm.removeItem(at:url) }
                saved.removeAll()
            } catch { report?("无法清除本地历史，请检查文件权限") }
        }
    }
}
