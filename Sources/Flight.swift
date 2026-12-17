import AppKit
import ApplicationServices
import QuartzCore

// AX uses a top-left origin on the primary display, AppKit a bottom-left origin.
enum CopyOrigin {
    static func selection() -> CGPoint? {
        guard AXIsProcessTrusted(), let top = NSScreen.screens.first?.frame.maxY,
              let pid = NSWorkspace.shared.frontmostApplication?.processIdentifier,
              pid != getpid() else { return nil }
        let app = AXUIElementCreateApplication(pid)
        AXUIElementSetMessagingTimeout(app, 0.045)
        var value: CFTypeRef?
        guard AXUIElementCopyAttributeValue(app, kAXFocusedUIElementAttribute as CFString, &value) == .success,
              let value, CFGetTypeID(value) == AXUIElementGetTypeID() else { return nil }
        let field = value as! AXUIElement
        AXUIElementSetMessagingTimeout(field, 0.045)
        var raw: CFTypeRef?
        var range = CFRange()
        guard AXUIElementCopyAttributeValue(field,kAXSelectedTextRangeAttribute as CFString,&raw) == .success,
              let raw, CFGetTypeID(raw) == AXValueGetTypeID(),
              AXValueGetValue(raw as! AXValue,.cfRange,&range), range.length > 0 else { return nil }
        var result: CFTypeRef?
        var box = CGRect.zero
        guard AXUIElementCopyParameterizedAttributeValue(field,kAXBoundsForRangeParameterizedAttribute as CFString,raw,&result) == .success,
              let result, CFGetTypeID(result) == AXValueGetTypeID(),
              AXValueGetValue(result as! AXValue,.cgRect,&box), !box.isEmpty else { return nil }
        return CGPoint(x:box.midX,y:top-box.midY)
    }
}

struct Cutout {
    let center:CGFloat
    let gap:CGFloat
    init(_ screen:NSScreen) {
        if let left = screen.auxiliaryTopLeftArea, let right = screen.auxiliaryTopRightArea,
           right.minX > left.maxX {
            center = (left.maxX + right.minX)/2
            gap = right.minX - left.maxX + 24
        } else {
            center = screen.frame.midX
            gap = screen.safeAreaInsets.top > 0 ? 260 : 0
        }
    }
}

final class CopyFlight {
    private var overlay: NSPanel?
    private var generation = 0

    func cancel() {
        generation += 1
        overlay?.orderOut(nil)
        overlay = nil
    }

