import SwiftUI
import Carbon

struct Options: Codable, Equatable {
    // The first six indices are persisted by earlier versions.
    static let modifiers = ["⇧⌘","⌥⌘","⌃⌥","⌃⇧","⌃⌘","⌃⌥⌘","⌘","⌥","⌃","⌥⇧","⌃⇧⌘","⌥⇧⌘","⌃⌥⇧","⌃⌥⇧⌘",""]
    static let masks = modifiers.map { name -> Int in
        var flags = 0
        if name.contains("⌘") { flags |= cmdKey }
        if name.contains("⇧") { flags |= shiftKey }
        if name.contains("⌃") { flags |= controlKey }
        if name.contains("⌥") { flags |= optionKey }
        return flags
    }
    static let codes:[String:Int] = {
        var map = Dictionary(uniqueKeysWithValues:zip("ABCDEFGHIJKLMNOPQRSTUVWXYZ".map(String.init),
            [0,11,8,2,14,3,5,4,34,38,40,37,46,45,31,35,12,15,1,17,32,9,13,7,16,6]))
        for (i,k) in [29,18,19,20,21,23,22,26,28,25].enumerated() { map[String(i)] = k }
        for (i,k) in [122,120,99,118,96,97,98,100,101,109,103,111,105,107,113,106,64,79,80,90].enumerated() { map["F"+String(i+1)] = k }
        map.merge(["空格":49,"↑":126,"↓":125,"←":123,"→":124,"/":44,".":47,",":43,";":41,"-":27,"=":24,"[":33,"]":30,"`":50,"'":39,"\\":42,"↩":36,"⇥":48],uniquingKeysWith:{ first,_ in first })
        return map
    }()
    var modifier = 0
    var letter = "V"
    var shortcut:String { Self.modifiers[modifier] + (letter == "空格" ? L(letter) : letter) }
    private var interfaceLanguage:AppLanguage?
    var language:AppLanguage {
        get { interfaceLanguage ?? .simplified }
        set { interfaceLanguage = newValue }
    }
    private var borderSkin:SkinStyle?
    var skin:SkinStyle {
        get { borderSkin ?? SkinStyle() }
        set { borderSkin = newValue }
    }
    var theme = 0
    var startup = true
    var autoPaste = true
    var plain = false
    var notify = true
    var fly = true
    var duration = 1.5
    var speed = 1.0
    var selection = true
    var thumbnails = true
    private var preferredRows:Int?
    static let rowRange = 6...16
    var rows:Int {
        get { min(Self.rowRange.upperBound,max(Self.rowRange.lowerBound,preferredRows ?? 9)) }
        set { preferredRows = newValue }
    }
    fileprivate var retainRecents:Bool?
    var keepHistory:Bool {
        get { retainRecents == true }
        set { retainRecents = newValue }
    }
    var limit = 100
    // Missing in v0.3.3 preferences. Keep the other settings when upgrading.
    private var customMB: Int?
    static let capacityRange = 1...4096
    var capacityMB: Int {
        get { min(4096, max(1, customMB ?? 100)) }
        set { customMB = min(4096, max(1, newValue)) }
    }
    var capacityBytes: Int { capacityMB * 1_000_000 }
    private var disableOCR:Bool?
    private var disableTranslation:Bool?
    var bilingual:Bool {
        get { disableTranslation != true }
        set { disableTranslation = !newValue }
    }
    var ocr:Bool {
        get { disableOCR != true }
        set { disableOCR = !newValue }
    }
    var ignored = Set<String>()
    var excluded = [String:String]()
}

