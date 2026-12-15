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
    var shortcut:String { Self.modifiers[modifier]+letter }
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
    var ocr:Bool {
        get { disableOCR != true }
        set { disableOCR = !newValue }
    }
    var ignored = Set<String>()
    var excluded = [String:String]()
}

final class Preferences:ObservableObject {
    let defaults:UserDefaults
    var apply:((Options,Options)->Void)?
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
                keyError = "无法注册 " + candidate.shortcut + "，请换一个组合。原设置已保留。"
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
            keyError = "请搭配 ⌘、⌥ 或 ⌃，也可以单独使用 F1–F20。"
            return
        }
        if mask == cmdKey && ["V","C","X","Q","W",",","A","Z","⇥","空格"].contains(name) {
            keyError = "请避开常用系统或编辑快捷键，试试再加一个修饰键。"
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
    }
}

struct SettingsView:View {
    @ObservedObject var p:Preferences
    let preview:()->Void
    let permission:()->Void
    @State private var tab = CommandLine.arguments.contains("--history-settings") ? 2 : CommandLine.arguments.contains("--setup-paste") ? 3 : 0
    @State private var reset = false
    @State private var trusted = AXIsProcessTrusted()
    @State private var invalidApp = false
    var body:some View {
        VStack(spacing:0) {
            Picker("设置类别",selection:$tab) {
                Label("通用",systemImage:"gearshape").tag(0)
                Label("灵动岛",systemImage:"capsule.fill").tag(1)
                Label("历史记录",systemImage:"clock").tag(2)
                Label("隐私",systemImage:"hand.raised").tag(3)
            }.labelsHidden().pickerStyle(.segmented).frame(width:440).padding(.vertical,14)
            Form {
                switch tab {
                case 0: general
                case 1: island
                case 2: history
                default: privacy
                }
            }.formStyle(.grouped).toggleStyle(.switch)
            Divider()
            HStack {
                HStack(spacing:6) { CatMark(size:17); Text("Simpaste  ·  0.4.3") }.foregroundStyle(.secondary).font(.callout)
                Spacer()
                Button("恢复默认设置…") { p.recording = false; reset = true }
            }.padding(.horizontal,20).frame(height:52)
        }.frame(width:560,height:500)
        .task { while !Task.isCancelled { trusted = AXIsProcessTrusted(); try? await Task.sleep(for:.seconds(1)) } }
        .alert("恢复默认设置？",isPresented:$reset) {
            Button("取消",role:.cancel) {}
            Button("恢复默认设置") {
                var initial = Options()
                initial.excluded = p.value.excluded
                initial.ignored = p.value.ignored
                initial.ocr = p.value.ocr
                p.commit(initial)
            }
        } message: { Text("保留收藏、排除的应用和内容类型。未收藏记录上限恢复为 100 条和 100 MB，下次复制时会移除超出的旧记录。") }
        .alert("无法识别这个应用",isPresented:$invalidApp) { Button("好") {} }
    }
    @ViewBuilder var general:some View {
        Section("搜索面板") {
            LabeledContent("呼出快捷键") {
                HStack(spacing:10) {
                    Button {
                        p.keyError = ""
                        p.recording.toggle()
                    } label: {
                        Label(p.recording ? "按下组合键…" : p.value.shortcut,systemImage:p.recording ? "record.circle" : "keyboard")
                            .frame(minWidth:118).monospacedDigit()
                    }.buttonStyle(.borderedProminent).tint(p.recording ? Color.orange : Color.accentColor)
                    .help("点按后，直接按下新的呼出快捷键")
                    if p.recording {
                        Button("取消") { p.recording = false; p.keyError = "" }
                    } else {
                        Button("恢复默认") {
                            var next = p.value
                            next.letter = "V"; next.modifier = 0
                            p.commit(next)
                        }.help("恢复 ⇧⌘V")
                    }
                }
            }
            .onDisappear { p.recording = false; p.keyError = "" }
            .onReceive(NotificationCenter.default.publisher(for:NSWindow.didResignKeyNotification)) { _ in
                if p.recording { p.recording = false; p.keyError = "" }
            }
            if !p.keyError.isEmpty { Text(p.keyError).foregroundStyle(.orange) }
            else if p.recording { Text("按下新的快捷键即可保存，按 Esc 取消。").foregroundStyle(.secondary) }
            else if p.conflict { Text("快捷键已被占用，请重新选择。仍可从菜单栏打开。").foregroundStyle(.orange) }
            Picker("外观",selection:$p.value.theme) {
                Text("跟随系统").tag(0); Text("浅色").tag(1); Text("深色").tag(2)
            }
            Toggle("启动时显示搜索面板",isOn:$p.value.startup)
        }
        Section {
            Toggle("按回车或双击时自动粘贴",isOn:$p.value.autoPaste)
            Toggle("默认粘贴为纯文本",isOn:$p.value.plain)
        } header:{ Text("粘贴") } footer:{
            Text((p.value.autoPaste ? "自动粘贴需要辅助功能权限。" : "回车只会复制到剪贴板，按 ⌘V 自行粘贴。") + "⌘ 回车可临时切换文本格式。")
        }
    }
    @ViewBuilder var island:some View {
        Section {
            Toggle("复制时显示灵动岛",isOn:$p.value.notify)
            LabeledContent("提示停留时间") {
                Slider(value:$p.value.duration,in:0.5...5,step:0.5).frame(width:180)
                Text(String(format:"%.1f 秒",p.value.duration)).monospacedDigit().frame(width:56)
            }.disabled(!p.value.notify)
            Toggle("显示图片和颜色缩略图",isOn:$p.value.thumbnails).disabled(!p.value.notify)
        }
        Section {
            Toggle("吸入动画",isOn:$p.value.fly)
            Picker("动画速度",selection:$p.value.speed) {
                Text("舒缓").tag(0.7); Text("标准").tag(1.0); Text("快速").tag(1.5)
            }.disabled(!p.value.fly)
            Toggle("优先从文字选区起飞",isOn:$p.value.selection).disabled(!p.value.fly)
            Button("预览效果",action:preview)
        } footer:{
            Text(NSWorkspace.shared.accessibilityDisplayShouldReduceMotion ? "系统已开启减少动态效果，吸入动画将暂停。" : "选区定位需要辅助功能权限。无法定位时从鼠标旁起飞。")
        }.disabled(!p.value.notify)
    }
    @ViewBuilder var history:some View {
        Section {
            Picker("未收藏记录上限",selection:$p.value.limit) {
                ForEach([10,25,50,100,200,500],id:\.self) { Text("\($0) 条").tag($0) }
            }
            CapacityField(value:$p.value.capacityMB)
        } footer:{
            Text("下次记录时按条数和容量保留最近的内容。单条最多 40 MB，超出总容量的单条内容会跳过。收藏不计入上限，退出时仅保留收藏。")
        }
        Section {
            Toggle("自动识别图中文字",systemImage:"text.viewfinder",isOn:$p.value.ocr)
        } header:{ Text("离线识字") } footer:{
            Text("使用本机 Vision 识别截图、图片及单个本地图片文件。文字可搜索，按 ⌥ 回车只粘贴文字。关闭后清除内存中的识别结果。")
        }
        Section("记录的内容类型") {
            ForEach(["文本","链接","图片","文件","颜色"],id:\.self) { kind in
                Toggle(kind,isOn:Binding(get:{ !p.value.ignored.contains(kind) },set:{ enabled in
                    if enabled { p.value.ignored.remove(kind) } else { p.value.ignored.insert(kind) }
                }))
            }
        }
    }
    @ViewBuilder var privacy:some View {
        Section("辅助功能") {
            LabeledContent(trusted ? "已授权":"未授权") { Button("打开系统设置…",action:permission) }
        }
        Section {
            ForEach(p.value.excluded.keys.sorted(),id:\.self) { id in
                HStack {
                    Text(p.value.excluded[id] ?? id).help(id)
                    Spacer()
                    Button { p.value.excluded.removeValue(forKey:id) } label:{ Image(systemName:"minus.circle") }.buttonStyle(.borderless).help("移除排除项")
                }
            }
            Button("添加应用…",action:chooseApp)
        } header:{ Text("不记录这些应用") } footer:{
            Text("根据检测到复制时的前台应用判断，快速切换窗口或后台复制可能误判。处理敏感内容时，建议在菜单栏暂停记录。")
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
        LabeledContent("未收藏总容量") {
            HStack(spacing:8) {
                if editing && !Options.capacityRange.contains(Int(draft) ?? 0) {
                    Text("请输入 1–4096").foregroundStyle(.orange).font(.caption)
                }
                TextField("",text:$draft)
                    .labelsHidden()
                    .accessibilityLabel("未收藏总容量（MB）")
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
                    Button("自定义…") { DispatchQueue.main.async { editing = true } }
                } label: {
                    Image(systemName:"chevron.down").font(.system(size:10,weight:.semibold))
                        .frame(width:21,height:21).background(.primary.opacity(0.07),in:Circle())
                }
                .menuStyle(.borderlessButton).menuIndicator(.hidden).fixedSize()
                .accessibilityLabel("选择容量").help("选择容量或自定义")
            }
        }.onAppear { draft = String(value) }
        .onChange(of:value) { _,n in draft = String(n) }
        .onChange(of:editing) { _,focused in if !focused { save() } }
        .onDisappear { if editing { save() } }
        .help("输入 1 到 4096 的整数，按回车保存")
    }
}
