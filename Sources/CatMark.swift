import SwiftUI

struct CatMark: View {
    let size: CGFloat
    static let image: NSImage = {
        let icon = Bundle.main.url(forResource:"MenuCat",withExtension:"svg")
            .flatMap { NSImage(contentsOf:$0) }
            ?? NSImage(systemSymbolName:"cat",accessibilityDescription:nil)
            ?? NSImage(size:NSSize(width:19,height:19))
        icon.size = NSSize(width:19,height:19)
        icon.isTemplate = true
        return icon
    }()
    var body: some View {
        Image(nsImage:Self.image).renderingMode(.template).resizable()
            .scaledToFit().frame(width:size,height:size).accessibilityHidden(true)
    }
}
