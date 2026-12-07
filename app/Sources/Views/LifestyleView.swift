import SwiftUI

struct LifestyleView: View {
    @Environment(\.colorScheme) private var scheme
    @State private var showDemoAlert = false

    private var palette: Palette { Palette(scheme: scheme) }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 20) {
                header
                grid
                offers
                disclaimer
            }
            .padding(.horizontal, 16)
            .padding(.top, 10)
            .padding(.bottom, 28)
        }
        .background(palette.bg)
        .alert("Demo atrakcja", isPresented: $showDemoAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Rezerwacje i oferty są częścią wersji LARP.")
        }
    }

    private var header: some View {
        HStack {
            Text("Lifestyle")
                .font(Typo.headline(30))
                .foregroundColor(palette.text)
            DemoChip()
            Spacer()
        }
    }

    private var grid: some View {
        VStack(spacing: 10) {
            HStack(spacing: 10) {
                tile(
                    title: "Noclegi",
                    subtitle: "Hotele i apartamenty",
                    symbol: "bed.double.fill",
                    colors: [Color(hex: 0x164E63), Color(hex: 0x082F49)]
                )
                tile(
                    title: "Loty",
                    subtitle: "Szukaj i rezerwuj",
                    symbol: "airplane",
                    colors: [Color(hex: 0x3B2A7A), Color(hex: 0x1A1239)]
                )
            }

            HStack(spacing: 10) {
                tile(
                    title: "Atrakcje",
                    subtitle: "Wycieczki i bilety",
                    symbol: "ticket.fill",
                    colors: [Color(hex: 0x7C2D12), Color(hex: 0x3B150A)]
                )
                tile(
                    title: "eSIM",
                    subtitle: "Internet za granicą",
                    symbol: "simcard.fill",
                    colors: [Color(hex: 0x14532D), Color(hex: 0x052E16)]
                )
            }
        }
    }

    private func tile(title: String, subtitle: String, symbol: String, colors: [Color]) -> some View {
        Button {
            showDemoAlert = true
        } label: {
            VStack(alignment: .leading, spacing: 0) {
                Image(systemName: symbol)
                    .font(.system(size: 22, weight: .medium))
                    .foregroundColor(.white.opacity(0.9))

                Spacer()

                Text(title)
                    .font(Typo.headline(17))
                    .foregroundColor(.white)
                Text(subtitle)
                    .font(Typo.body(11))
                    .foregroundColor(.white.opacity(0.6))
            }
            .padding(16)
            .frame(maxWidth: .infinity, minHeight: 132, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: colors,
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            )
        }
        .buttonStyle(PlainButtonStyle())
    }

    private var offers: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Oferty")
                .font(Typo.headline(18))
                .foregroundColor(palette.text)

            VStack(spacing: 0) {
                offerRow("percent", "10% zwrotu na podróże", "Do 31 gru")
                DividerLine(palette: palette).padding(.leading, 60)
                offerRow("gift", "Bonus RevPoints", "2x punkty w tym tygodniu")
                DividerLine(palette: palette).padding(.leading, 60)
                offerRow("music.note", "Przedsprzedaż festiwalowa", "Tylko dla członków")
            }
            .background(palette.surface, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        }
    }

    private func offerRow(_ symbol: String, _ title: String, _ subtitle: String) -> some View {
        Button {
            showDemoAlert = true
        } label: {
            HStack(spacing: 12) {
                ZStack {
                    Circle().fill(palette.surface2)
                    Image(systemName: symbol)
                        .font(.system(size: 15, weight: .medium))
                        .foregroundColor(palette.text)
                }
                .frame(width: 36, height: 36)

                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(Typo.label(14))
                        .foregroundColor(palette.text)
                    Text(subtitle)
                        .font(Typo.body(11))
                        .foregroundColor(palette.text2)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(palette.text3)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 13)
        }
        .buttonStyle(PlainButtonStyle())
    }

    private var disclaimer: some View {
        Text("Bez prawdziwych rezerwacji. Oferty są fikcyjne.")
            .font(Typo.body(10))
            .foregroundColor(palette.text3)
    }
}
