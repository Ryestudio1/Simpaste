import SwiftUI
import ImageIO
import UniformTypeIdentifiers

enum FrameSkin:String,CaseIterable,Codable {
    case plain, automatic, spring, summer, autumn, winter, lunarNewYear, christmas, lulu, custom
    var name:String {
        switch self {
        case .plain: return L("原版")
        case .automatic: return L("随季节")
        case .spring: return L("春樱")
        case .summer: return L("夏浪")
        case .autumn: return L("秋枫")
        case .winter: return L("冬雪")
        case .lunarNewYear: return L("春节")
        case .christmas: return L("圣诞节")
        case .lulu: return L("噜噜")
        case .custom: return L("自定义")
        }
    }
    static func season(_ month:Int) -> Self {
        switch month {
        case 3...5: return .spring
        case 6...8: return .summer
        case 9...11: return .autumn
        default: return .winter
        }
    }
    static func automaticChoice(on date:Date,zone:TimeZone = .current) -> Self {
        var calendar = Calendar(identifier:.gregorian)
        calendar.timeZone = zone
        let month = calendar.component(.month,from:date)
        if month == 12 && (20...26).contains(calendar.component(.day,from:date)) { return .christmas }
        var lunar = Calendar(identifier:.chinese)
        lunar.timeZone = zone
        let day = lunar.dateComponents([.month,.day,.isLeapMonth],from:date)
        if day.month == 1, day.isLeapMonth != true, (day.day ?? 99) <= 7 { return .lunarNewYear }
        if let tomorrow = calendar.date(byAdding:.day,value:1,to:date),
           lunar.component(.month,from:tomorrow) == 1, lunar.component(.day,from:tomorrow) == 1,
           lunar.dateComponents([.isLeapMonth],from:tomorrow).isLeapMonth != true { return .lunarNewYear }
        return season(month)
    }
    var resolved:Self {
        self == .automatic ? Self.automaticChoice(on:Date()) : self
    }
    var tint:Color {
        switch resolved {
        case .spring: return Color(red:0.95,green:0.38,blue:0.56)
        case .summer: return Color(red:0.02,green:0.68,blue:0.72)
        case .autumn: return Color(red:0.91,green:0.39,blue:0.1)
        case .winter: return Color(red:0.29,green:0.60,blue:0.98)
        case .lunarNewYear: return Color(red:0.78,green:0.12,blue:0.16)
        case .christmas: return Color(red:0.04,green:0.43,blue:0.28)
        case .lulu: return Color(red:0.76,green:0.36,blue:0.08)
        default: return .accentColor
        }
    }
    var festive:Bool { self == .christmas || self == .lunarNewYear }
    var selectionColor:Color {
        let skin = resolved
        return skin.festive || skin == .lulu ? skin.tint : .accentColor
    }
    var symbol:String {
        switch self {
        case .plain: return "rectangle"
        case .automatic: return "calendar"
        case .spring: return "camera.macro"
        case .summer: return "water.waves"
        case .autumn: return "leaf.fill"
        case .winter: return "snowflake"
        case .lunarNewYear: return "fireworks"
        case .christmas: return "tree.fill"
        case .lulu: return "sun.max.fill"
        case .custom: return "photo"
        }
    }
}

struct SkinStyle:Codable,Equatable {
    var choice:FrameSkin = .automatic
    var strength = 0.8
    var stretch = false
    var width = 14.0
}

