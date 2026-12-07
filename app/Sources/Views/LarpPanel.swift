import SwiftUI

struct LarpPanel: View {
    @Binding var isPresented: Bool

    @EnvironmentObject private var state: LarpState
    @Environment(\.colorScheme) private var scheme

    @State private var currency = "GBP"
    @State private var amountText = ""
    @State private var nameText = ""
    @State private var plan = "Metal"
    @State private var hideBalance = false

    @State private var merchant = ""
    @State private var txnAmount = ""
    @State private var txnIncoming = false

    @State private var savedFlash = false
    @FocusState private var amountFocused: Bool

    private var palette: Palette { Palette(scheme: scheme) }

    var body: some View {
        ZStack(alignment: .bottom) {
            Color.black.opacity(0.45)
                .ignoresSafeArea()
                .onTapGesture { close() }

            card
        }
        .onAppear(perform: syncFromState)
    }

    // MARK: - Card

    private var card: some View {
        VStack(spacing: 0) {
            Grabber(palette: palette)
                .padding(.top, 8)
                .padding(.bottom, 12)

            header

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 18) {
                    balanceSection
                    personaSection
                    optionsSection
                    transactionsSection
                    footerSection
                }
                .padding(.horizontal, 20)
                .padding(.top, 14)
                .padding(.bottom, 22)
            }
        }
        .frame(maxHeight: 630)
        .background(palette.elevated)
        .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
        .padding(.horizontal, 8)
        .padding(.bottom, 6)
        .shadow(color: Color.black.opacity(0.3), radius: 26, x: 0, y: 12)
    }

    private var header: some View {
        HStack(spacing: 8) {
            Text("LARP Controls")
                .font(Typo.headline(18))
                .foregroundColor(palette.text)
            DemoChip()
            Spacer()
            Button(action: close) {
                Image(systemName: "xmark")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(palette.text2)
                    .frame(width: 28, height: 28)
                    .background(palette.surface, in: Circle())
            }
            .buttonStyle(PlainButtonStyle())
        }
        .padding(.horizontal, 20)
    }

    // MARK: - Balance

    private var balanceSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Balance")
                .font(Typo.label(12))
                .foregroundColor(palette.text2)

            HStack(spacing: 8) {
                ForEach(Money.currencies, id: \.self) { code in
                    Button {
                        currency = code
                        syncAmount()
                    } label: {
                        Text(code)
                            .font(Typo.label(12))
                            .foregroundColor(currency == code ? palette.inverse : palette.text)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 7)
                            .background(
                                currency == code ? palette.text : palette.surface,
                                in: Capsule()
                            )
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }

            HStack(spacing: 4) {
                Text(Money.symbol(currency))
                    .font(Typo.display(30))
                    .foregroundColor(palette.text)

                TextField("0.00", text: $amountText)
                    .font(Typo.display(30))
                    .keyboardType(.decimalPad)
                    .foregroundColor(palette.text)
                    .focused($amountFocused)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(palette.surface, in: RoundedRectangle(cornerRadius: 14, style: .continuous))

            HStack(spacing: 8) {
                chip("+100") { bump(100) }
                chip("+1K") { bump(1_000) }
                chip("+10K") { bump(10_000) }
                chip("Zero") { amountText = "0.00" }

                Spacer()

                Button(action: apply) {
                    Text(savedFlash ? "Saved" : "Apply")
                        .font(Typo.bold(12))
                        .foregroundColor(palette.inverse)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(palette.text, in: Capsule())
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
    }

    private func chip(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(Typo.label(11))
                .foregroundColor(palette.text)
                .padding(.horizontal, 10)
                .padding(.vertical, 7)
                .background(palette.surface2, in: Capsule())
        }
        .buttonStyle(PlainButtonStyle())
    }

    // MARK: - Persona

    private var personaSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Persona")
                .font(Typo.label(12))
                .foregroundColor(palette.text2)

            HStack {
                TextField("Full name", text: $nameText)
                    .font(Typo.label(14))
                    .foregroundColor(palette.text)
                    .disableAutocorrection(true)

                Menu {
                    ForEach(["Standard", "Plus", "Premium", "Metal"], id: \.self) { option in
                        Button(option) { plan = option }
                    }
                } label: {
                    HStack(spacing: 4) {
                        Text(plan)
                            .font(Typo.label(12))
                            .foregroundColor(palette.text)
                        Image(systemName: "chevron.down")
                            .font(.system(size: 9, weight: .bold))
                            .foregroundColor(palette.text2)
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(palette.surface2, in: Capsule())
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(palette.surface, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
    }

    // MARK: - Options

    private var optionsSection: some View {
        Toggle(isOn: $hideBalance) {
            Text("Hide balance on home")
                .font(Typo.label(13))
                .foregroundColor(palette.text)
        }
        .toggleStyle(SwitchToggleStyle(tint: Brand.blue))
        .onChange(of: hideBalance) { value in
            state.data.hideBalance = value
        }
    }

    // MARK: - Transactions

    private var transactionsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Add transaction")
                .font(Typo.label(12))
                .foregroundColor(palette.text2)

            HStack(spacing: 8) {
                TextField("Merchant", text: $merchant)
                    .font(Typo.label(13))
                    .foregroundColor(palette.text)
                    .disableAutocorrection(true)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 9)
                    .background(palette.surface, in: RoundedRectangle(cornerRadius: 10, style: .continuous))

                TextField("0.00", text: $txnAmount)
                    .font(Typo.label(13))
                    .keyboardType(.decimalPad)
                    .foregroundColor(palette.text)
                    .frame(width: 70)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 9)
                    .background(palette.surface, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
            }

            HStack(spacing: 10) {
                Toggle(isOn: $txnIncoming) {
                    Text("Incoming")
                        .font(Typo.label(12))
                        .foregroundColor(palette.text2)
                }
                .toggleStyle(SwitchToggleStyle(tint: Brand.blue))

                Button(action: addTransaction) {
                    Text("Add")
                        .font(Typo.bold(12))
                        .foregroundColor(palette.inverse)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(palette.text, in: Capsule())
                }
                .buttonStyle(PlainButtonStyle())
            }

            ForEach(Array(state.data.transactions.prefix(4))) { txn in
                HStack(spacing: 8) {
                    Image(systemName: txn.symbol)
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(palette.text2)
                        .frame(width: 16)
                    Text(txn.merchant)
                        .font(Typo.label(12))
                        .foregroundColor(palette.text)
                        .lineLimit(1)
                    Spacer()
                    Text(Money.formatSigned(txn.amount, currency: state.primaryCurrency))
                        .font(Typo.bold(11))
                        .foregroundColor(txn.isIncoming ? palette.green : palette.text2)
                    Button {
                        state.deleteTransaction(txn.id)
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 9, weight: .bold))
                            .foregroundColor(palette.text3)
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }
        }
    }

    // MARK: - Footer

    private var footerSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            DividerLine(palette: palette)

            Button {
                state.reset()
                syncFromState()
                flashSaved()
            } label: {
                Text("Reset demo data")
                    .font(Typo.label(13))
                    .foregroundColor(palette.red)
            }
            .buttonStyle(PlainButtonStyle())

            Text("Offline build · no accounts, no network")
                .font(Typo.body(10))
                .foregroundColor(palette.text3)
        }
    }

    // MARK: - Actions

    private func syncFromState() {
        currency = state.primaryCurrency
        nameText = state.data.persona.fullName
        plan = state.data.persona.plan
        hideBalance = state.data.hideBalance
        syncAmount()
    }

    private func syncAmount() {
        let balance = state.wallet(currency)?.balance ?? 0
        amountText = String(format: "%.2f", balance)
    }

    private func bump(_ value: Double) {
        let current = Double(amountText.replacingOccurrences(of: ",", with: ".")) ?? 0
        amountText = String(format: "%.2f", current + value)
    }

    private func apply() {
        let value = Double(amountText.replacingOccurrences(of: ",", with: ".")) ?? 0
        state.setBalance(value, currency: currency)
        state.updatePersona(name: nameText, plan: plan)
        state.data.hideBalance = hideBalance
        amountFocused = false
        flashSaved()
    }

    private func addTransaction() {
        guard
            !merchant.isEmpty,
            let value = Double(txnAmount.replacingOccurrences(of: ",", with: ".")),
            value > 0
        else { return }

        state.addTransaction(
            merchant: merchant,
            note: txnIncoming ? "Money received" : "Card payment",
            amount: txnIncoming ? value : -value,
            symbol: txnIncoming ? "arrow.down.left" : "creditcard.fill"
        )

        merchant = ""
        txnAmount = ""
        txnIncoming = false
    }

    private func flashSaved() {
        savedFlash = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
            savedFlash = false
        }
    }

    private func close() {
        amountFocused = false
        withAnimation(.easeInOut(duration: 0.2)) {
            isPresented = false
        }
    }
}