final class Preferences:ObservableObject {
    let skinImage = SkinImage()
    let defaults:UserDefaults
    var apply:((Options,Options)->Void)?
    @Published var translationPage = false
    @Published var conflict = false
    @Published var recording = false
    @Published var keyError = ""
    var register:((Options)->Bool)?
    func commit(_ candidate:Options) {
        var next = candidate
        recording = false
        keyError = ""
        if candidate.shortcut != value.shortcut || conflict {
            if register?(candidate) == true { conflict = false }
            else {
                next.letter = value.letter
                next.modifier = value.modifier
                keyError = L("无法注册 ") + candidate.shortcut + L("，请换一个组合。原设置已保留。")
            }
        }
        value = next
    }
    func capture(_ code:Int,_ flags:NSEvent.ModifierFlags) {
        if code == kVK_Escape { recording = false; keyError = ""; return }
        var mask = 0
        if flags.contains(.command) { mask |= cmdKey }
        if flags.contains(.option) { mask |= optionKey }
        if flags.contains(.control) { mask |= controlKey }
        if flags.contains(.shift) { mask |= shiftKey }
        guard let name = Options.codes.first(where:{ $0.value == code })?.key,
              let index = Options.masks.firstIndex(of:mask),
              mask != 0 || (name.hasPrefix("F") && name.count > 1) else {
            keyError = L("请搭配 ⌘、⌥ 或 ⌃，也可以单独使用 F1–F20。")
            return
        }
        if mask == cmdKey && ["V","C","X","Q","W",",","A","Z","⇥","空格"].contains(name) {
            keyError = L("请避开常用系统或编辑快捷键，试试再加一个修饰键。")
            return
        }
        var next = value
        next.modifier = index
        next.letter = name
        commit(next)
    }
    @Published var value:Options {
        didSet {
            guard oldValue != value else { return }
            AppLanguage.current = value.language
            defaults.set(try? JSONEncoder().encode(value),forKey:"preferences.v1")
            apply?(oldValue,value)
        }
    }
    init(_ defaults:UserDefaults = .standard) {
        self.defaults = defaults
        if let data = defaults.data(forKey:"preferences.v1"),
           let saved = try? JSONDecoder().decode(Options.self,from:data),
           Options.modifiers.indices.contains(saved.modifier),Options.codes[saved.letter] != nil {
            value = saved
        } else {
            var initial = Options()
            initial.fly = !defaults.bool(forKey:"disableFlight")
            value = initial
        }
        if value.retainRecents == nil && defaults.bool(forKey:"enableRecentStorageOnce") {
            value.keepHistory = true
            defaults.set(try? JSONEncoder().encode(value),forKey:"preferences.v1")
            defaults.removeObject(forKey:"enableRecentStorageOnce")
        }
        AppLanguage.current = value.language
    }
}

struct LogoClicks {
    private var count = 0
    private var last:TimeInterval = 0
    mutating func register(at now:TimeInterval) -> Bool {
        count = now - last <= 1.2 ? count + 1 : 1
        last = now
        guard count == 10 else { return false }
        count = 0
        return true
    }
}