// Keep the imported image outside preferences and strip source metadata.
final class SkinImage:ObservableObject {
    let url:URL
    @Published private(set) var image:NSImage?
    init(url:URL = URL.applicationSupportDirectory.appending(path:"Simpaste/Skins/Custom.png")) {
        self.url = url
        if let data = try? Data(contentsOf:url) { image = NSImage(data:data) }
    }
    static func decode(_ source:URL) throws -> Data {
        guard let src = CGImageSourceCreateWithURL(source as CFURL,nil),
              let type = CGImageSourceGetType(src) as String?,
              [UTType.png.identifier, UTType.jpeg.identifier, UTType.heic.identifier, UTType.heif.identifier].contains(type),
              let cg = CGImageSourceCreateThumbnailAtIndex(src,0,[
                kCGImageSourceCreateThumbnailFromImageAlways:true,
                kCGImageSourceCreateThumbnailWithTransform:true,
                kCGImageSourceThumbnailMaxPixelSize:2048
              ] as CFDictionary),
              let data = NSBitmapImageRep(cgImage:cg).representation(using:.png,properties:[:])
        else { throw CocoaError(.fileReadCorruptFile) }
        return data
    }
    func save(_ data:Data) throws {
        guard let next = NSImage(data:data) else { throw CocoaError(.fileReadCorruptFile) }
        try FileManager.default.createDirectory(at:url.deletingLastPathComponent(),withIntermediateDirectories:true,attributes:[.posixPermissions:0o700])
        try data.write(to:url,options:.atomic)
        image = next
    }
    func remove() throws {
        if FileManager.default.fileExists(atPath:url.path) { try FileManager.default.removeItem(at:url) }
        image = nil
    }
}

struct SkinFrame:View {
    let style:SkinStyle
    let image:NSImage?
    var radius:CGFloat = 30
    var body:some View {
        let skin = style.choice.resolved
        let shape = RoundedRectangle(cornerRadius:radius,style:.continuous)
        ZStack {
            if skin == .custom, let image {
                GeometryReader { geo in
                    let w = geo.size.width, h = geo.size.height
                    let depth = CGFloat(style.width)
                    let cornerRadius = min(depth*2.6,44)
                    Group {
                        if style.stretch {
                            // Preserve top and bottom artwork as the visible row count changes.
                            let cap = min(h/2, w * 48 / 736)
                            let fullHeight = w * 444 / 736
                            VStack(spacing:0) {
                                Image(nsImage:image).resizable().frame(width:w,height:fullHeight)
                                    .frame(height:cap,alignment:.top).clipped()
                                Image(nsImage:image).resizable()
                                    .frame(width:w,height:max(0,h-2*cap)*444/348)
                                    .frame(height:max(0,h-2*cap)).clipped()
                                Image(nsImage:image).resizable().frame(width:w,height:fullHeight)
                                    .frame(height:cap,alignment:.bottom).clipped()
                            }
                        }
                        else { Image(nsImage:image).resizable().scaledToFill() }
                    }
                    .frame(width:w,height:h).clipped()
                    .mask {
                        ZStack {
                            ForEach([false,true],id:\.self) { flip in
                                VStack(spacing:0) {
                                    LinearGradient(colors:[.black,.black.opacity(0.85),.clear],startPoint:.top,endPoint:.bottom).frame(height:flip ? min(depth,16) : depth)
                                    Spacer(minLength:0)
                                }.scaleEffect(y:flip ? -1:1)
                                HStack(spacing:0) {
                                    LinearGradient(colors:[.black,.clear],startPoint:.leading,endPoint:.trailing).frame(width:min(depth,12))
                                    Spacer(minLength:0)
                                }.scaleEffect(x:flip ? -1:1)
                            }
                            ForEach(0..<4) { index in
                                let corner = [UnitPoint.topLeading,.topTrailing,.bottomLeading,.bottomTrailing][index]
                                RadialGradient(colors:[.black,.clear],center:corner,startRadius:0,endRadius:cornerRadius)
                            }
                        }
                    }
                }
            } else if skin.festive {
                HolidayBorder(skin:skin)
                shape.strokeBorder(LinearGradient(colors:[skin.tint,.orange,skin.tint],startPoint:.topLeading,endPoint:.bottomTrailing),lineWidth:1)
            } else if skin == .lulu {
                LuluBorder()
                shape.strokeBorder(LinearGradient(colors:[.orange,.yellow,.orange,.brown],startPoint:.topLeading,endPoint:.bottomTrailing),lineWidth:1)
            } else if skin != .plain && skin != .custom {
                SeasonalArt(skin:skin)
                shape.strokeBorder(skin.tint.opacity(0.55),lineWidth:1)
            }
        }
        .clipShape(shape).opacity(style.strength)
        .allowsHitTesting(false).accessibilityHidden(true)
    }
}

