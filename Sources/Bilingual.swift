import SwiftUI
import Translation
import NaturalLanguage

enum Direction:CaseIterable,Hashable {
    case toEnglish, toChinese
    var title:String { self == .toEnglish ? L("中文 → 英文") : L("英文 → 中文") }
    var source:Locale.Language { Locale.Language(identifier:self == .toEnglish ? "zh-Hans" : "en") }
    var target:Locale.Language { Locale.Language(identifier:self == .toEnglish ? "en" : "zh-Hans") }
    static func detect(_ clip:Clip) -> Self? {
        guard clip.kind == "文本" else { return nil }
        let sample = String(clip.text.prefix(512))
        if sample.range(of:"[一-鿿㐀-䶿]",options:.regularExpression) != nil {
            return NLLanguageRecognizer.dominantLanguage(for:sample) == .japanese ? nil : .toEnglish
        }
        guard sample.range(of:"[a-zA-Z]",options:.regularExpression) != nil else { return nil }
        if sample.count > 24, let lang = NLLanguageRecognizer.dominantLanguage(for:sample),lang != .english { return nil }
        return .toChinese
    }
    func translate(_ text:String) async throws -> String {
        let session = TranslationSession(installedSource:source,target:target)
        let result = try await session.translate(text).targetText
        guard !result.trimmingCharacters(in:.whitespacesAndNewlines).isEmpty else { throw TranslationError.nothingToTranslate }
        return result
    }
}

enum TranslationResult {
    case pending, missing, failed, ready(String)
}

extension History {
    func translatedClip(_ c:Clip) -> Clip? {
        guard case .ready(let text) = translations[c.id] else { return nil }
        return Clip(text:text)
    }
    func pruneTranslations() {
        let ids = Set(items.map(\.id))
        translations = translations.filter { ids.contains($0.key) }
        for id in translationTasks.keys.filter({ !ids.contains($0) }) {
            translationTasks.removeValue(forKey:id)?.cancel()
        }
    }
    func resetTranslations() {
        for task in translationTasks.values { task.cancel() }
        translationTasks.removeAll()
        translations.removeAll()
    }
    func translate(_ c:Clip, retry:Bool = false) {
        guard translationTasks[c.id] == nil, let direction = Direction.detect(c) else { return }
        if case .ready = translations[c.id] { return }
        if !retry, translations[c.id] != nil { return }
        let id = c.id
        translations[id] = .pending
        translationTasks[id] = Task { @MainActor [weak self] in
            let result:TranslationResult
            do {
                try Task.checkCancellation()
                result = .ready(try await direction.translate(c.text))
            } catch TranslationError.notInstalled {
                result = .missing
            } catch { result = .failed }
            guard !Task.isCancelled, let self else { return }
            self.translationTasks[id] = nil
            guard self.items.contains(where: { $0.id == id }) else { return }
            self.translations[id] = result
        }
    }
}

struct TranslationPreview:View {
    @ObservedObject var history:History
    let clip:Clip
    let direction:Direction
    let autoPaste:Bool
    let settings:()->Void
    let paste:(Clip)->Void
    var body:some View {
        VStack(alignment:.leading,spacing:7) {
            Divider()
            HStack {
                Text(direction.title).font(.callout.weight(.medium)).lineLimit(1).minimumScaleFactor(0.85).foregroundStyle(.secondary)
                Spacer()
                switch history.translations[clip.id] {
                case .ready:
                    Button(autoPaste ? L("粘贴译文  ⌥↩") : L("复制译文  ⌥↩")) {
                        if let text = history.translatedClip(clip) { paste(text) }
                    }.buttonStyle(.borderedProminent).controlSize(.small)
                case .missing:
                    Button(L("设置语言包"),action:settings).buttonStyle(.bordered)
                case .failed:
                    Button(L("重试")) { history.translate(clip,retry:true) }.buttonStyle(.bordered)
                default:
                    ProgressView().controlSize(.small)
                    Text(L("正在翻译…")).font(.caption)
                }
            }
            switch history.translations[clip.id] {
            case .ready(let text):
                ScrollView {
                    Text(text).font(.system(size:history.expanded ? 18:15)).lineSpacing(4)
                        .textSelection(.enabled).frame(maxWidth:.infinity,alignment:.leading)
                }.frame(maxHeight:.infinity)
            case .missing: Text(L("请先下载系统翻译语言包。")).foregroundStyle(.secondary)
            case .failed: Text(L("翻译失败，仍可按回车粘贴原文。")).foregroundStyle(.secondary)
            default: EmptyView()
            }
        }.onAppear { history.translate(clip,retry:true) }
    }
}

struct LanguagePack:View {
    let direction:Direction
    @State private var config:TranslationSession.Configuration?
    @State private var status:LanguageAvailability.Status?
    @State private var failed = false
    func refresh() async {
        status = await LanguageAvailability().status(from:direction.source,to:direction.target)
    }
    var body:some View {
        LabeledContent(direction.title) {
            if config != nil { ProgressView().controlSize(.small); Text(L("正在准备…")) }
            else if status == .installed { Label(L("已就绪"),systemImage:"checkmark.circle.fill").foregroundStyle(.green) }
            else if status == .unsupported { Text(L("系统暂不支持")) }
            else if status == nil { ProgressView().controlSize(.small) }
            else {
                Button(failed ? L("重试下载") : L("下载语言包")) {
                    failed = false
                    config = .init(source:direction.source,target:direction.target)
                }
            }
        }
        .task { await refresh() }
        .onReceive(NotificationCenter.default.publisher(for:NSApplication.didBecomeActiveNotification)) { _ in
            Task { await refresh() }
        }
        .translationTask(config) { session in
            do { try await session.prepareTranslation() } catch { failed = true }
            await refresh()
            config = nil
        }
    }
}

struct TranslationSettings:View {
    @ObservedObject var p:Preferences
    var body:some View {
        Section {
            Toggle(L("复制后自动中英互译"),isOn:$p.value.bilingual)
        } header:{ Text(L("本机翻译")) } footer:{
            Text(L("中文译成英文，英文译成简体中文。译文仅在内存中缓存，不会覆盖原文。"))
        }
        Section {
            ForEach(Direction.allCases,id:\.self) { direction in LanguagePack(direction:direction) }
        } header:{ Text(L("系统语言包")) } footer:{
            Text(L("首次下载需要联网，安装后可离线翻译。下载完成后重新打开搜索面板即可。"))
        }
        Section(L("选中记录后")) {
            LabeledContent(p.value.autoPaste ? L("粘贴原文") : L("复制原文"),value:"↩")
            LabeledContent(p.value.autoPaste ? L("粘贴译文") : L("复制译文"),value:"⌥ ↩")
        }
    }
}
