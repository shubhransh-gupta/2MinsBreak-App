import SwiftUI

enum LiquidTheme {
    static let ocean = Color(red: 0.00, green: 0.30, blue: 0.56)
    static let electricBlue = Color(red: 0.00, green: 0.56, blue: 0.82)
    static let aqua = Color(red: 0.22, green: 0.86, blue: 0.96)
    static let stopwatchOrange = Color(red: 1.00, green: 0.56, blue: 0.08)
    static let warmGold = Color(red: 1.00, green: 0.74, blue: 0.18)
    static let ink = Color(red: 0.02, green: 0.04, blue: 0.09)

    static let primaryGradient = LinearGradient(
        colors: [electricBlue, aqua, stopwatchOrange],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let surfaceGradient = LinearGradient(
        colors: [
            Color.white.opacity(0.20),
            electricBlue.opacity(0.13),
            stopwatchOrange.opacity(0.08),
            Color.white.opacity(0.06),
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}

struct LiquidBackground: View {
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    LiquidTheme.ink,
                    LiquidTheme.ocean.opacity(0.95),
                    Color(red: 0.02, green: 0.08, blue: 0.13),
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            Circle()
                .fill(LiquidTheme.aqua.opacity(0.25))
                .frame(width: 280, height: 280)
                .blur(radius: 72)
                .offset(x: -150, y: -260)

            Circle()
                .fill(LiquidTheme.stopwatchOrange.opacity(0.22))
                .frame(width: 340, height: 340)
                .blur(radius: 92)
                .offset(x: 170, y: 270)

            LiquidTheme.primaryGradient
                .opacity(0.10)
                .blur(radius: 40)
                .ignoresSafeArea()
        }
    }
}

struct LiquidGlassPanel: ViewModifier {
    var cornerRadius: CGFloat = 24
    var glow: Color = LiquidTheme.aqua

    func body(content: Content) -> some View {
        content
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .background(
                LiquidTheme.surfaceGradient,
                in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .strokeBorder(
                        LinearGradient(
                            colors: [
                                Color.white.opacity(0.48),
                                LiquidTheme.aqua.opacity(0.38),
                                LiquidTheme.stopwatchOrange.opacity(0.28),
                                Color.white.opacity(0.12),
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
            )
            .shadow(color: glow.opacity(0.20), radius: 24, x: 0, y: 12)
    }
}

extension View {
    func liquidGlass(cornerRadius: CGFloat = 24, glow: Color = LiquidTheme.aqua) -> some View {
        modifier(LiquidGlassPanel(cornerRadius: cornerRadius, glow: glow))
    }

    func liquidAppChrome() -> some View {
        tint(LiquidTheme.electricBlue)
            .preferredColorScheme(.dark)
    }
}
