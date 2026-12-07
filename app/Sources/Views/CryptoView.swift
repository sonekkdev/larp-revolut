import SwiftUI

struct CryptoView: View {
    @Environment(\.colorScheme) private var scheme
    @State private var showDemoAlert = false

    private var palette: Palette { Palette(scheme: scheme) }

    private let coins: [(String, String, String, Double, [Double])] = [
        ("BTC", "Bitcoin", "268 450,20 zł", 2.14, [20, 24, 22, 27, 25, 30, 28, 33, 31, 36, 40, 38, 43]),
        ("ETH", "Ethereum", "14 320,80 zł", 1.02, [30, 28, 31, 29, 34, 32, 36, 35, 39, 37, 41, 44, 42]),
        ("SOL", "Solana", "740,50 zł", -0.74, [28, 32, 30, 27, 29, 25, 27, 24, 26, 23, 25, 22, 24]),
        ("XRP", "XRP", "2,68 zł", 0.36, [12, 13, 12, 14, 13, 15, 14, 16, 15, 17, 16, 18, 17])
    ]

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 20) {
                header
                hero
                coinsBlock
                disclaimer
            }
            .padding(.horizontal, 16)
            .padding(.top, 10)
            .padding(.bottom, 28)
        }
        .background(palette.bg)
        .alert("Demo rynek", isPresented: $showDemoAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Ceny są generowane lokalnie na potrzeby wersji LARP.")
        }
    }

    private var header: some View {
        HStack {
            Text("Krypto")
                .font(Typo.headline(30))
                .foregroundColor(palette.text)
            DemoChip()
            Spacer()
        }
    }

    private var hero: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Portfel")
                .font(Typo.body(12))
                .foregroundColor(.white.opacity(0.65))

            HStack(alignment: .firstTextBaseline, spacing: 1) {
                Text("15 120")
                    .font(Typo.display(40))
                Text(",40 zł")
                    .font(Typo.display(20))
                    .opacity(0.85)
            }
            .foregroundColor(.white)

            HStack(spacing: 6) {
                Image(systemName: "arrow.up.right")
                    .font(.system(size: 9, weight: .bold))
                Text("+312,60 zł (2,13%) dziś")
                    .font(Typo.label(11))
            }
            .foregroundColor(palette.green)

            Sparkline(values: [20, 22, 21, 25, 24, 27, 26, 30, 29, 33, 31, 36, 35, 39], color: Color(hex: 0x9B8CFF))
                .frame(height: 54)
                .padding(.top, 4)
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [Color(hex: 0x3B2A7A), Color(hex: 0x120B2A), Color(hex: 0x05030B)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        )
    }

    private var coinsBlock: some View {
        VStack(spacing: 0) {
            ForEach(Array(coins.enumerated()), id: \.offset) { item in
                Button {
                    showDemoAlert = true
                } label: {
                    HStack(spacing: 12) {
                        ZStack {
                            Circle().fill(palette.surface2)
                            Text(item.element.0)
                                .font(Typo.bold(10))
                                .foregroundColor(palette.text)
                        }
                        .frame(width: 38, height: 38)

                        VStack(alignment: .leading, spacing: 2) {
                            Text(item.element.1)
                                .font(Typo.label(14))
                                .foregroundColor(palette.text)
                            Text(item.element.0)
                                .font(Typo.body(11))
                                .foregroundColor(palette.text2)
                        }

                        Spacer()

                        Sparkline(values: item.element.4, color: item.element.3 >= 0 ? palette.green : palette.red, fill: false)
                            .frame(width: 54, height: 24)

                        VStack(alignment: .trailing, spacing: 2) {
                            Text(item.element.2)
                                .font(Typo.label(13))
                                .foregroundColor(palette.text)
                            Text(percentText(item.element.3))
                                .font(Typo.label(10.5))
                                .foregroundColor(item.element.3 >= 0 ? palette.green : palette.red)
                        }
                        .frame(width: 92, alignment: .trailing)
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 13)
                }
                .buttonStyle(PlainButtonStyle())

                if item.offset < coins.count - 1 {
                    DividerLine(palette: palette)
                        .padding(.leading, 64)
                }
            }
        }
        .background(palette.surface, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
    }

    private var disclaimer: some View {
        Text("Fikcyjne salda. Bez kluczy, bez sieci.")
            .font(Typo.body(10))
            .foregroundColor(palette.text3)
    }

    private func percentText(_ value: Double) -> String {
        String(format: "%@%.2f%%", value >= 0 ? "+" : "", value)
            .replacingOccurrences(of: ".", with: ",")
    }
}