struct SeasonalArt:View {
    let skin:FrameSkin
    var body:some View {
        Canvas { ctx,size in
            let w = size.width, h = size.height
            let tint = skin.tint
            let alt:Color = skin == .autumn ? .orange : skin == .spring ? .pink : .cyan
            let box = Path(CGRect(origin:.zero,size:size))
            for corner in [CGPoint(x:w-12,y:6),CGPoint(x:10,y:h-6)] {
                ctx.fill(box,with:.radialGradient(Gradient(colors:[tint.opacity(0.32),.clear]),center:corner,startRadius:0,endRadius:85))
            }
            // The ridge follows the top edge. All positions use points, independent of row count.
            for layer in 0...1 {
                var path = Path()
                path.move(to:.zero)
                for x in stride(from:CGFloat(0),through:w+2,by:2) {
                    let u = x + CGFloat(layer)*31
                    var y = 5 + 2*sin(u/32) + 1.3*sin(u/13)
                    if skin == .winter { y += 0.6*sin(u/5) + 0.4*sin(u/2) }
                    if skin == .summer { y += 3*sin(u/18) }
                    path.addLine(to:CGPoint(x:x,y:y+CGFloat(layer)*3))
                }
                path.addLine(to:CGPoint(x:w+2,y:0));path.closeSubpath()
                ctx.fill(path,with:.linearGradient(Gradient(colors:[alt,tint,alt,tint].map{$0.opacity(layer == 0 ? 0.45:0.22)}),startPoint:.zero,endPoint:CGPoint(x:w,y:0)))
                ctx.stroke(path,with:.color(tint.opacity(0.25)),lineWidth:0.7)
            }
            for i in 0..<30 {
                let x = CGFloat((i*71+31)%739)/739*w
                let y = CGFloat((i*17)%12)+4
                let r = CGFloat(1+i%3)*0.56
                let dot = Path(ellipseIn:CGRect(x:x,y:y,width:r*2,height:r*2))
                ctx.fill(dot,with:.color(i%3 == 0 ? .white.opacity(0.9) : tint.opacity(0.42)))
            }
            for mirror in [false,true] {
                var g = ctx
                if mirror { g.translateBy(x:w,y:h); g.rotate(by:.degrees(180)) }
                let anchors:[(CGFloat,CGFloat,CGFloat)] = [(12,36,6),(24,16,10),(45,9,6),(69,12,4),(8,57,3)]
                for (i,a) in anchors.enumerated() {
                    var mark = g
                    mark.translateBy(x:a.0,y:a.1)
                    mark.rotate(by:.degrees(Double(i*47+15)))
                    Self.motif(&mark,skin,a.2)
                }
            }
            var accent = ctx
            accent.translateBy(x:w-20,y:17)
            Self.motif(&accent,skin,10)
        }
    }

