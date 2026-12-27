import SwiftUI

struct HolidayBorder:View {
    let skin:FrameSkin
    private let gold = Color(red:1,green:0.74,blue:0.18)
    private let red = Color(red:0.88,green:0.07,blue:0.13)
    private let fir = Color(red:0.02,green:0.36,blue:0.24)
    var body:some View {
        Canvas { ctx,size in
            let w = size.width, h = size.height
            let christmas = skin == .christmas
            let color = skin.tint
            let rect = Path(CGRect(origin:.zero,size:size))
            for pt in [CGPoint(x:12,y:5),CGPoint(x:w-12,y:5),CGPoint(x:w-8,y:h)] {
                ctx.fill(rect,with:.radialGradient(Gradient(colors:[color.opacity(0.22),color.opacity(0)]),center:pt,startRadius:0,endRadius:76))
            }
            let spans = max(3,Int(w/90))
            let step = (w-44)/CGFloat(spans)
            for i in 0..<spans {
                let x = 22 + CGFloat(i)*step
                var swag = Path()
                swag.move(to:CGPoint(x:x,y:0))
                swag.addQuadCurve(to:CGPoint(x:x+step,y:0),control:CGPoint(x:x+step/2,y:18))
                if christmas {
                    ctx.stroke(swag,with:.color(fir),lineWidth:2)
                    for j in 0...22 {
                        let t = CGFloat(j)/22
                        var pine = ctx
                        pine.translateBy(x:x+t*step,y:36*t*(1-t))
                        pine.rotate(by:.radians(Double(atan((36-72*t)/step))))
                        for side in [-1.0,1.0] {
                            var needle = Path()
                            needle.move(to:.zero)
                            needle.addLine(to:CGPoint(x:t < 0.5 ? -6 : 6,y:4*side))
                            pine.stroke(needle,with:.color(j%2 == 0 ? fir:.mint),style:StrokeStyle(lineWidth:1.6,lineCap:.round))
                        }
                        if j%4 == 3 {
                            pine.fill(Path(ellipseIn:CGRect(x:-2.7,y:0,width:5.4,height:5.4)),with:.color(j%8 == 3 ? red:gold))
                        }
                    }
                } else {
                    ctx.fill(swag,with:.color(red.opacity(0.84)))
                    ctx.stroke(swag,with:.color(gold),lineWidth:1.4)
                    for k in [-1,0,1] {
                        let r:CGFloat = k == 0 ? 2.8:1.3
                        ctx.fill(Path(ellipseIn:CGRect(x:x+step/2+CGFloat(k*10)-r,y:13-r,width:2*r,height:2*r)),with:.color(gold))
                    }
                }
            }
            for x in [CGFloat(21),w-21] {
                var g = ctx
                g.translateBy(x:x,y:25)
                if christmas {
                    g.fill(Path(CGRect(x:-1,y:-22,width:2,height:14)),with:.color(gold))
                    g.fill(Path(roundedRect:CGRect(x:-4,y:-12,width:8,height:6),cornerRadius:2),with:.color(gold))
                    g.fill(Path(ellipseIn:CGRect(x:-10,y:-9,width:20,height:20)),with:.radialGradient(Gradient(colors:[.pink,red,.brown]),center:CGPoint(x:-4,y:-4),startRadius:0,endRadius:16))
                    SeasonalArt.motif(&g,.winter,6,color:.white)
                    g.fill(Path(ellipseIn:CGRect(x:-5,y:-6,width:3,height:3)),with:.color(.white))
                } else {
                    lantern(&g)
                }
            }
            var badge = ctx
            badge.translateBy(x:w-19,y:h-19)
            if christmas {
                badge.fill(Path(CGRect(x:-2,y:4,width:4,height:7)),with:.color(.brown))
                for i in 0...2 {
                    var tier = Path()
                    let r = CGFloat(10-i*2), y = CGFloat(7-i*5)
                    tier.addLines([CGPoint(x:-r,y:y),CGPoint(x:0,y:y-10),CGPoint(x:r,y:y)])
                    badge.fill(tier,with:.color(i==1 ? .green:fir))
                }
                badge.fill(Path(ellipseIn:CGRect(x:-3,y:-15,width:6,height:6)),with:.color(gold))
                for x in [-4,0,4] { badge.fill(Path(ellipseIn:CGRect(x:x-1,y:x/2+1,width:3,height:3)),with:.color(x==0 ? gold:red)) }
            } else {
                badge.rotate(by:.degrees(45))
                badge.fill(Path(roundedRect:CGRect(x:-10,y:-10,width:20,height:20),cornerRadius:2),with:.color(red))
                badge.rotate(by:.degrees(-45))
                badge.draw(Text("福").font(.system(size:13,weight:.heavy)).foregroundColor(gold),at:.zero)
            }
        }
    }
    private func lantern(_ c:inout GraphicsContext) {
        c.fill(Path(CGRect(x:-1,y:-23,width:2,height:16)),with:.color(red))
        c.fill(Path(ellipseIn:CGRect(x:-12,y:-11,width:24,height:22)),with:.linearGradient(Gradient(colors:[.red,.orange,red]),startPoint:CGPoint(x:-12,y:0),endPoint:CGPoint(x:12,y:0)))
        for r in [CGFloat(4),8] {
            c.stroke(Path(ellipseIn:CGRect(x:-r,y:-11,width:r*2,height:22)),with:.color(red),lineWidth:1)
        }
        for y in [-12,9] { c.fill(Path(roundedRect:CGRect(x:-6,y:y,width:12,height:3),cornerRadius:1),with:.color(gold)) }
        for x in [CGFloat(-2),0,2] { c.fill(Path(CGRect(x:x,y:12,width:1.5,height:7)),with:.color(red)) }
    }
}
