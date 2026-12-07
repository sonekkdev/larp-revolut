import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var state: LarpState
    @Environment(\.colorScheme) private var scheme

    var openLarp: () -> Void
    var openProfile: () -> Void

    @State private var selectedTxn: Txn?
    @State private var showAllTransactions = false
    @State private var showCard = ProcessInfo.processInfo.arguments.contains("-LarpShowCard")

    private var palette: Palette { Palette(scheme: scheme) }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 22) {
                topBar
                hero
                cardsBlock
                    .padding(.bottom, 10)
                accountsBlock
                transactionsBlock
            }
            .padding(.horizontal, 16)
            .padding(.top, 6)
            .padding(.bottom, 28)
        }
        .background(palette.bg)
        .sheet(item: $selectedTxn) { txn in
            TransactionDetailView(txn: txn, currency: state.primaryCurrency)
        }
        .sheet(isPresented: $showAllTransactions) {
            AllTransactionsView()
        }
        .sheet(isPresented: $showCard) {
            CardSheet()
        }
    }

    // MARK: - Top bar

    private var topBar: some View {
        HStack(spacing: 10) {
            Button(action: openProfile) {
                AvatarView(initials: state.data.persona.initials, size: 34)
            }
            .buttonStyle(PlainButtonStyle())

            VStack(alignment: .leading, spacing: 1) {
                Text("Prywatne")
                    .font(Typo.label(15))
                    .foregroundColor(palette.text)
                Text("Plan \(state.data.persona.plan)")
                    .font(Typo.body(11))
                    .foregroundColor(palette.text2)
            }

            Spacer()

            CircleIcon(symbol: "ellipsis", size: 34, palette: palette, action: openProfile)
            CircleIcon(symbol: "bell", size: 34, palette: palette, action: openProfile)
        }
        .padding(.horizontal, 4)
    }

    // MARK: - Hero

    private var hero: some View {
        ZStack(alignment: .bottom) {
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [Color(hex: 0x04070D), Color(hex: 0x020409), Color(hex: 0x010203)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )

            LinearGradient(
                colors: [Color.white.opacity(0.05), Color.white.opacity(0.0)],
                startPoint: .topLeading,
                endPoint: .center
            )

            RadialGradient(
                colors: [Color(hex: 0x2F6BFF).opacity(0.30), Color(hex: 0x2F6BFF).opacity(0.0)],
                center: UnitPoint(x: 0.50, y: 0.44),
                startRadius: 0,
                endRadius: 290
            )

            RadialGradient(
                colors: [Color(hex: 0x6D5BFF).opacity(0.10), Color(hex: 0x6D5BFF).opacity(0.0)],
                center: UnitPoint(x: 0.92, y: 0.02),
                startRadius: 0,
                endRadius: 240
            )

            RadialGradient(
                colors: [Color(hex: 0x22D3EE).opacity(0.06), Color(hex: 0x22D3EE).opacity(0.0)],
                center: UnitPoint(x: 0.08, y: 0.92),
                startRadius: 0,
                endRadius: 220
            )

            LinearGradient(
                colors: [Color.clear, Color.black.opacity(0.50)],
                startPoint: UnitPoint(x: 0.5, y: 0.26),
                endPoint: .bottom
            )

            Image("HeroGrain")
                .resizable(resizingMode: .tile)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .opacity(0.55)
                .blendMode(.overlay)

            VStack(spacing: 4) {
                Text("Prywatne · \(state.primaryCurrency)")
                    .font(Typo.body(13))
                    .foregroundColor(.white.opacity(0.62))

                balanceText
                    .contentShape(Rectangle())
                    .onTapGesture(count: 3, perform: openLarp)

                Button(action: openLarp) {
                    Text("Konta")
                        .font(Typo.label(12.5))
                        .foregroundColor(.white)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 7)
                        .glassPill(strokeOpacity: 0.26)
                }
                .buttonStyle(PlainButtonStyle())
                .padding(.top, 8)
            }
            .padding(.bottom, 92)

            HStack(spacing: 0) {
                heroAction("plus", "Doładuj", openLarp)
                heroAction("arrow.left.arrow.right", "Przenieś", openLarp)
                heroAction("info.circle", "Info", openLarp)
                heroAction("ellipsis", "Więcej", openProfile)
            }
            .padding(.horizontal, 12)
            .padding(.bottom, 16)
        }
        .frame(height: 356)
        .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .strokeBorder(
                    LinearGradient(
                        colors: [Color.white.opacity(0.16), Color.white.opacity(0.02)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 0.8
                )
        )
        .shadow(color: Color.black.opacity(0.45), radius: 30, x: 0, y: 18)
    }

    private var balanceText: some View {
        Group {
            if state.data.hideBalance {
                Text("••••••")
                    .font(Typo.display(50))
                    .foregroundColor(.white)
                    .shadow(color: Color.black.opacity(0.28), radius: 14, x: 0, y: 6)
            } else {
                HStack(alignment: .firstTextBaseline, spacing: 1) {
                    Text(balanceParts.0)
                        .font(Typo.display(50))
                    Text(balanceParts.1)
                        .font(Typo.display(24))
                        .opacity(0.85)
                }
                .foregroundColor(.white)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .shadow(color: Color.black.opacity(0.28), radius: 14, x: 0, y: 6)
            }
        }
    }

    private var balanceParts: (String, String) {
        let text = Money.format(state.primary.balance, currency: state.primaryCurrency)
        guard let dot = text.lastIndex(of: ",") else { return (text, "") }
        return (String(text[..<dot]), String(text[dot...]))
    }

    private func heroAction(_ symbol: String, _ title: String, _ action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 8) {
                ZStack {
                    GlassCircleBackground(strokeOpacity: 0.26)
                    Image(systemName: symbol)
                        .font(.system(size: 19, weight: .semibold))
                        .foregroundColor(.white)
                }
                .frame(width: 54, height: 54)
                .shadow(color: Color.black.opacity(0.25), radius: 12, x: 0, y: 6)

                Text(title)
                    .font(Typo.label(11.5))
                    .foregroundColor(.white.opacity(0.85))
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(PlainButtonStyle())
    }

    // MARK: - Accounts

    private var accountsBlock: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionHeader(title: "Konta", palette: palette, actionTitle: "Wszystkie", action: openLarp)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(state.data.wallets) { wallet in
                        Button(action: openLarp) {
                            WalletCard(wallet: wallet, palette: palette)
                        }
                        .buttonStyle(PlainButtonStyle())
                    }

                    Button(action: openLarp) {
                        VStack(spacing: 8) {
                            Image(systemName: "plus")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(palette.text2)
                            Text("Dodaj konto")
                                .font(Typo.label(11))
                                .foregroundColor(palette.text2)
                        }
                        .frame(width: 110, height: 100)
                        .background(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .strokeBorder(palette.sep, style: StrokeStyle(lineWidth: 1.5, dash: [5, 4]))
                        )
                    }
                    .buttonStyle(PlainButtonStyle())
                }
                .padding(.vertical, 2)
            }
        }
    }

    // MARK: - Cards

    private var cardsBlock: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionHeader(
                title: "Karty",
                palette: palette,
                actionTitle: "Zarządzaj",
                action: { showCard = true }
            )

            Button(action: { showCard = true }) {
                ZStack {
                    RoundedRectangle(cornerRadius: 60, style: .continuous)
                        .fill(Color(hex: 0x2F6BFF).opacity(0.16))
                        .blur(radius: 42)
                        .padding(.horizontal, 34)
                        .offset(y: 14)

                    CardArtView(name: state.data.persona.fullName)
                }
            }
            .buttonStyle(PlainButtonStyle())
        }
    }

    // MARK: - Transactions

    private var transactionsBlock: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionHeader(
                title: "Transakcje",
                palette: palette,
                actionTitle: "Wszystkie",
                action: { showAllTransactions = true }
            )

            VStack(spacing: 0) {
                ForEach(transactionPreview, id: \.element.id) { item in
                    Button {
                        selectedTxn = item.element
                    } label: {
                        TransactionRow(txn: item.element, currency: state.primaryCurrency, palette: palette)
                            .padding(.horizontal, 14)
                    }
                    .buttonStyle(PlainButtonStyle())

                    if item.offset < transactionPreview.count - 1 {
                        DividerLine(palette: palette)
                            .padding(.leading, 68)
                    }
                }

                DividerLine(palette: palette)

                Button(action: { showAllTransactions = true }) {
                    Text("Wszystkie")
                        .font(Typo.label(13))
                        .foregroundColor(palette.text)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                }
                .buttonStyle(PlainButtonStyle())
            }
            .background(palette.surface, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        }
    }

    private var transactionPreview: [(offset: Int, element: Txn)] {
        Array(state.data.transactions.prefix(6).enumerated())
    }
}