    func fly(_ clip: Clip, speed:Double = 1, from point: CGPoint, on display: NSScreen, arrive:@escaping ()->Void) {
        cancel()
        let token = generation
        let frame = display.frame
        let start = CGPoint(x:point.x-frame.minX,y:point.y-frame.minY)
        let end = CGPoint(x:Cutout(display).center-frame.minX,y:frame.height-max(12,display.safeAreaInsets.top-2))
        let dx = end.x-start.x, dy = end.y-start.y
        let distance = hypot(dx,dy)
        guard distance > 45 else { arrive(); return }
        let duration = min(0.72,0.46 + distance/4100) / speed
        let bounds = CGRect(x:min(start.x,end.x),y:min(start.y,end.y),
                            width:abs(dx),height:abs(dy)).insetBy(dx:-56,dy:-40)
            .integral.intersection(CGRect(origin:.zero,size:frame.size))
        let window = NSPanel(contentRect:bounds.offsetBy(dx:frame.minX,dy:frame.minY),
                             styleMask:[.borderless,.nonactivatingPanel],backing:.buffered,defer:false)
        window.isOpaque = false
        window.backgroundColor = .clear
        window.hasShadow = false
        window.ignoresMouseEvents = true
        window.hidesOnDeactivate = false
        window.level = .statusBar
        window.collectionBehavior = [.canJoinAllSpaces,.fullScreenAuxiliary,.transient,.ignoresCycle]
        window.animationBehavior = .none
        let canvas = NSView(frame:CGRect(origin:.zero,size:bounds.size))
        canvas.wantsLayer = true
        window.contentView = canvas
        window.setFrame(bounds.offsetBy(dx:frame.minX,dy:frame.minY),display:false)
        overlay = window
        let card = CALayer()
        card.bounds = CGRect(x:0,y:0,width:82,height:48)
        card.cornerRadius = 13
        card.cornerCurve = .continuous
        card.backgroundColor = NSColor(white:0.09,alpha:0.93).cgColor
        card.borderColor = NSColor.white.withAlphaComponent(0.45).cgColor
        card.borderWidth = 0.8
        let face = CALayer()
        face.frame = card.bounds.insetBy(dx:4,dy:4)
        face.cornerRadius = 10
        face.masksToBounds = true
        face.contentsScale = display.backingScaleFactor
        if let image = clip.preview(180) {
            face.contents = image.cgImage(forProposedRect:nil,context:nil,hints:nil)
            face.contentsGravity = .resizeAspectFill
        } else if let hex = clip.hex {
            face.backgroundColor = NSColor(srgbRed:Double(hex>>16)/255,green:Double((hex>>8)&255)/255,blue:Double(hex&255)/255,alpha:1).cgColor
        } else {
            // Never expose the copied text or file name in the floating animation.
            let symbol = NSImage(systemSymbolName:clip.symbol,accessibilityDescription:nil)?
                .withSymbolConfiguration(.init(pointSize:20,weight:.medium))?
                .withSymbolConfiguration(.init(paletteColors:[.white]))
            face.contents = symbol?.cgImage(forProposedRect:nil,context:nil,hints:nil)
            face.contentsGravity = .center
        }
        card.addSublayer(face)
        // Render once. Adjacent slices share the same moving edge, even on diagonal paths.
        guard let context = CGContext(data:nil,width:164,height:96,bitsPerComponent:8,bytesPerRow:0,
            space:CGColorSpaceCreateDeviceRGB(),bitmapInfo:CGImageAlphaInfo.premultipliedLast.rawValue)
        else { cancel(); arrive(); return }
        context.scaleBy(x:2,y:2)
        card.render(in:context)
        guard let image = context.makeImage() else { cancel(); arrive(); return }
        let horizontal = abs(dx) > abs(dy)
        let count = horizontal ? 41 : 24
        let forward = (horizontal ? dx : dy) > 0
        let lag = min(0.32,140/distance)
        func edge(_ i:Int,_ t:CGFloat) -> (CGPoint,CGFloat) {
            let u = CGFloat(i)/CGFloat(count)
            let offset = (u-0.5)*CGFloat(count*2)
            let phase = min(1,max(0,(t - lag*(forward ? 1-u : u))/(1-lag)))
            let progress = phase*phase*(2-phase)
            let cross = progress*progress*(3-2*progress)
            let x = start.x - bounds.minX + dx*(horizontal ? progress : cross)
            let y = start.y - bounds.minY + dy*(horizontal ? cross : progress)
            let along = offset*(1-progress)
            let taper = (1-progress)*(1-progress)
            return (CGPoint(x:x+(horizontal ? along : 0),y:y+(horizontal ? 0 : along)),taper)
        }
        let ribbon = CALayer()
        ribbon.frame = canvas.bounds
        canvas.layer?.addSublayer(ribbon)
        for i in 0..<count {
            let strip = CALayer()
            strip.contents = image
            let fraction = 1/CGFloat(count)
            strip.contentsRect = horizontal
                ? CGRect(x:CGFloat(i)*fraction,y:0,width:fraction,height:1)
                : CGRect(x:0,y:CGFloat(count-i-1)*fraction,width:1,height:fraction)
            strip.bounds.size = horizontal ? CGSize(width:2,height:48) : CGSize(width:82,height:2)
            ribbon.addSublayer(strip)
            let warp = CAKeyframeAnimation(keyPath:"transform")
            warp.values = (0...48).map { step -> NSValue in
                let t = CGFloat(step)/48
                let (a,w) = edge(i,t)
                let (b,v) = edge(i+1,t)
                var m = CATransform3DIdentity
                // Slight overlap prevents hairline gaps on Retina displays.
                let sx = (b.x-a.x)*0.52, sy = (b.y-a.y)*0.52
                m.m11 = horizontal ? sx : (w+v)/2
                m.m12 = horizontal ? sy : 0
                m.m21 = horizontal ? 0 : sx
                m.m22 = horizontal ? (w+v)/2 : sy
                m.m41 = (a.x+b.x)/2
                m.m42 = (a.y+b.y)/2
                return NSValue(caTransform3D:m)
            }
            warp.duration = duration
            warp.fillMode = .forwards
            warp.isRemovedOnCompletion = false
            strip.add(warp,forKey:"genie")
        }
        ribbon.opacity = 0
        let fade = CAKeyframeAnimation(keyPath:"opacity")
        fade.values = [0,1,1,0]
        fade.keyTimes = [0,0.09,0.85,1]
        fade.duration = duration
        ribbon.add(fade,forKey:"fade")
        window.orderFrontRegardless()
        DispatchQueue.main.asyncAfter(deadline:.now()+duration-0.09) { [weak self] in
            guard self?.generation == token else { return }
            arrive()
        }
        DispatchQueue.main.asyncAfter(deadline:.now()+duration+0.04) { [weak self] in
            guard self?.generation == token else { return }
            self?.cancel()
        }
    }
}
