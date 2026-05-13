import SwiftUI

extension Color {
    init(hex: UInt, alpha: Double = 1) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xff) / 255,
            green: Double((hex >> 8) & 0xff) / 255,
            blue: Double(hex & 0xff) / 255,
            opacity: alpha
        )
    }

    static var ink: Color { Color(nsColor: .labelColor) }
    static var muted: Color { Color(nsColor: .secondaryLabelColor) }
    static var panel: Color { Color(nsColor: .controlBackgroundColor).opacity(0.82) }
    static var softSurface: Color { Color(nsColor: .textBackgroundColor).opacity(0.72) }
    static let cyanAccent = Color(hex: 0x24b8db)
    static let greenAccent = Color(hex: 0x29b56f)
    static let coralAccent = Color(hex: 0xff6b57)
    static let violetAccent = Color(hex: 0x7c5cff)
}

extension ShapeStyle where Self == Color {
    static var ink: Color { Color.ink }
    static var muted: Color { Color.muted }
    static var cyanAccent: Color { Color.cyanAccent }
    static var greenAccent: Color { Color.greenAccent }
    static var coralAccent: Color { Color.coralAccent }
    static var violetAccent: Color { Color.violetAccent }
}

struct PrimaryButtonStyle: ButtonStyle {
    var tint: Color = .cyanAccent

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 14, weight: .semibold))
            .foregroundStyle(.white)
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(tint.opacity(configuration.isPressed ? 0.75 : 1))
            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
            .shadow(color: tint.opacity(configuration.isPressed ? 0.12 : 0.26), radius: 12, x: 0, y: 6)
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .animation(.spring(response: 0.22, dampingFraction: 0.82), value: configuration.isPressed)
    }
}

struct SecondaryButtonStyle: ButtonStyle {
    @Environment(\.colorScheme) private var colorScheme

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 14, weight: .semibold))
            .foregroundStyle(Color.ink)
            .padding(.horizontal, 14)
            .padding(.vertical, 9)
            .background(
                (colorScheme == .dark ? Color(hex: 0x172033) : Color.white)
                    .opacity(configuration.isPressed ? 0.66 : 0.90)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .stroke(Color.ink.opacity(0.10), lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .animation(.spring(response: 0.22, dampingFraction: 0.82), value: configuration.isPressed)
    }
}

struct GlassPanel<Content: View>: View {
    @Environment(\.colorScheme) private var colorScheme

    var padding: CGFloat = 18
    @ViewBuilder let content: Content

    var body: some View {
        content
            .padding(padding)
            .background(.ultraThinMaterial)
            .background(panelFill)
            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .stroke(colorScheme == .dark ? Color.white.opacity(0.11) : Color.white.opacity(0.75), lineWidth: 1)
            )
            .shadow(color: Color.black.opacity(colorScheme == .dark ? 0.25 : 0.08), radius: 24, x: 0, y: 12)
    }

    private var panelFill: Color {
        colorScheme == .dark ? Color(hex: 0x101827).opacity(0.78) : Color.white.opacity(0.82)
    }
}

struct AnimatedChemistryBackground: View {
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        TimelineView(.animation) { timeline in
            let t = timeline.date.timeIntervalSinceReferenceDate
            Canvas { context, size in
                let base = Path(CGRect(origin: .zero, size: size))
                context.fill(base, with: .linearGradient(
                    Gradient(colors: backgroundColors),
                    startPoint: CGPoint(x: 0, y: 0),
                    endPoint: CGPoint(x: size.width, y: size.height)
                ))

                for index in 0..<22 {
                    let speed = Double(index % 5 + 1) * 0.14
                    let x = (sin(t * speed + Double(index)) + 1) * 0.5 * size.width
                    let y = (cos(t * speed * 0.8 + Double(index) * 1.7) + 1) * 0.5 * size.height
                    let radius = CGFloat(5 + (index % 4) * 3)
                    let color: Color = [Color.cyanAccent, .greenAccent, .coralAccent, .violetAccent][index % 4]
                    let rect = CGRect(x: x, y: y, width: radius, height: radius)
                    context.fill(Path(ellipseIn: rect), with: .color(color.opacity(colorScheme == .dark ? 0.26 : 0.18)))
                }

                for index in 0..<9 {
                    let center = CGPoint(
                        x: size.width * CGFloat(0.12 + 0.09 * Double(index)),
                        y: size.height * CGFloat(0.12 + 0.08 * sin(t * 0.22 + Double(index)))
                    )
                    var path = Path()
                    path.move(to: CGPoint(x: center.x - 18, y: center.y))
                    path.addLine(to: CGPoint(x: center.x + 18, y: center.y + 10))
                    path.addLine(to: CGPoint(x: center.x + 42, y: center.y - 8))
                    context.stroke(path, with: .color(Color.ink.opacity(colorScheme == .dark ? 0.08 : 0.06)), lineWidth: 2)
                }
            }
        }
        .ignoresSafeArea()
    }

    private var backgroundColors: [Color] {
        if colorScheme == .dark {
            return [
                Color(hex: 0x08131f),
                Color(hex: 0x0d2424),
                Color(hex: 0x24151a)
            ]
        }

        return [
            Color(hex: 0xf8fcff),
            Color(hex: 0xeaf7f1),
            Color(hex: 0xfff5ef)
        ]
    }
}

struct MetricTile: View {
    let title: String
    let value: String
    let tint: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(.muted)
            Text(value)
                .font(.system(size: 26, weight: .bold, design: .rounded))
                .foregroundStyle(.ink)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(tint.opacity(0.12))
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
    }
}