    static func motif(_ c:inout GraphicsContext,_ skin:FrameSkin,_ r:CGFloat, color:Color? = nil) {
        let ink = color ?? skin.tint
        switch skin {
        case .spring:
            for _ in 0..<5 {
                let petal = Path(ellipseIn:CGRect(x:-0.36*r,y:-r,width:0.72*r,height:r))
                c.fill(petal,with:.linearGradient(Gradient(colors:[.pink.opacity(0.45),.white]),startPoint:.zero,endPoint:CGPoint(x:0,y:-r)))
                c.stroke(petal,with:.color(ink.opacity(0.8)),lineWidth:0.6)
                c.rotate(by:.degrees(72))
            }
            c.fill(Path(ellipseIn:CGRect(x:-r/5,y:-r/5,width:r*0.4,height:r*0.4)),with:.color(.orange))
        case .summer:
            let disc = Path(ellipseIn:CGRect(x:-r,y:-r,width:2*r,height:2*r))
            c.fill(disc,with:.linearGradient(Gradient(colors:[.white.opacity(0.95),.cyan.opacity(0.4)]),startPoint:CGPoint(x:0,y:-r),endPoint:CGPoint(x:0,y:r)))
            c.stroke(disc,with:.color(ink.opacity(0.8)),lineWidth:0.9)
            c.fill(Path(ellipseIn:CGRect(x:-0.6*r,y:-0.55*r,width:0.5*r,height:0.36*r)),with:.color(.white))
        case .autumn:
            var leaf = Path()
            let pts:[(CGFloat,CGFloat)] = [(0,-1),(0.32,-0.44),(0.75,-0.65),(0.60,-0.15),(1,-0.12),(0.52,0.42),(0.62,0.63),(0.08,0.58),(0,1),(-0.08,0.58),(-0.62,0.63),(-0.52,0.42),(-1,-0.12),(-0.60,-0.15),(-0.75,-0.65),(-0.32,-0.44)]
            leaf.addLines(pts.map { CGPoint(x:$0.0*r,y:$0.1*r) });leaf.closeSubpath()
            c.fill(leaf,with:.linearGradient(Gradient(colors:[.orange,ink,.red]),startPoint:CGPoint(x:0,y:-r),endPoint:CGPoint(x:0,y:r)))
            var vein = Path();vein.move(to:CGPoint(x:0,y:-r*0.55));vein.addLine(to:CGPoint(x:0,y:r*0.6))
            c.stroke(vein,with:.color(.yellow),lineWidth:0.65)
        default:
            for _ in 0..<6 {
                var arm = Path()
                arm.move(to:.zero);arm.addLine(to:CGPoint(x:0,y:-r))
                arm.move(to:CGPoint(x:-r*0.26,y:-r*0.83));arm.addLine(to:CGPoint(x:0,y:-r*0.55));arm.addLine(to:CGPoint(x:r*0.26,y:-r*0.83))
                c.stroke(arm,with:.color(ink),style:StrokeStyle(lineWidth:1.1,lineCap:.round))
                c.rotate(by:.degrees(60))
            }
        }
    }
}

struct SkinSettings:View {
    @ObservedObject var p:Preferences
    @ObservedObject var library:SkinImage
    @State private var busy = false
    @State private var failed = false
    @State private var removing = false
    @State private var targeted = false
    private var style:SkinStyle { p.value.skin }
    var body:some View {
        Section {
            VStack(spacing:12) {
                HStack {
                    Image(systemName:"magnifyingglass")
                    Text(L("搜索剪贴板"))
                    Spacer()
                    Image(systemName:"star")
                    Image(systemName:"gearshape")
                }.font(.title3).foregroundStyle(.secondary).padding(.leading,style.choice == .lulu ? 78:28).padding(.trailing,32)
                    .frame(height:100)
                    .background(.regularMaterial,in:RoundedRectangle(cornerRadius:30))
                    .overlay { SkinFrame(style:style,image:library.image) }
                    .overlay { if targeted { RoundedRectangle(cornerRadius:30).stroke(Color.accentColor,lineWidth:2) } }
                    .onDrop(of:[UTType.fileURL.identifier],isTargeted:$targeted) { providers in
                        guard let first = providers.first,!busy else { return false }
                        _ = first.loadObject(ofClass:URL.self) { url,_ in
                            Task { @MainActor in
                                if let url, url.isFileURL { load(url) } else { failed = true }
                            }
                        }
                        return true
                    }
                LazyVGrid(columns:Array(repeating:GridItem(.flexible(),spacing:5),count:5),spacing:5) {
                    ForEach(FrameSkin.allCases,id:\.self) { item in
                        Button {
                            if item == .custom && library.image == nil { choose() }
                            else { p.value.skin.choice = item }
                        } label:{
                            VStack(spacing:5) {
                                if item == .lulu, let image = LuluBorder.portrait {
                                    Image(nsImage:image).resizable().scaledToFit().frame(height:25)
                                } else {
                                    Image(systemName:item.symbol).font(.system(size:18)).foregroundStyle(item.tint)
                                }
                                Text(item.name).font(.caption).lineLimit(1).minimumScaleFactor(0.75)
                            }.frame(maxWidth:.infinity).frame(height:54)
                                .background(style.choice == item ? item.tint.opacity(0.13):.clear,in:RoundedRectangle(cornerRadius:10))
                                .overlay { if style.choice == item { RoundedRectangle(cornerRadius:10).stroke(item.tint,lineWidth:1.3) } }
                                .contentShape(Rectangle())
                        }.buttonStyle(.plain).accessibilityAddTraits(item == style.choice ? .isSelected : [])
                    }
                }.disabled(busy)
            }.padding(.vertical,4)
            if style.choice != .plain {
                LabeledContent(L("装饰强度")) {
                    Slider(value:$p.value.skin.strength,in:0.1...1,step:0.05).frame(width:165)
                    Text("\(Int((style.strength*100).rounded()))%").monospacedDigit().frame(width:46)
                }
            }
            if style.choice == .custom {
                Picker(L("图片适配"),selection:$p.value.skin.stretch) {
                    Text(L("居中裁剪")).tag(false)
                    Text(L("模板对齐")).tag(true)
                }
                LabeledContent(L("边缘宽度")) {
                    Slider(value:$p.value.skin.width,in:6...24,step:1).frame(width:165)
                    Text("\(Int(style.width)) pt").monospacedDigit().frame(width:46)
                }
            }
        } footer:{
            if style.choice == .automatic { Text(L("当前季节：%@",style.choice.resolved.name) + "  " + L("春节和圣诞节期间优先显示节日皮肤。")) }
        }
        Section {
            HStack {
                Button(action:choose) { Label(L("导入图片…"),systemImage:"photo.badge.plus") }
                if busy { ProgressView().controlSize(.small) }
                Spacer()
                if library.image != nil {
                    Button(L("移除图片"),role:.destructive) { removing = true }
                }
                Button(L("导出模板…")) { exportTemplate() }
            }.disabled(busy)
        } footer:{
            Text(L("拖入预览区或导入 PNG、JPEG、HEIC。图片只保存在本机。模板为 1472 × 888 像素，中心留空，导入后选模板对齐。"))
        }
        .alert(L("图片处理失败，请检查格式和文件权限。"),isPresented:$failed) { Button(L("好")) {} }
        .alert(L("删除本机皮肤副本？原图不受影响。"),isPresented:$removing) {
            Button(L("取消"),role:.cancel) {}
            Button(L("移除图片"),role:.destructive) {
                do {
                    try library.remove()
                    if style.choice == .custom { p.value.skin.choice = .plain }
                } catch { failed = true }
            }
        }
    }