struct SettingsView:View {
    @State private var clicks = LogoClicks()
    @State private var showLulu = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    private static let lulu = LuluBorder.portrait
    private func dismissLulu() {
        withAnimation(.easeOut(duration:0.16)) { showLulu = false }
    }
    @ObservedObject var p:Preferences
    let preview:()->Void
    let permission:()->Void
    @State private var tab = CommandLine.arguments.contains("--skin-settings") ? 5 : CommandLine.arguments.contains("--history-settings") ? 2 : CommandLine.arguments.contains("--setup-paste") ? 3 : 0
    @State private var reset = false
    @State private var trusted = AXIsProcessTrusted()
    @State private var invalidApp = false
    private var categories:[String] { [L("通用"),L("灵动岛"),L("历史记录"),L("隐私"),L("中英互译"),L("边框皮肤")] }
    private let icons = ["slider.horizontal.3","capsule.fill","clock.arrow.circlepath","hand.raised.fill","translate","paintpalette.fill"]
    private let colors:[Color] = [.blue,.purple,.orange,.teal,.indigo,.pink]
    var body:some View {
        HStack(spacing:0) {
            VStack(alignment:.leading,spacing:6) {
                Button {
                    if clicks.register(at:ProcessInfo.processInfo.systemUptime), Self.lulu != nil {
                        p.recording = false
                        withAnimation(reduceMotion ? .easeIn(duration:0.15) : .spring(duration:0.55,bounce:0.37)) {
                            showLulu = true
                        }
                    }
                } label: {
                    HStack(spacing:8) {
                        CatMark(size:28).foregroundStyle(.teal)
                        Text("Simpaste").font(.title3.bold())
                    }.padding(.leading,8).padding(.vertical,16).contentShape(Rectangle())
                }.buttonStyle(.plain).focusEffectDisabled().accessibilityIdentifier("SimpasteLogo")
                ForEach(categories.indices,id:\.self) { i in
                    Button { tab = i } label:{
                        HStack(spacing:10) {
                            Image(systemName:icons[i]).font(.system(size:12,weight:.semibold))
                                .foregroundStyle(.white).frame(width:24,height:24)
                                .background(colors[i].gradient,in:RoundedRectangle(cornerRadius:7))
                            Text(categories[i]).fontWeight(tab == i ? .semibold : .regular)
                            Spacer()
                        }.padding(.horizontal,9).frame(height:39)
                            .background(tab == i ? Color.accentColor.opacity(0.15) : .clear,in:RoundedRectangle(cornerRadius:11))
                            .contentShape(Rectangle())
                    }.buttonStyle(.plain).accessibilityAddTraits(tab == i ? .isSelected : [])
                }
                Spacer()
                UpdateButton()
            }.padding(12).frame(width:p.value.language == .english ? 192 : 166).background(.thinMaterial)
            Divider()
            VStack(spacing:0) {
                HStack {
                    Text(categories[tab]).font(.title2.bold())
                    Spacer()
                    Button(L("恢复默认设置…")) { p.recording = false; reset = true }
                        .controlSize(.small)
                }.padding(.horizontal,22).frame(height:58)
                Divider()
                Form {
                    switch tab {
                    case 0: general
                    case 1: island
                    case 2: history
                    case 3: privacy
                    case 4: TranslationSettings(p:p)
                    default: SkinSettings(p:p,library:p.skinImage)
                    }
                }.formStyle(.grouped).toggleStyle(.switch).id(tab)
            }
        }.frame(width:700,height:530)
        .environment(\.locale,Locale(identifier:p.value.language.rawValue))
        .id(p.value.language)
        .disabled(showLulu)
        .overlay {
            if showLulu, let image = Self.lulu {
                Button(action:dismissLulu) {
                    ZStack {
                        Rectangle().fill(.ultraThinMaterial).transition(.opacity)
                        Image(nsImage:image).resizable().interpolation(.high).scaledToFit()
                            .frame(height:340)
                            .shadow(color:.black.opacity(0.17),radius:14,y:10)
                            .transition(reduceMotion ? .opacity : .scale(scale:0.18,anchor:.bottom).combined(with:.opacity))
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .keyboardShortcut(.cancelAction)
                .accessibilityLabel(L("水豚噜噜，点击收起"))

            }
        }
        .onChange(of:tab) { _,_ in clicks = LogoClicks() }
        .onReceive(NotificationCenter.default.publisher(for:NSWindow.didResignKeyNotification)) { _ in
            clicks = LogoClicks()
            showLulu = false
        }
        .onChange(of:p.translationPage,initial:true) { _,show in if show { tab = 4; p.translationPage = false } }
        .task { while !Task.isCancelled { trusted = AXIsProcessTrusted(); try? await Task.sleep(for:.seconds(1)) } }
        .alert(L("恢复默认设置？"),isPresented:$reset) {
            Button(L("取消"),role:.cancel) {}
            Button(L("恢复默认设置")) {
                var initial = Options()
                initial.excluded = p.value.excluded
                initial.ignored = p.value.ignored
                initial.keepHistory = p.value.keepHistory
                initial.language = p.value.language
                initial.ocr = p.value.ocr
                p.commit(initial)
            }
        } message: { Text(L("保留收藏、历史保存开关、排除的应用和内容类型。未收藏记录上限恢复为 100 条和 100 MB，会移除超出的旧记录。")) }
        .alert(L("无法识别这个应用"),isPresented:$invalidApp) { Button(L("好")) {} }
    }
    @ViewBuilder var general:some View {
        Section(L("搜索面板")) {
            Picker(L("界面语言"),selection:$p.value.language) {
                ForEach(AppLanguage.allCases,id:\.self) { language in
                    Text(verbatim:language.name).tag(language)
                }
            }
            LabeledContent(L("呼出快捷键")) {
                HStack(spacing:10) {
                    Button {
                        p.keyError = ""
                        p.recording.toggle()
                    } label: {
                        Label(p.recording ? L("按下组合键…") : p.value.shortcut,systemImage:p.recording ? "record.circle" : "keyboard")
                            .frame(minWidth:118).monospacedDigit()
                    }.buttonStyle(.borderedProminent).tint(p.recording ? Color.orange : Color.accentColor)
                    .help(L("点按后，直接按下新的呼出快捷键"))
                    if p.recording {
                        Button(L("取消")) { p.recording = false; p.keyError = "" }
                    } else {
                        Button(L("恢复默认")) {
                            var next = p.value
                            next.letter = "V"; next.modifier = 0
                            p.commit(next)
                        }.help(L("恢复 ⇧⌘V"))
                    }
                }
            }
            .onDisappear { p.recording = false; p.keyError = "" }
            .onReceive(NotificationCenter.default.publisher(for:NSWindow.didResignKeyNotification)) { _ in
                if p.recording { p.recording = false; p.keyError = "" }
            }
            if !p.keyError.isEmpty { Text(p.keyError).foregroundStyle(.orange) }
            else if p.recording { Text(L("按下新的快捷键即可保存，按 Esc 取消。")).foregroundStyle(.secondary) }
            else if p.conflict { Text(L("快捷键已被占用，请重新选择。仍可从菜单栏打开。")).foregroundStyle(.orange) }
            LabeledContent(L("面板显示行数")) {
                Text(L("%@ 行", String(p.value.rows))).monospacedDigit()
                Stepper(L("面板显示行数"),value:$p.value.rows,in:Options.rowRange).labelsHidden()
            }.help(L("可选 6–16 行，下次呼出时生效。屏幕空间不足时自动减少。"))
            Picker(L("外观"),selection:$p.value.theme) {
                Text(L("跟随系统")).tag(0); Text(L("浅色")).tag(1); Text(L("深色")).tag(2)
            }
            Toggle(L("启动时显示搜索面板"),isOn:$p.value.startup)
        }
        Section {
            Toggle(L("按回车或双击时自动粘贴"),isOn:$p.value.autoPaste)
            Toggle(L("默认粘贴为纯文本"),isOn:$p.value.plain)
        } header:{ Text(L("粘贴")) } footer:{
            Text((p.value.autoPaste ? L("自动粘贴需要辅助功能权限。") : L("回车只会复制到剪贴板，按 ⌘V 自行粘贴。")) + L("⌘ 回车可临时切换文本格式。"))
        }
    }
    @ViewBuilder var island:some View {
        Section {
            Toggle(L("复制时显示灵动岛"),isOn:$p.value.notify)
            LabeledContent(L("提示停留时间")) {
                Slider(value:$p.value.duration,in:0.5...5,step:0.5).frame(width:180)
                Text(String(format:L("%.1f 秒"),p.value.duration)).monospacedDigit().frame(width:56)
            }.disabled(!p.value.notify)
            Toggle(L("显示图片和颜色缩略图"),isOn:$p.value.thumbnails).disabled(!p.value.notify)
        }
        Section {
            Toggle(L("神奇效果吸入动画"),isOn:$p.value.fly)
            Picker(L("动画速度"),selection:$p.value.speed) {
                Text(L("舒缓")).tag(0.7); Text(L("标准")).tag(1.0); Text(L("快速")).tag(1.5)
            }.disabled(!p.value.fly)
            Toggle(L("优先从文字选区起飞"),isOn:$p.value.selection).disabled(!p.value.fly)
            Button(L("预览效果"),action:preview)
        } footer:{
            Text(NSWorkspace.shared.accessibilityDisplayShouldReduceMotion ? L("系统已开启减少动态效果，吸入动画将暂停。") : L("选区定位需要辅助功能权限。无法定位时从鼠标旁起飞。"))
        }.disabled(!p.value.notify)
    }
    @ViewBuilder var history:some View {
        Section {
            Toggle(L("退出后保留未收藏记录"),isOn:$p.value.keepHistory)
        } footer:{
            Text(L("开启后，当前和新增记录会保存在本机，未额外加密。关闭会删除未收藏记录的磁盘副本，当前列表保留至退出。"))
        }
        Section {
            Picker(L("未收藏记录上限"),selection:$p.value.limit) {
                ForEach([10,25,50,100,200,500],id:\.self) { Text(L("%@ 条", String($0))).tag($0) }
            }
            CapacityField(value:$p.value.capacityMB)
        } footer:{
            Text(L("按条数和容量保留最近的内容。单条最多 40 MB，超出总容量的单条内容会跳过。收藏不计入上限。"))
        }
        Section {
            Toggle(L("自动识别图中文字"),systemImage:"text.viewfinder",isOn:$p.value.ocr)
        } header:{ Text(L("离线识字")) } footer:{
            Text(L("使用本机 Vision 识别截图、图片及单个本地图片文件。文字可搜索，按 ⌥ 回车只粘贴文字。关闭后清除内存中的识别结果。"))
        }
        Section(L("记录的内容类型")) {
            ForEach(["文本","链接","图片","文件","颜色"],id:\.self) { kind in
                Toggle(L(kind),isOn:Binding(get:{ !p.value.ignored.contains(kind) },set:{ enabled in
                    if enabled { p.value.ignored.remove(kind) } else { p.value.ignored.insert(kind) }
                }))
            }
        }
    }
    @ViewBuilder var privacy:some View {
        Section(L("辅助功能")) {
            LabeledContent(trusted ? L("已授权"):L("未授权")) { Button(L("打开系统设置…"),action:permission) }
        }
        Section {
            ForEach(p.value.excluded.keys.sorted(),id:\.self) { id in
                HStack {
                    Text(p.value.excluded[id] ?? id).help(id)
                    Spacer()
                    Button { p.value.excluded.removeValue(forKey:id) } label:{ Image(systemName:"minus.circle") }.buttonStyle(.borderless).help(L("移除排除项"))
                }
            }
            Button(L("添加应用…"),action:chooseApp)
        } header:{ Text(L("不记录这些应用")) } footer:{
            Text(L("根据检测到复制时的前台应用判断，快速切换窗口或后台复制可能误判。处理敏感内容时，建议在菜单栏暂停记录。"))
        }
    }
    func chooseApp() {
        let panel = NSOpenPanel()
        panel.directoryURL = URL(fileURLWithPath:"/Applications")
        panel.allowedContentTypes = [.applicationBundle]
        panel.allowsMultipleSelection = true
        guard panel.runModal() == .OK else { return }
        for url in panel.urls {
            guard let id = Bundle(url:url)?.bundleIdentifier else { invalidApp = true; continue }
            p.value.excluded[id] = url.deletingPathExtension().lastPathComponent
        }
    }
}

private struct CapacityField: View {
    @Binding var value: Int
    @State private var draft = ""
    @FocusState private var editing: Bool
    private func save() {
        if let n = Int(draft), Options.capacityRange.contains(n) { value = n }
        draft = String(value)
    }
    var body: some View {
        LabeledContent(L("未收藏总容量")) {
            HStack(spacing:8) {
                if editing && !Options.capacityRange.contains(Int(draft) ?? 0) {
                    Text(L("请输入 1–4096")).foregroundStyle(.orange).font(.caption)
                }
                TextField("",text:$draft)
                    .labelsHidden()
                    .accessibilityLabel(L("未收藏总容量（MB）"))
                    .textFieldStyle(.roundedBorder).multilineTextAlignment(.trailing)
                    .monospacedDigit().frame(width:78).focused($editing)
                    .onSubmit { save(); editing = false }
                Text("MB").foregroundStyle(.secondary)
                Menu {
                    ForEach([25,50,100,250,500,1000,2000,4096],id:\.self) { n in
                        Button {
                            draft = String(n)
                            value = n
                            editing = false
                        } label: {
                            if n == value { Label("\(n) MB",systemImage:"checkmark") }
                            else { Text("\(n) MB") }
                        }
                    }
                    Divider()
                    Button(L("自定义…")) { DispatchQueue.main.async { editing = true } }
                } label: {
                    Image(systemName:"chevron.down").font(.system(size:10,weight:.semibold))
                        .frame(width:21,height:21).background(.primary.opacity(0.07),in:Circle())
                }
                .menuStyle(.borderlessButton).menuIndicator(.hidden).fixedSize()
                .accessibilityLabel(L("选择容量")).help(L("选择容量或自定义"))
            }
        }.onAppear { draft = String(value) }
        .onChange(of:value) { _,n in draft = String(n) }
        .onChange(of:editing) { _,focused in if !focused { save() } }
        .onDisappear { if editing { save() } }
        .help(L("输入 1 到 4096 的整数，按回车保存"))
    }
}
