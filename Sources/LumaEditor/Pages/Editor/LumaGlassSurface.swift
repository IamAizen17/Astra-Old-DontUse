import SwiftUI

struct LumaGlassSurface: ViewModifier {
    let radius: CGFloat
    @AppStorage("luma.disableLiquidGlass") private var disableLiquidGlass = false
    @AppStorage("luma.uiStyleOverride") private var uiStyleOverride = "System"

    @ViewBuilder
    func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: radius, style: .continuous)
        if uiStyleOverride == "iOS 16" {
            content.background(EditorPalette.surface, in: shape)
        } else if disableLiquidGlass {
            if #available(iOS 18.0, *) {
                content.background(.ultraThinMaterial, in: shape)
            } else {
                content.background(EditorPalette.surface, in: shape)
            }
        } else if #available(iOS 26.0, *), uiStyleOverride == "iOS 18" {
            content.background(.ultraThinMaterial, in: shape)
        } else if #available(iOS 26.0, *) {
            #if compiler(>=6.2)
            content.glassEffect(.regular, in: shape)
            #else
            content.background(.ultraThinMaterial, in: shape)
            #endif
        } else if #available(iOS 18.0, *) {
            content.background(.ultraThinMaterial, in: shape)
        } else {
            content.background(EditorPalette.surface, in: shape)
        }
    }
}

extension View {
    func lumaSurface(cornerRadius: CGFloat) -> some View {
        modifier(LumaGlassSurface(radius: cornerRadius))
    }
}