    private func choose() {
        let picker = NSOpenPanel()
        picker.allowedContentTypes = [.png,.jpeg,.heic,.heif]
        picker.allowsMultipleSelection = false
        if picker.runModal() == .OK, let url = picker.url { load(url) }
    }
    private func load(_ url:URL) {
        guard !busy else { return }
        busy = true
        Task { @MainActor in
            defer { busy = false }
            do {
                let data = try await Task.detached(priority:.userInitiated) { try SkinImage.decode(url) }.value
                try library.save(data)
                p.value.skin.choice = .custom
            } catch { failed = true }
        }
    }
    @MainActor private func exportTemplate() {
        let dialog = NSSavePanel()
        dialog.allowedContentTypes = [.png]
        dialog.nameFieldStringValue = "Simpaste-Frame.png"
        guard dialog.runModal() == .OK, let url = dialog.url else { return }
        var choice = style.choice.resolved
        if choice == .plain || choice == .custom { choice = .winter }
        let renderer = ImageRenderer(content:SkinFrame(style:SkinStyle(choice:choice,strength:1),image:nil).frame(width:736,height:444))
        renderer.scale = 2
        guard let cg = renderer.cgImage, let bytes = NSBitmapImageRep(cgImage:cg).representation(using:.png,properties:[:]) else { failed = true; return }
        do { try bytes.write(to:url,options:.atomic) } catch { failed = true }
    }
}

