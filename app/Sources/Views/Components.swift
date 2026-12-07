import SwiftUI

struct FlagBadge: View {
    let currency: String
    var size: CGFloat = 18

    var body: some View {
        Image(flagAsset)
            .resizable()
            .scaledToFill()
            .frame(width: size, height: size)
            .clipShape(Circle())
    }

    private var flagAsset: String {
        switch currency {
        case "PLN": return "FlagPL"
        case "EUR": return "FlagEU"
        case "USD": return "FlagUS"
        case "GBP": return "FlagGB"
        default: return "FlagEU"
        }
    }
}

struct AvatarView: View {
    let initials: String
    var size: CGFloat = 36

    var body: some View {
        ZStack {
            Circle()
                .fill(
                    LinearGradient(
                        colors: [Color(hex: 0x3A3A3F), Color(hex: 0x0E0E10)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            Text(initials)
                .font(Typo.bold(size * 0.36))
                .foregroundColor(.white)
        }
        .frame(width: size, height: size)
    }
}

struct GlassCircleBackground: View {
    var strokeOpacity: Double = 0.20

    var body: some View {
        ZStack {
            Circle().fill(.ultraThinMaterial)
            Circle().fill(
                LinearGradient(
                    colors: [Color.white.opacity(0.14), Color.white.opacity(0.03)],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
            Circle()
                .strokeBorder(
                    LinearGradient(
                        colors: [Color.white.opacity(strokeOpacity), Color.white.opacity(0.05)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 0.8
                )
        }
    }
}

extension View {
    func glassPill(strokeOpacity: Double = 0.18) -> some View {
        self
            .background(
                LinearGradient(
                    colors: [Color.white.opacity(0.12), Color.white.opacity(0.03)],
                    startPoint: .top,
                    endPoint: .bottom
                ),
                in: Capsule()
            )
            .background(.ultraThinMaterial, in: Capsule())
            .overlay(
                Capsule()
                    .strokeBorder(
                        LinearGradient(
                            colors: [Color.white.opacity(strokeOpacity), Color.white.opacity(0.04)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 0.8
                    )
            )
    }
}

struct CircleIcon: View {
    let symbol: String
    var size: CGFloat = 36
    let palette: Palette
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                Circle().fill(.ultraThinMaterial)
                Circle()
                    .strokeBorder(
                        palette.isDark ? Color.white.opacity(0.14) : Color.black.opacity(0.06),
                        lineWidth: 0.6
                    )
                Image(systemName: symbol)
                    .font(.system(size: size * 0.4, weight: .semibold))
                    .foregroundColor(palette.text)
            }
            .frame(width: size, height: size)
            .shadow(color: Color.black.opacity(palette.isDark ? 0.35 : 0.08), radius: 8, x: 0, y: 4)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct QuickAction: View {
    let symbol: String
    let title: String
    let palette: Palette
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                ZStack {
                    Circle().fill(palette.surface)
                    Image(systemName: symbol)
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(palette.text)
                }
                .frame(width: 52, height: 52)

                Text(title)
                    .font(Typo.label(11.5))
                    .foregroundColor(palette.text2)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct SectionHeader: View {
    let title: String
    let palette: Palette
    var actionTitle: String? = nil
    var action: (() -> Void)? = nil

    var body: some View {
        HStack {
            Text(title)
                .font(Typo.headline(18))
                .foregroundColor(palette.text)
            Spacer()
            if let actionTitle = actionTitle, let action = action {
                Button(action: action) {
                    Text(actionTitle)
                        .font(Typo.label(12))
                        .foregroundColor(palette.text2)
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
    }
}

struct TransactionRow: View {
    let txn: Txn
    let currency: String
    let palette: Palette

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle().fill(palette.surface)
                Image(systemName: txn.symbol)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(palette.text)
            }
            .frame(width: 42, height: 42)

            VStack(alignment: .leading, spacing: 2) {
                Text(txn.merchant)
                    .font(Typo.label(15))
                    .foregroundColor(palette.text)
                    .lineLimit(1)
                Text("\(relativeDayLabel(txn.date)) · \(txn.note)")
                    .font(Typo.body(12))
                    .foregroundColor(palette.text2)
                    .lineLimit(1)
            }

            Spacer(minLength: 8)

            Text(Money.formatSigned(txn.amount, currency: currency))
                .font(Typo.bold(14))
                .foregroundColor(txn.isIncoming ? palette.green : palette.text)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .padding(.vertical, 9)
        .contentShape(Rectangle())
    }
}

struct WalletCard: View {
    let wallet: Wallet
    let palette: Palette

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 7) {
                FlagBadge(currency: wallet.currency, size: 18)
                Text(wallet.currency)
                    .font(Typo.label(12))
                    .foregroundColor(palette.text2)
            }

            Spacer(minLength: 0)

            Text(Money.format(wallet.balance, currency: wallet.currency))
                .font(Typo.headline(17))
                .foregroundColor(palette.text)
                .lineLimit(1)
                .minimumScaleFactor(0.6)

            Text(wallet.name)
                .font(Typo.body(11))
                .foregroundColor(palette.text2)
                .lineLimit(1)
        }
        .padding(14)
        .frame(width: 158, height: 100, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [palette.surface2.opacity(0.9), palette.surface],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .strokeBorder(palette.isDark ? Color.white.opacity(0.05) : Color.black.opacity(0.04), lineWidth: 0.6)
        )
    }
}

struct ChipMark: View {
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 4.5, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [Color(hex: 0xF6E8BE), Color(hex: 0xD8BC78), Color(hex: 0xB8934A), Color(hex: 0xEBD9A8)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )

            VStack(spacing: 3) {
                Capsule().fill(Color.black.opacity(0.20)).frame(height: 0.7)
                Capsule().fill(Color.black.opacity(0.20)).frame(height: 0.7)
                Capsule().fill(Color.black.opacity(0.20)).frame(height: 0.7)
            }
            .padding(.horizontal, 6)

            HStack(spacing: 4) {
                Capsule().fill(Color.black.opacity(0.20)).frame(width: 0.7)
                Capsule().fill(Color.black.opacity(0.20)).frame(width: 0.7)
            }
            .padding(.vertical, 6)

            RoundedRectangle(cornerRadius: 1.2, style: .continuous)
                .fill(Color.black.opacity(0.10))
                .frame(width: 12, height: 8)
        }
        .frame(width: 40, height: 30)
        .overlay(
            RoundedRectangle(cornerRadius: 4.5, style: .continuous)
                .strokeBorder(
                    LinearGradient(
                        colors: [Color.white.opacity(0.55), Color.white.opacity(0.12)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 0.6
                )
        )
        .shadow(color: Color.black.opacity(0.25), radius: 3, x: 0, y: 1)
    }
}

struct ContactlessMark: View {
    var body: some View {
        ZStack {
            ForEach(0..<3, id: \.self) { index in
                Path { path in
                    let radius = CGFloat(7 + index * 5)
                    path.addArc(
                        center: CGPoint(x: 2, y: 14),
                        radius: radius,
                        startAngle: .degrees(-52),
                        endAngle: .degrees(52),
                        clockwise: false
                    )
                }
                .stroke(
                    Color.white.opacity(0.85 - Double(index) * 0.2),
                    style: StrokeStyle(lineWidth: 1.4, lineCap: .round)
                )
            }
        }
        .frame(width: 22, height: 28)
    }
}

struct CardArtView: View {
    var name: String
    var last4: String = "4291"
    var frozen: Bool = false

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(Color(hex: 0x08080A))

            LinearGradient(
                colors: [Color.white.opacity(0.10), Color.white.opacity(0.02), Color.clear],
                startPoint: .topLeading,
                endPoint: .center
            )

            RadialGradient(
                colors: [Color.white.opacity(0.05), Color.clear],
                center: .topTrailing,
                startRadius: 0,
                endRadius: 220
            )

            Image("HeroGrain")
                .resizable(resizingMode: .tile)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .opacity(0.5)
                .blendMode(.overlay)

            VStack(alignment: .leading, spacing: 0) {
                HStack(alignment: .top) {
                    Image("RevolutWordmark")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 88)
                    Spacer()
                    Image("Contactless")
                        .renderingMode(.template)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 20)
                        .foregroundColor(.white.opacity(0.72))
                }

                Spacer()

                HStack(alignment: .center) {
                    ChipMark()
                    Spacer()
                    Image("VisaWordmark")
                        .renderingMode(.template)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 46)
                        .foregroundColor(.white.opacity(0.78))
                }

                Spacer()

                Text("••••  \(last4)")
                    .font(Typo.label(15))
                    .tracking(1.6)
                    .foregroundColor(.white.opacity(0.8))

                Text(name.uppercased())
                    .font(Typo.label(10))
                    .tracking(1.4)
                    .foregroundColor(.white.opacity(0.4))
                    .padding(.top, 5)
                    .lineLimit(1)
            }
            .padding(18)

            if frozen {
                Image("FrozenLayer")
                    .resizable()
                    .scaledToFill()
                    .opacity(0.5)
                    .blendMode(.screen)

                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(Color.black.opacity(0.28))

                VStack(spacing: 8) {
                    Image(systemName: "snowflake")
                        .font(.system(size: 26, weight: .light))
                    Text("Karta zamrożona")
                        .font(Typo.label(11))
                }
                .foregroundColor(.white.opacity(0.95))
            }
        }
        .frame(height: 210)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .strokeBorder(
                    LinearGradient(
                        colors: [Color.white.opacity(0.18), Color.white.opacity(0.03)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 0.8
                )
        )
        .shadow(color: Color.black.opacity(0.55), radius: 26, x: 0, y: 16)
    }
}

struct Sparkline: View {
    var values: [Double]
    var color: Color
    var fill: Bool = true

    var body: some View {
        GeometryReader { geo in
            let points = self.points(in: geo.size)
            ZStack {
                if fill, points.count > 1 {
                    Path { path in
                        path.move(to: CGPoint(x: 0, y: geo.size.height))
                        for point in points { path.addLine(to: point) }
                        path.addLine(to: CGPoint(x: geo.size.width, y: geo.size.height))
                        path.closeSubpath()
                    }
                    .fill(
                        LinearGradient(
                            colors: [color.opacity(0.20), color.opacity(0.0)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                }

                if points.count > 1 {
                    Path { path in
                        path.move(to: points[0])
                        for point in points.dropFirst() { path.addLine(to: point) }
                    }
                    .stroke(color, style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
                }
            }
        }
    }

    private func points(in size: CGSize) -> [CGPoint] {
        guard values.count > 1, let minValue = values.min(), let maxValue = values.max() else {
            return []
        }
        let range = max(maxValue - minValue, 0.0001)
        return values.enumerated().map { index, value in
            let x = size.width * CGFloat(index) / CGFloat(values.count - 1)
            let y = size.height - CGFloat((value - minValue) / range) * size.height
            return CGPoint(x: x, y: y)
        }
    }
}

struct TrendChip: View {
    let text: String
    let positive: Bool
    let palette: Palette

    var body: some View {
        Text(text)
            .font(Typo.label(11))
            .foregroundColor(positive ? palette.green : palette.red)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background((positive ? palette.green : palette.red).opacity(0.12), in: Capsule())
    }
}

struct DemoChip: View {
    var body: some View {
        Text("DEMO")
            .font(Typo.bold(9))
            .foregroundColor(.white)
            .padding(.horizontal, 6)
            .padding(.vertical, 3)
            .background(Brand.blue, in: Capsule())
    }
}

struct DividerLine: View {
    let palette: Palette
    var body: some View {
        Rectangle()
            .fill(palette.sep)
            .frame(height: 0.5)
    }
}

struct Grabber: View {
    let palette: Palette
    var body: some View {
        Capsule()
            .fill(palette.text3.opacity(0.45))
            .frame(width: 36, height: 5)
    }
}

struct GlassCloseButton: View {
    let palette: Palette
    var size: CGFloat = 30
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                Circle().fill(.ultraThinMaterial)
                Circle()
                    .strokeBorder(
                        palette.isDark ? Color.white.opacity(0.14) : Color.black.opacity(0.06),
                        lineWidth: 0.6
                    )
                Image(systemName: "xmark")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(palette.text2)
            }
            .frame(width: size, height: size)
        }
        .buttonStyle(PlainButtonStyle())
    }
}
