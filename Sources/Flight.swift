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
        let end = CGPoint(x:frame.width/2,y:frame.height-max(12,display.safeAreaInsets.top-2))
        let dx = end.x-start.x, dy = end.y-start.y
        let distance = hypot(dx,dy)
        guard distance > 45 else { arrive(); return }
        let duration = min(0.56,0.32 + distance/4400) / speed
        let bend = min(distance*0.18,105)
        let curve = CGMutablePath()
        curve.move(to:start)
        curve.addCurve(to:end,
            control1:CGPoint(x:start.x + dx*0.06 + (dx < 0 ? bend : -bend)*0.32,
                             y:min(end.y-16,start.y+max(0,dy)*0.52)),
            control2:CGPoint(x:end.x-dx*0.32,y:end.y-bend))

        // A transparent, click-through canvas limited to this trajectory.
        let bounds = curve.boundingBoxOfPath.insetBy(dx:-74,dy:-58).integral.intersection(CGRect(origin:.zero,size:frame.size))
        var shift = CGAffineTransform(translationX:-bounds.minX,y:-bounds.minY)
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
        card.shadowOpacity = 0.32
        card.shadowRadius = 7
        card.shadowOffset = CGSize(width:0,height:-3)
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
        card.opacity = 0
        canvas.layer?.addSublayer(card)
        let motion = CAKeyframeAnimation(keyPath:"position")
        motion.path = curve.copy(using:&shift)
        motion.calculationMode = .paced
        motion.timingFunction = CAMediaTimingFunction(controlPoints:0.36,0.04,0.72,0.48)
        func frames(_ property:String,_ values:[Double],_ times:[NSNumber])->CAKeyframeAnimation {
            let a = CAKeyframeAnimation(keyPath:property)
            a.values = values; a.keyTimes = times
            return a
        }
        let turn = dx < 0 ? 0.14 : -0.14
        let group = CAAnimationGroup()
        group.animations = [motion,
            frames("transform.scale",[0.54,1,0.90,0.46,0.04],[0,0.16,0.43,0.81,1]),
            frames("transform.rotation.z",[0,turn,0],[0,0.4,1]),
            frames("opacity",[0,1,1,0],[0,0.09,0.93,1])]
        group.duration = duration
        window.orderFrontRegardless()
        card.add(group,forKey:"absorb")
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