struct LuluBorder:View {
    static let portrait = Bundle.main.url(forResource:"Lulu",withExtension:"png").flatMap { NSImage(contentsOf:$0) }
    private let honey = Color(red:1,green:0.63,blue:0.07)
    private let plum = Color(red:0.51,green:0.25,blue:0.39)
    var body:some View {
        ZStack(alignment:.topLeading) {
            Canvas { ctx,size in
                let w = size.width, h = size.height
                let area = Path(CGRect(origin:.zero,size:size))
                for center in [CGPoint(x:38,y:32),CGPoint(x:w-14,y:h-5)] {
                    ctx.fill(area,with:.radialGradient(Gradient(colors:[honey.opacity(0.45),honey.opacity(0)]),center:center,startRadius:0,endRadius:110))
                }
                var ribbon = Path()
                ribbon.move(to:.zero)
                for x in stride(from:CGFloat(0),through:w+1,by:1) {
                    let y = 6 + 2.2*cos(x/22) + 1.7*sin(x/9)
                    ribbon.addLine(to:CGPoint(x:x,y:y))
                }
                ribbon.addLine(to:CGPoint(x:w,y:0)); ribbon.closeSubpath()
                ctx.fill(ribbon,with:.linearGradient(Gradient(colors:[honey,.orange.opacity(0.44),.yellow.opacity(0.55),honey]),startPoint:.zero,endPoint:CGPoint(x:w,y:0)))
                for i in 0..<16 {
                    let x = 85 + (w-130)*CGFloat(i)/16
                    let y = 11 + CGFloat((i*13)%6)
                    if i%4 == 0 {
                        var glint = Path()
                        glint.addLines([CGPoint(x:x,y:y-4),CGPoint(x:x+1,y:y-1),CGPoint(x:x+4,y:y),CGPoint(x:x+1,y:y+1),CGPoint(x:x,y:y+4),CGPoint(x:x-1,y:y+1),CGPoint(x:x-4,y:y),CGPoint(x:x-1,y:y-1)])
                        glint.closeSubpath()
                        ctx.fill(glint,with:.color(honey))
                    } else {
                        ctx.fill(Path(ellipseIn:CGRect(x:x,y:y,width:2.6,height:2.6)),with:.color((i%3 == 0 ? plum:honey).opacity(0.58)))
                    }
                }
                for i in 0..<2 {
                    var fruit = ctx
                    fruit.translateBy(x:i == 0 ? w-19 : w-36,y:i == 0 ? 17 : h-8)
                    fruit.scaleBy(x:i == 0 ? 1:0.65,y:i == 0 ? 1:0.65)
                    fruit.rotate(by:.degrees(i == 0 ? -20:18))
                    fruit.fill(Path(ellipseIn:CGRect(x:-8,y:-6,width:16,height:14)),with:.linearGradient(Gradient(colors:[.yellow,.orange]),startPoint:CGPoint(x:-3,y:-6),endPoint:CGPoint(x:3,y:6)))
                    fruit.fill(Path(ellipseIn:CGRect(x:-8,y:-10,width:9,height:5)),with:.color(Color(red:0.34,green:0.58,blue:0.19)))
                    fruit.fill(Path(ellipseIn:CGRect(x:-4,y:-3,width:3,height:2)),with:.color(.white.opacity(0.8)))
                }
                var nut = ctx
                nut.translateBy(x:w-18,y:h-20)
                nut.rotate(by:.degrees(28))
                nut.fill(Path(ellipseIn:CGRect(x:-8,y:-6,width:16,height:17)),with:.linearGradient(Gradient(colors:[plum,.purple.opacity(0.58)]),startPoint:.zero,endPoint:CGPoint(x:5,y:12)))
                nut.fill(Path(roundedRect:CGRect(x:-1,y:-13,width:3,height:7),cornerRadius:1.5),with:.color(.brown))
                nut.fill(Path(roundedRect:CGRect(x:-10,y:-8,width:20,height:8),cornerRadius:4),with:.color(.orange))
                for i in -1...1 {
                    nut.fill(Path(ellipseIn:CGRect(x:CGFloat(i*5)-1,y:-5,width:2,height:2)),with:.color(.yellow))
                }
            }
            if let image = Self.portrait {
                Image(nsImage:image).resizable().interpolation(.high).scaledToFit()
                    .frame(width:54,height:64)
                    .shadow(color:.brown.opacity(0.22),radius:2,y:2)
                    .padding(.leading,13).padding(.top,5)
            }
        }
    }
}
