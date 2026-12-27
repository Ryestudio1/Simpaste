import SwiftUI

struct Thumbnail:View {
    let c:Clip
    var large = false
    @State private var image:NSImage?
    var body:some View {
        Group {
            if let hex = c.hex {
                Color(red:Double(hex>>16)/255,green:Double((hex>>8)&255)/255,blue:Double(hex&255)/255)
            } else if let image { Image(nsImage:image).resizable().scaledToFit() }
            else { Image(systemName:c.symbol).font(.system(size:large ? 52:17)).foregroundStyle(.secondary) }
        }.task(id:c.id) { image = c.preview(large ? 1500:80) }
    }
}

struct Palette: View {
    @ObservedObject var h:History
    @ObservedObject var p:Preferences
    let listHeight:CGFloat
    static let rowHeight:CGFloat = 32
    static let chrome:CGFloat = 116
    static func height(rows:Int, available:CGFloat) -> CGFloat {
        let room = floor((available - chrome - 40 - 16) / rowHeight)
        return 40 + rowHeight * min(CGFloat(rows),max(1,room))
    }
    let settings:()->Void
    let permission:()->Void
    let paste: (Clip,Bool)->Void
    @FocusState var focus:Bool
    var body: some View {
        VStack(spacing:0) {
            HStack(spacing:15) {
                Image(systemName:"magnifyingglass").font(.system(size:26,weight:.light))
                TextField(L("搜索剪贴板"),text:$h.query).font(.system(size:24)).textFieldStyle(.plain).focused($focus)
                Button { h.stars.toggle(); focus = true } label:{
                    Image(systemName:h.stars ? "star.fill":"star").foregroundStyle(h.stars ? Color.yellow:Color.secondary).font(.title3)
                }.help(L("只看收藏"))
                Button(action:settings) { Image(systemName:"gearshape").font(.title3).foregroundStyle(.secondary) }.help(L("设置 ⌘,"))
                if h.shortcut { Text(p.value.shortcut).font(.callout).foregroundStyle(.secondary).padding(6).background(.primary.opacity(0.07),in:RoundedRectangle(cornerRadius:7)) }
            }.padding(.leading,p.value.skin.choice == .lulu ? 78 : (p.value.skin.choice.resolved.festive ? 42 : 24)).padding(.trailing,p.value.skin.choice == .lulu ? 29 : (p.value.skin.choice.resolved.festive ? 42 : 24)).frame(height:72)
            Divider()
            if let c = h.current {
                HStack(spacing:0) {
                    if !h.expanded {
                        VStack(alignment:.leading,spacing:4) {
                            Text(h.stars ? L("我的收藏") : h.query.isEmpty ? L("最近复制"):L("搜索结果")).font(.callout).frame(height:20).foregroundStyle(.secondary).padding(.leading,10)
                            ScrollViewReader { proxy in
                                ScrollView {
                                    LazyVStack(spacing:1) {
                                        ForEach(Array(h.results.enumerated()),id:\.element.id) { i,item in
                                            HStack(spacing:10) {
                                                Thumbnail(c:item).frame(width:23,height:23).clipShape(RoundedRectangle(cornerRadius:6))
                                                Text(item.title).lineLimit(1).truncationMode(.tail)
                                                Spacer(minLength:0)
                                                if item.favorite { Image(systemName:"star.fill").font(.caption) }
                                                Text(item.date,format:.dateTime.hour().minute()).font(.caption).opacity(0.72)
                                            }.padding(.horizontal,10).frame(height:Self.rowHeight - 1).contentShape(Rectangle())
                                            .background(i == h.index ? p.value.skin.choice.selectionColor : .clear,in:RoundedRectangle(cornerRadius:8))
                                            .foregroundStyle(i == h.index ? Color.white : .primary)
                                            .onTapGesture(count:2) { paste(item,false) }
                                            .simultaneousGesture(TapGesture().onEnded { h.index = i; focus = true })
                                            .contextMenu {
                                                Button(p.value.autoPaste ? L("粘贴"):L("复制")){ paste(item,false) }
                                                if let text = h.textClip(item) {
                                                    Button(p.value.autoPaste ? L("只粘贴图中文字"):L("只复制图中文字")) { paste(text,false) }
                                                }
                                                Button(item.favorite ? L("取消收藏"):L("收藏")){ h.change(item) }
                                                Button(L("删除记录"),role:.destructive){ h.change(item,delete:true) }
                                            }.id(item.id)
                                        }
                                    }
                                }.onChange(of:c.id) { _,id in proxy.scrollTo(id) }
                            }
                        }.padding(.vertical,8).padding(.horizontal,10).frame(width:353)
                        Divider()
                    }
                    VStack(alignment:.leading,spacing:12) {
                        if c.data != nil || c.hex != nil {
                            Thumbnail(c:c,large:true).frame(maxWidth:.infinity,maxHeight:.infinity).clipShape(RoundedRectangle(cornerRadius:14))
                        } else {
                            ScrollView {
                                Text(c.plain).font(.system(size:h.expanded ? 18:16)).lineSpacing(5).frame(maxWidth:.infinity,alignment:.topLeading)
                            }.id(c.id)
                        }
                        if p.value.bilingual, let direction = Direction.detect(c) {
                            TranslationPreview(history:h,clip:c,direction:direction,autoPaste:p.value.autoPaste,settings:{
                                p.translationPage = true
                                settings()
                            },paste:{ paste($0,false) }).id(c.id)
                        }
                        if h.ocrEnabled && c.supportsOCR {
                            OCRControls(result:h.recognized[c.id],autoPaste:p.value.autoPaste) {
                                if let text = h.textClip(c) { paste(text,false) }
                            }.id(c.id)
                        }
                        HStack {
                            Label(c.hex == nil ? L(c.kind):c.text,systemImage:c.symbol)
                            Text(c.data != nil ? ByteCountFormatter.string(fromByteCount:Int64(c.cost),countStyle:.file) : (c.plain.count == 1 ? L("1 字符") : L("%@ 字符", String(c.plain.count)))).foregroundStyle(.secondary)
                            Spacer()
                            Button { h.change(c) } label:{ Image(systemName:c.favorite ? "star.fill":"star").font(.title3).foregroundStyle(c.favorite ? Color.yellow : .primary) }.help(L("收藏 ⌘D"))
                        }
                    }.padding(20).frame(maxWidth:.infinity,maxHeight:.infinity)
                }.frame(height:listHeight)
            } else if h.ocrEnabled && h.ocrBusy && !h.query.isEmpty {
                VStack(spacing:12) {
                    ProgressView().controlSize(.small)
                    Text(L("正在识别图中文字…")).font(.headline)
                    Text(L("首次使用可能需要一些时间，识别后会自动更新搜索结果。")).foregroundStyle(.secondary)
                }.frame(height:listHeight)
            } else {
                VStack(spacing:12) {
                    if h.paused {
                        Image(systemName:"pause.circle").font(.system(size:42))
                    } else {
                        CatMark(size:52)
                    }
                    Text(h.paused ? L("记录已暂停"):h.stars ? L("没有匹配的收藏"):h.query.isEmpty ? L("复制后，内容会出现在这里"):L("没有匹配的记录"))
                        .font(.title3.weight(.semibold))
                    Text(h.notice.isEmpty ? L("⌘C 复制  ·  %@ 呼出  ·  ⌘D 收藏", String(p.value.shortcut)) : h.notice)
                }.foregroundStyle(.secondary).frame(height:listHeight)
            }
            Divider()
            HStack(spacing:16) {
                HStack(spacing:6) { CatMark(size:17); Text("Simpaste").fontWeight(.medium) }
                Spacer()
                if !h.storageError.isEmpty { Text(L(h.storageError)).foregroundStyle(.orange) }
                else if !h.notice.isEmpty { Text(h.notice) }
                else if p.value.autoPaste && !AXIsProcessTrusted() {
                    Button(L("允许回车粘贴…"),action:permission).foregroundStyle(Color.accentColor)
                    Text(L("↩  仅复制"))
                }
                else if h.paused { Text(L("已暂停")) }
                else { Text(L("↑ ↓  选择")); Text(h.expanded ? L("Esc  收起"):h.query.isEmpty ? L("空格  预览"):p.value.autoPaste ? L("双击  粘贴"):L("双击  复制")); Text(p.value.autoPaste ? L("↩  粘贴"):L("↩  复制")) }
            }.foregroundStyle(.secondary).padding(.leading,22).padding(.trailing,p.value.skin.choice == .plain ? 22 : (p.value.skin.choice == .lulu ? 46 : 40)).frame(height:42)
        }.buttonStyle(.plain).frame(width:736).glassEffect(.regular,in:RoundedRectangle(cornerRadius:30))
        .overlay { SkinFrame(style:p.value.skin,image:p.skinImage.image) }
        .environment(\.locale,Locale(identifier:p.value.language.rawValue))
        .onAppear { focus = true }
    }
}
struct Island:View {
    let text:String
    let warning:Bool
    let gap:CGFloat
    let wing:CGFloat
    let clip:Clip?
    let action:()->Void
    var body:some View {
        HStack(spacing:0) {
            Group {
                if let clip, clip.data != nil || clip.hex != nil {
                    Thumbnail(c:clip).frame(width:30,height:24).clipShape(RoundedRectangle(cornerRadius:5))
                } else {
                    if warning {
                        Image(systemName:"exclamationmark.circle").foregroundStyle(.orange)
                    } else {
                        CatMark(size:20).foregroundStyle(.mint)
                    }
                }
            }.frame(width:gap > 0 ? wing : 48)
            Spacer().frame(width:gap)
            Text(text).font(.system(size:12,weight:.medium)).lineLimit(1).padding(.trailing,14).frame(width:wing,alignment:.leading).clipped()
        }.foregroundStyle(.white).frame(maxWidth:.infinity,maxHeight:.infinity).background(.black,in:UnevenRoundedRectangle(bottomLeadingRadius:17,bottomTrailingRadius:17)).onTapGesture(perform:action)
    }
}

private struct OCRControls:View {
    let result:Recognition?
    let autoPaste:Bool
    let action:()->Void
    @State private var expanded = false
    var body:some View {
        switch result {
        case .recognized(let text):
            VStack(alignment:.leading,spacing:7) {
                if expanded {
                    ScrollView { Text(text).textSelection(.enabled).frame(maxWidth:.infinity,alignment:.leading) }
                        .frame(height:78)
                }
                HStack {
                    Button { expanded.toggle() } label:{
                        Label(expanded ? L("收起文字"):L("查看文字"),systemImage:"text.viewfinder")
                    }
                    Spacer()
                    Button(action:action) {
                        Text(autoPaste ? L("只粘贴文字"):L("只复制文字"))
                        Text("⌥↩").opacity(0.8)
                    }.buttonStyle(.borderedProminent)
                }
            }
        case .empty: Label(L("未识别到文字"),systemImage:"text.viewfinder").foregroundStyle(.secondary)
        case .failed: Label(L("无法读取或识别此图片"),systemImage:"exclamationmark.circle").foregroundStyle(.secondary)
        case nil: HStack { ProgressView().controlSize(.small); Text(L("正在离线识别…")).foregroundStyle(.secondary) }
        }
    }
}
