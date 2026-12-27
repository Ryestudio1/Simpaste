import SwiftUI
import Carbon

final class Popup:NSPanel {
    override var canBecomeKey:Bool { true }
    var dismiss:(()->Void)?
    override func resignKey() { super.resignKey(); dismiss?() }
}

final class App:NSObject, NSApplicationDelegate {
    let history = History()
    let flight = CopyFlight()
    let prefs = Preferences()
    var preferencesWindow:NSWindow?
    var installedHandler = false
    var flyEnabled:Bool { prefs.value.notify && prefs.value.fly }
    @objc func toggleFlight() { prefs.value.fly.toggle() }
    var shortcutID:UInt32 = 0
    func registerShortcut(_ v:Options) -> Bool {
        guard installedHandler, let code = Options.codes[v.letter] else { return false }
        var candidate:EventHotKeyRef?
        let id = EventHotKeyID(signature:0x53494D50,id:shortcutID &+ 1)
        guard RegisterEventHotKey(UInt32(code),UInt32(Options.masks[v.modifier]),id,GetApplicationEventTarget(),0,&candidate) == noErr,
              let candidate else { return false }
        if let hotKey { UnregisterEventHotKey(hotKey) }
        hotKey = candidate
        shortcutID = id.id
        history.shortcut = true
        return true
    }
    func hotKeyPressed() {
        if prefs.recording { prefs.recording = false; prefs.keyError = ""; return }
        toggle()
    }
    func appearance() {
        switch prefs.value.theme {
        case 1: NSApp.appearance = NSAppearance(named:.aqua)
        case 2: NSApp.appearance = NSAppearance(named:.darkAqua)
        default: NSApp.appearance = nil
        }
    }
    @objc func openPreferences() {
        close(true)
        if preferencesWindow == nil {
            let w = NSWindow(contentRect:NSRect(x:0,y:0,width:700,height:530),styleMask:[.titled,.closable,.miniaturizable],backing:.buffered,defer:false)
            w.title = L("Simpaste 设置")
            w.isReleasedWhenClosed = false
            w.contentView = NSHostingView(rootView:SettingsView(p:prefs,preview:{ [weak self] in self?.demoFlight() },permission:{ [weak self] in self?.settings() }))
            w.center()
            preferencesWindow = w
        }
        NSApp.activate(ignoringOtherApps:true)
        preferencesWindow?.makeKeyAndOrderFront(nil)
    }
    @objc func demoFlight() {
        DispatchQueue.main.asyncAfter(deadline:.now()+0.25) { [self] in
            let s = screen
            copied(Clip(text:"#34CABA"),from:CGPoint(x:s.frame.minX+s.frame.width*0.24,y:s.frame.minY+s.frame.height*0.32),demo:true)
        }
    }
    let board = NSPasteboard.general
    var count = 0
    let panel = Popup(contentRect:.zero,styleMask:[.borderless,.nonactivatingPanel],backing:.buffered,defer:false)
    let island = NSPanel(contentRect:.zero,styleMask:[.borderless,.nonactivatingPanel],backing:.buffered,defer:false)
    var timer:Timer?
    var hideTimer:Timer?
    var hotKey:EventHotKeyRef?
    var status:NSStatusItem!
    var monitor:Any?
    var animation = 0
    var target:pid_t?
    var screen:NSScreen { NSScreen.screens.first{$0.frame.contains(NSEvent.mouseLocation)} ?? NSScreen.main! }
    func applicationDidFinishLaunching(_ notification:Notification) {
        for w in [panel,island] {
            w.isOpaque = false; w.backgroundColor = .clear; w.hidesOnDeactivate = false
            w.collectionBehavior = [.canJoinAllSpaces,.fullScreenAuxiliary,.transient,.ignoresCycle]
            w.animationBehavior = .none
        }
        panel.level = .floating
        island.level = .popUpMenu
        panel.dismiss = { [weak self] in self?.close() }
        count = board.changeCount
        status = NSStatusBar.system.statusItem(withLength:NSStatusItem.squareLength)
        status.button?.image = CatMark.image
        status.button?.setAccessibilityLabel("Simpaste")
        status.button?.toolTip = "Simpaste"
        var event = EventTypeSpec(eventClass:OSType(kEventClassKeyboard),eventKind:UInt32(kEventHotKeyPressed))
        let installed = InstallEventHandler(GetApplicationEventTarget(), { _,_,ptr in
            if let ptr { Unmanaged<App>.fromOpaque(ptr).takeUnretainedValue().hotKeyPressed() }
            return noErr
        },1,&event,Unmanaged.passUnretained(self).toOpaque(),nil)
        installedHandler = installed == noErr
        prefs.register = { [weak self] in self?.registerShortcut($0) ?? false }
        history.shortcut = registerShortcut(prefs.value)
        prefs.conflict = !history.shortcut
        appearance()
        history.configureStorage(prefs.value,startup:true)
        history.configureOCR(prefs.value.ocr)
        prefs.apply = { [weak self] old,new in
            guard let self else { return }
            if old.shortcut != new.shortcut { self.history.notice = "" }
            if old.keepHistory != new.keepHistory || old.limit != new.limit || old.capacityMB != new.capacityMB {
                self.history.configureStorage(new)
            }
            if old.bilingual != new.bilingual { self.history.resetTranslations() }
            if old.ocr != new.ocr { self.history.configureOCR(new.ocr) }
            if old.language != new.language { self.preferencesWindow?.title = L("Simpaste 设置") }
            if old.theme != new.theme { self.appearance() }
            self.flight.cancel()
            self.hideTimer?.invalidate()
            self.island.orderOut(nil)
            self.menu()
        }
        menu()
        monitor = NSEvent.addLocalMonitorForEvents(matching:.keyDown) { [weak self] e in
            guard let self else { return e }
            if self.prefs.recording, self.preferencesWindow?.isKeyWindow == true {
                if !e.isARepeat { self.prefs.capture(Int(e.keyCode),e.modifierFlags) }
                return nil
            }
            guard self.panel.isKeyWindow else { return e }
            if let client = self.panel.firstResponder as? NSTextView, client.hasMarkedText() { return e }
            let h = self.history
            let cmd = e.modifierFlags.contains(.command)
            switch Int(e.keyCode) {
            case kVK_ANSI_Comma where cmd: self.openPreferences()
            case kVK_Escape: if h.expanded { h.expanded = false } else { self.close() }
            case kVK_DownArrow: h.index = max(0,min(h.index+1,h.results.count-1))
            case kVK_UpArrow: h.index = max(0,h.index-1)
            case kVK_Space where h.query.isEmpty: h.expanded.toggle()
            case kVK_Return,kVK_ANSI_KeypadEnter:
                if let c = h.current {
                    if e.modifierFlags.contains(.option) && c.supportsOCR {
                        if let text = h.textClip(c) { self.paste(text,false) }
                        else { NSSound.beep() }
                    } else if e.modifierFlags.contains(.option) && self.prefs.value.bilingual && Direction.detect(c) != nil {
                        if let text = h.translatedClip(c) { self.paste(text,false) }
                        else if case .missing = h.translations[c.id] { self.prefs.translationPage = true; self.openPreferences() }
                        else { h.translate(c,retry:true); NSSound.beep() }
                    } else { self.paste(c,cmd) }
                }
            case kVK_ANSI_D where cmd: if let c = h.current { h.change(c) }
            case kVK_Delete where cmd && h.query.isEmpty: if let c = h.current { h.change(c,delete:true) }
            default: return e
            }
            return nil
        }
        timer = Timer.scheduledTimer(withTimeInterval:0.12,repeats:true){ [weak self] _ in self?.poll() }
        if CommandLine.arguments.contains("--setup-paste") {
            prefs.value.autoPaste = true
            openPreferences()
            if !AXIsProcessTrusted() { settings() }
        } else if CommandLine.arguments.contains("--translation-settings") { prefs.translationPage = true; openPreferences()
        } else if CommandLine.arguments.contains("--skin-settings") || CommandLine.arguments.contains("--history-settings") || CommandLine.arguments.contains("--settings") { openPreferences() } else if prefs.value.startup { show() }
    }
    func applicationShouldHandleReopen(_ sender:NSApplication,hasVisibleWindows flag:Bool)->Bool { show(); return true }
    func menu() {
        let m = NSMenu()
        func add(_ title:String,_ action:Selector) { m.addItem(withTitle:title,action:action,keyEquivalent:"").target = self }
        add(history.shortcut ? L("打开 Simpaste    %@", String(prefs.value.shortcut)):L("打开 Simpaste（快捷键被占用）"),#selector(show))
        m.items.last?.image = CatMark.image
        add(L("我的收藏"),#selector(favorites))
        m.addItem(.separator())
        add(history.paused ? L("继续记录"):L("暂停记录"),#selector(pause))
        if prefs.value.notify { add(flyEnabled ? L("关闭吸入动画"):L("开启吸入动画"),#selector(toggleFlight)) }
        if flyEnabled { add(L("预览吸入动画"),#selector(demoFlight)) }
        add(L("清空未收藏记录"),#selector(clear))
        add(L("设置…"),#selector(openPreferences))
        m.items.last?.keyEquivalent = ","
        m.addItem(.separator())
        add(L("退出 Simpaste"),#selector(quit))
        status.menu = m
    }
    func applicationWillTerminate(_ notification:Notification) { history.store.flush() }
    @objc func quit(){ NSApp.terminate(nil) }
    @objc func settings(){
        close(true)
        let options = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String:true] as CFDictionary
        _ = AXIsProcessTrustedWithOptions(options)
        NSWorkspace.shared.open(URL(string:"x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility")!)
    }
    @objc func favorites(){ show(); history.stars = true }
    @objc func clear(){ history.clearRecents() }
    @objc func pause(){ history.paused.toggle(); count = board.changeCount; menu() }
    func poll(){
        let n = board.changeCount
        guard count != n else { return }
        count = n
        guard !history.paused else { return }
        let v = prefs.value
        if let id = NSWorkspace.shared.frontmostApplication?.bundleIdentifier, v.excluded[id] != nil { return }
        guard v.ignored.count < 5 else { return }
        guard board.accessBehavior != .alwaysDeny else { history.notice = L("请在系统设置中允许读取剪贴板"); return }
        let mouse = NSEvent.mouseLocation
        guard let c = Clip.read(board), board.changeCount == n, c.cost <= 40_000_000 else { return }
        guard !v.ignored.contains(c.kind) else { return }
        guard c.cost <= v.capacityBytes else {
            if v.notify { flight.cancel(); toast(L("超出容量，未记录"),warning:true) }
            return
        }
        history.add(c,limit:v.limit,capacity:v.capacityBytes)
        if v.bilingual, let latest = history.items.first { history.translate(latest,retry:true) }
        guard v.notify else { return }
        let useSelection = v.selection && flyEnabled && !NSWorkspace.shared.accessibilityDisplayShouldReduceMotion && c.files.isEmpty && c.data == nil
        let origin = useSelection ? CopyOrigin.selection() ?? mouse : mouse
        copied(c,from:origin)
    }
    func copied(_ clip:Clip,from point:CGPoint,demo:Bool = false) {
        guard prefs.value.notify else { return }
        let display = NSScreen.screens.first { $0.frame.contains(point) }
        let s = display ?? screen
        let present = { [weak self] in
            self?.toast(demo ? L("动画预览") : L("已复制") + L(clip.kind),clip:clip,on:s)
            return ()
        }
        flight.cancel()
        if flyEnabled && !NSWorkspace.shared.accessibilityDisplayShouldReduceMotion {
            hideTimer?.invalidate()
            island.orderOut(nil)
            flight.fly(prefs.value.thumbnails ? clip : Clip(),speed:prefs.value.speed,from:display == nil ? NSEvent.mouseLocation : point,on:s,arrive:present)
        } else { present() }
    }
    func toast(_ text:String,clip:Clip? = nil,on display:NSScreen? = nil,warning:Bool = false) {
        hideTimer?.invalidate()
        let s = display ?? screen
        let cutout = Cutout(s)
        let gap = cutout.gap
        let font = NSFont.systemFont(ofSize:12,weight:.medium)
        let wing = ceil((text as NSString).size(withAttributes:[.font:font]).width) + 20
        let height = max(35,s.safeAreaInsets.top + 5)
        let width = gap + wing + (gap > 0 ? wing : 48)
        let rect = NSRect(x:cutout.center-width/2,y:s.frame.maxY-height,width:width,height:height)
        island.contentView = NSHostingView(rootView:Island(text:text,warning:warning,gap:gap,wing:wing,clip:prefs.value.thumbnails ? clip : nil){ [weak self] in self?.show() })
        island.setFrame(rect,display:true)
        island.alphaValue = 0
        island.orderFrontRegardless()
        NSAnimationContext.runAnimationGroup { ctx in
            ctx.duration = 0.14
            island.animator().alphaValue = 1
        }
        hideTimer = Timer.scheduledTimer(withTimeInterval:prefs.value.duration,repeats:false){ [weak self] _ in guard let self else { return }
            NSAnimationContext.runAnimationGroup { ctx in
                ctx.duration = 0.16
                self.island.animator().alphaValue = 0
            } completionHandler: {
                if self.island.alphaValue == 0 { self.island.orderOut(nil); self.island.contentView = nil }
            } }
    }
    func toggle(){ if panel.isVisible { close() } else { show() } }
    @objc func show(){
        flight.cancel()
        hideTimer?.invalidate()
        island.orderOut(nil)
        island.contentView = nil
        animation += 1
        target = NSWorkspace.shared.frontmostApplication?.processIdentifier
        history.query = ""; history.stars = false
        history.notice = !history.shortcut ? L("快捷键被占用，请从菜单栏打开") : board.accessBehavior == .alwaysDeny ? L("请在系统设置中允许读取剪贴板") : ""
        let s = screen.visibleFrame
        let listHeight = Palette.height(rows:prefs.value.rows,available:s.height)
        let height = Palette.chrome + listHeight
        let frame = NSRect(x:s.midX-368,y:s.midY-height/2,width:736,height:height)
        panel.contentView = NSHostingView(rootView:Palette(h:history,p:prefs,listHeight:listHeight,settings:{ [weak self] in self?.openPreferences() },permission:{ [weak self] in self?.settings() },paste:{ [weak self] in self?.paste($0,$1) }))
        let reduce = NSWorkspace.shared.accessibilityDisplayShouldReduceMotion
        panel.setFrame(reduce ? frame:frame.offsetBy(dx:0,dy:s.height/2-45),display:true)
        panel.alphaValue = reduce ? 1:0
        panel.makeKeyAndOrderFront(nil)
        if !reduce {
            NSAnimationContext.runAnimationGroup { ctx in
                ctx.duration = 0.22; ctx.timingFunction = CAMediaTimingFunction(name:.easeOut)
                panel.animator().setFrame(frame,display:true); panel.animator().alphaValue = 1
            }
        }
    }
    func close(_ immediately:Bool = false){
        guard panel.isVisible else { return }
        animation += 1
        let token = animation
        if immediately || !panel.isKeyWindow || NSWorkspace.shared.accessibilityDisplayShouldReduceMotion {
            panel.orderOut(nil); return
        }
        NSAnimationContext.runAnimationGroup { ctx in
            ctx.duration = 0.16
            panel.animator().alphaValue = 0
            panel.animator().setFrameOrigin(NSPoint(x:panel.frame.minX,y:screen.visibleFrame.maxY-250))
        } completionHandler:{ [weak self] in
            guard let self, self.animation == token else { return }
            self.panel.orderOut(nil)
        }
    }
    func paste(_ c:Clip,_ plain:Bool) {
        guard panel.isVisible else { return }
        flight.cancel()
        let ok = c.write(board,plainOnly:plain != (prefs.value.plain && c.files.isEmpty))
        count = board.changeCount
        let n = count, pid = target
        close(true)
        guard ok else { toast(L("写入失败"),warning:true); return }
        guard prefs.value.autoPaste else { toast(L("已复制，请按 ⌘V")); return }
        guard AXIsProcessTrusted() else {
            toast(L("需授权，暂按 ⌘V"),warning:true)
            if !UserDefaults.standard.bool(forKey:"pastePromptShown") {
                UserDefaults.standard.set(true,forKey:"pastePromptShown")
                settings()
            }
            return
        }
        guard let pid, pid != getpid() else { toast(L("已复制，请按 ⌘V")); return }
        deliver(pid:pid,change:n,token:animation,retries:6)
    }
    func deliver(pid:pid_t,change:Int,token:Int,retries:Int) {
        DispatchQueue.main.asyncAfter(deadline:.now()+0.055) { [weak self] in
            guard let self, self.animation == token, self.board.changeCount == change,
                  !self.panel.isVisible, self.prefs.value.autoPaste else { return }
            let active = NSWorkspace.shared.frontmostApplication?.processIdentifier
            if retries > 0 && (active == nil || active == getpid()) {
                self.deliver(pid:pid,change:change,token:token,retries:retries-1)
                return
            }
            guard active == pid, AXIsProcessTrusted(),
                  let down = CGEvent(keyboardEventSource:nil,virtualKey:CGKeyCode(kVK_ANSI_V),keyDown:true),
                  let up = CGEvent(keyboardEventSource:nil,virtualKey:CGKeyCode(kVK_ANSI_V),keyDown:false)
            else { self.toast(L("已复制，请按 ⌘V")); return }
            down.flags = .maskCommand; up.flags = .maskCommand
            down.postToPid(pid); up.postToPid(pid)
        }
    }
}
let application = NSApplication.shared
let delegate = App()
application.delegate = delegate
application.setActivationPolicy(.accessory)
application.run()
