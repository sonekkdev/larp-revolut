import SwiftUI

struct InvestView: View {
    @Environment(\.colorScheme) private var scheme
    @State private var range = 1
    @State private var showDemoAlert = false

    private var palette: Palette { Palette(scheme: scheme) }

    private let series: [[Double]] = [
        [30, 28, 33, 31, 36, 34, 39, 41, 38, 44, 46, 43, 48, 52, 50, 55, 57, 54, 60, 63, 61, 67, 70, 68, 74, 78, 75, 82, 85, 88],
        [40, 42, 39, 45, 44, 48, 46, 52, 50, 49, 55, 58, 56, 61, 59, 64, 62, 67, 65, 70, 72, 69, 74, 78, 76, 81, 79, 84, 82, 88],
        [60, 55, 58, 54, 62, 59, 64, 61, 68, 65, 63, 70, 67, 72, 69, 76, 73, 78, 75, 80, 77, 84, 81, 86, 83, 90, 87, 92, 89, 95]
    ]

    private let holdings: [(String, String, String, Color, String, Double)] = [
        ("AAPL", "Apple", "12 akcji", Color(hex: 0x1C1C1E), "12 064,50 zł", 1.24),
        ("TSLA", "Tesla", "8 akcji", Color(hex: 0xE82127), "9 402,00 zł", -0.86),
        ("VUSA", "Vanguard S&P 500", "24 akcje", Color(hex: 0x8B1E3F), "10 600,75 zł", 0.62),
        ("NVDA", "Nvidia", "4 akcje", Color(hex: 0x76B900), "8 200,00 zł", 3.18)
    ]

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 20) {
                header
                hero
                holdingsBlock
                disclaimer
            }
            .padding(.horizontal, 16)
            .padding(.top, 10)
            .padding(.bottom, 28)
        }
        .background(palette.bg)
        .alert("Demo portfel", isPresented: $showDemoAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Handel jest wyłączony w wersji LARP. Ceny są fikcyjne.")
        }
    }

    private var header: some View {
        HStack(alignment: .center) {
            Text("Inwestycje")
                .font(Typo.headline(30))
                .foregroundColor(palette.text)
            DemoChip()
            Spacer()
            CircleIcon(symbol: "chart.line.uptrend.xyaxis", size: 34, palette: palette) {
                showDemoAlert = true
            }
        }
    }

    private var hero: some View {
        VStack(spacing: 14) {
            VStack(spacing: 4) {
                Text("Kapitał zagrożony")
                    .font(Typo.body(12))
                    .foregroundColor(.white.opacity(0.65))

                HStack(alignment: .firstTextBaseline, spacing: 1) {
                    Text("40 267")
                        .font(Typo.display(44))
                    Text(",25 zł")
                        .font(Typo.display(22))
                        .opacity(0.85)
                }
                .foregroundColor(.white)
                .lineLimit(1)
                .minimumScaleFactor(0.6)

                TrendChip(text: "+2,52% dziś", positive: true, palette: Palette(scheme: .dark))
            }
            .padding(.top, 20)

            Sparkline(values: series[min(range, series.count - 1)], color: Color(hex: 0x6EE7F9), fill: true)
                .frame(height: 74)
                .padding(.horizontal, 18)

            HStack(spacing: 6) {
                ForEach(Array(["1D", "1T", "1M", "1R", "Wsz"].enumerated()), id: \.offset) { item in
                    Button {
                        range = item.offset
                    } label: {
                        Text(item.element)
                            .font(Typo.label(11))
                            .foregroundColor(range == item.offset ? .black : .white.opacity(0.75))
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(range == item.offset ? Color.white : Color.white.opacity(0.10), in: Capsule())
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }

            HStack(spacing: 0) {
                action("arrow.up.right", "Handluj")
                action("plus", "Doładuj")
                action("arrow.down", "Wypłać")
                action("ellipsis", "Więcej")
            }
            .padding(.top, 2)
        }
        .padding(.horizontal, 14)
        .padding(.bottom, 18)
        .background(
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [Color(hex: 0x0E7490), Color(hex: 0x0B1F2A), Color(hex: 0x05090C)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        )
    }

    private func action(_ symbol: String, _ title: String) -> some View {
        Button {
            showDemoAlert = true
        } label: {
            VStack(spacing: 7) {
                ZStack {
                    GlassCircleBackground(strokeOpacity: 0.24)
                    Image(systemName: symbol)
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(.white)
                }
                .frame(width: 48, height: 48)

                Text(title)
                    .font(Typo.label(10.5))
                    .foregroundColor(.white.opacity(0.8))
            }
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(PlainButtonStyle())
    }

    private var holdingsBlock: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Twoje pozycje")
                .font(Typo.headline(18))
                .foregroundColor(palette.text)

            VStack(spacing: 0) {
                ForEach(Array(holdings.enumerated()), id: \.offset) { item in
                    HStack(spacing: 12) {
                        ZStack {
                            Circle().fill(item.element.3)
                            Text(String(item.element.1.prefix(1)))
                                .font(Typo.bold(13))
                                .foregroundColor(.white)
                        }
                        .frame(width: 38, height: 38)

                        VStack(alignment: .leading, spacing: 2) {
                            Text(item.element.1)
                                .font(Typo.label(14))
                                .foregroundColor(palette.text)
                            Text(item.element.2)
                                .font(Typo.body(11))
                                .foregroundColor(palette.text2)
                        }

                        Spacer()

                        VStack(alignment: .trailing, spacing: 2) {
                            Text(item.element.4)
                                .font(Typo.label(14))
                                .foregroundColor(palette.text)
                            Text(percentText(item.element.5))
                                .font(Typo.label(11))
                                .foregroundColor(item.element.5 >= 0 ? palette.green : palette.red)
                        }
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 13)

                    if item.offset < holdings.count - 1 {
                        DividerLine(palette: palette)
                            .padding(.leading, 64)
                    }
                }
            }
            .background(palette.surface, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        }
    }

    private var disclaimer: some View {
        Text("Ceny są fikcyjne i generowane lokalnie. Żadne zlecenie nie zostanie złożone.")
            .font(Typo.body(10))
            .foregroundColor(palette.text3)
    }

    private func percentText(_ value: Double) -> String {
        String(format: "%@%.2f%%", value >= 0 ? "+" : "", value)
            .replacingOccurrences(of: ".", with: ",")
    }
}
