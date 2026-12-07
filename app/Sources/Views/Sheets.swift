import SwiftUI

// MARK: - Transaction detail

struct TransactionDetailView: View {
    let txn: Txn
    let currency: String

    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var scheme

    private var palette: Palette { Palette(scheme: scheme) }

    var body: some View {
        VStack(spacing: 0) {
            Grabber(palette: palette)
                .padding(.top, 8)
                .padding(.bottom, 14)

            HStack {
                Text("Transaction")
                    .font(Typo.headline(18))
                    .foregroundColor(palette.text)
                Spacer()
                closeButton
            }
            .padding(.horizontal, 20)

            VStack(spacing: 14) {
                ZStack {
                    Circle().fill(palette.surface)
                    Image(systemName: txn.symbol)
                        .font(.system(size: 26, weight: .medium))
                        .foregroundColor(palette.text)
                }
                .frame(width: 64, height: 64)

                Text(Money.formatSigned(txn.amount, currency: currency))
                    .font(Typo.display(40))
                    .foregroundColor(txn.isIncoming ? palette.green : palette.text)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)

                Text(txn.merchant)
                    .font(Typo.label(16))
                    .foregroundColor(palette.text)

                Text(dateText)
                    .font(Typo.body(12))
                    .foregroundColor(palette.text2)
            }
            .padding(.top, 22)

            VStack(spacing: 0) {
                detailRow("Status", "Completed", valueColor: palette.green)
                DividerLine(palette: palette)
                detailRow("Category", txn.note, valueColor: palette.text)
                DividerLine(palette: palette)
                detailRow("Account", "Personal · \(currency)", valueColor: palette.text)
                DividerLine(palette: palette)
                detailRow("Reference", String(txn.id.uuidString.prefix(8)).uppercased(), valueColor: palette.text)
            }
            .background(palette.surface, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            .padding(.horizontal, 20)
            .padding(.top, 26)

            Text("Demo data · LARP build")
                .font(Typo.body(10))
                .foregroundColor(palette.text3)
                .padding(.top, 16)

            Spacer(minLength: 12)
        }
        .background(palette.bg.ignoresSafeArea())
    }

    private var dateText: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "d MMM yyyy, HH:mm"
        return formatter.string(from: txn.date)
    }

    private func detailRow(_ title: String, _ value: String, valueColor: Color) -> some View {
        HStack {
            Text(title)
                .font(Typo.body(13))
                .foregroundColor(palette.text2)
            Spacer()
            Text(value)
                .font(Typo.label(13))
                .foregroundColor(valueColor)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
    }

    private var closeButton: some View {
        Button {
            dismiss()
        } label: {
            Image(systemName: "xmark")
                .font(.system(size: 12, weight: .bold))
                .foregroundColor(palette.text2)
                .frame(width: 30, height: 30)
                .background(palette.surface, in: Circle())
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - All transactions

struct AllTransactionsView: View {
    @EnvironmentObject private var state: LarpState
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var scheme

    private var palette: Palette { Palette(scheme: scheme) }

    var body: some View {
        VStack(spacing: 0) {
            Grabber(palette: palette)
                .padding(.top, 8)
                .padding(.bottom, 14)

            HStack {
                Text("Transactions")
                    .font(Typo.headline(20))
                    .foregroundColor(palette.text)
                Spacer()
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(palette.text2)
                        .frame(width: 30, height: 30)
                        .background(palette.surface, in: Circle())
                }
                .buttonStyle(PlainButtonStyle())
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 8)

            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    ForEach(Array(state.data.transactions.enumerated()), id: \.element.id) { item in
                        TransactionRow(
                            txn: item.element,
                            currency: state.primaryCurrency,
                            palette: palette
                        )
                        .padding(.horizontal, 16)

                        if item.offset < state.data.transactions.count - 1 {
                            DividerLine(palette: palette)
                                .padding(.leading, 70)
                        }
                    }
                }
                .background(palette.surface, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                .padding(.horizontal, 16)
                .padding(.bottom, 24)
            }
        }
        .background(palette.bg.ignoresSafeArea())
    }
}

// MARK: - Card

struct CardSheet: View {
    @EnvironmentObject private var state: LarpState
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var scheme

    @State private var frozen = false
    @State private var showAlert = false

    private var palette: Palette { Palette(scheme: scheme) }

    var body: some View {
        VStack(spacing: 0) {
            Grabber(palette: palette)
                .padding(.top, 8)
                .padding(.bottom, 14)

            HStack {
                Text("Card")
                    .font(Typo.headline(20))
                    .foregroundColor(palette.text)
                Spacer()
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(palette.text2)
                        .frame(width: 30, height: 30)
                        .background(palette.surface, in: Circle())
                }
                .buttonStyle(PlainButtonStyle())
            }
            .padding(.horizontal, 20)

            ScrollView(showsIndicators: false) {
                VStack(spacing: 18) {
                    CardArtView(name: state.data.persona.fullName, frozen: frozen)
                        .padding(.top, 16)

                    VStack(spacing: 0) {
                        Toggle(isOn: $frozen) {
                            HStack(spacing: 10) {
                                Image(systemName: "snowflake")
                                    .foregroundColor(palette.text)
                                Text("Freeze card")
                                    .font(Typo.label(14))
                                    .foregroundColor(palette.text)
                            }
                        }
                        .toggleStyle(SwitchToggleStyle(tint: Brand.blue))
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)

                        DividerLine(palette: palette)

                        cardRow("eye") { showAlert = true }
                        DividerLine(palette: palette)
                        cardRow("wallet.pass") { showAlert = true }
                        DividerLine(palette: palette)
                        cardRow("gearshape") { showAlert = true }
                    }
                    .background(palette.surface, in: RoundedRectangle(cornerRadius: 18, style: .continuous))

                    Text("Demo card · no real card details")
                        .font(Typo.body(10))
                        .foregroundColor(palette.text3)
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 24)
            }
        }
        .background(palette.bg.ignoresSafeArea())
        .alert("Demo card", isPresented: $showAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Card details are not available in the LARP build.")
        }
    }

    private func cardRow(_ symbol: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 10) {
                Image(systemName: symbol)
                    .frame(width: 20)
                    .foregroundColor(palette.text)
                Text(title(for: symbol))
                    .font(Typo.label(14))
                    .foregroundColor(palette.text)
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(palette.text3)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 15)
        }
        .buttonStyle(PlainButtonStyle())
    }

    private func title(for symbol: String) -> String {
        switch symbol {
        case "eye": return "Card details"
        case "wallet.pass": return "Add to Apple Wallet"
        default: return "Card settings"
        }
    }
}

// MARK: - Send money

struct SendSheet: View {
    @EnvironmentObject private var state: LarpState
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var scheme

    @State private var recipient = ""
    @State private var amount = ""
    @State private var sent = false
    @State private var showError = false

    private var palette: Palette { Palette(scheme: scheme) }

    var body: some View {
        VStack(spacing: 0) {
            Grabber(palette: palette)
                .padding(.top, 8)
                .padding(.bottom, 14)

            HStack {
                Text("Send money")
                    .font(Typo.headline(20))
                    .foregroundColor(palette.text)
                Spacer()
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(palette.text2)
                        .frame(width: 30, height: 30)
                        .background(palette.surface, in: Circle())
                }
                .buttonStyle(PlainButtonStyle())
            }
            .padding(.horizontal, 20)

            VStack(spacing: 16) {
                field(title: "Recipient", placeholder: "Name or @handle", text: $recipient)
                field(title: "Amount", placeholder: "0.00", text: $amount, numeric: true)

                Text("Available \(Money.format(state.primary.balance, currency: state.primaryCurrency))")
                    .font(Typo.body(11))
                    .foregroundColor(palette.text2)
                    .frame(maxWidth: .infinity, alignment: .leading)

                Button(action: send) {
                    Text(sent ? "Sent" : "Send")
                        .font(Typo.bold(15))
                        .foregroundColor(palette.inverse)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 15)
                        .background(palette.text, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                }
                .buttonStyle(PlainButtonStyle())
                .padding(.top, 4)

                Text("Local demo transfer · balance is adjusted only on this device")
                    .font(Typo.body(10))
                    .foregroundColor(palette.text3)
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal, 20)
            .padding(.top, 26)

            Spacer(minLength: 20)
        }
        .background(palette.bg.ignoresSafeArea())
        .alert("Enter an amount", isPresented: $showError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Recipient and a positive amount are required.")
        }
    }

    private func field(title: String, placeholder: String, text: Binding<String>, numeric: Bool = false) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(Typo.body(11))
                .foregroundColor(palette.text2)
            TextField(placeholder, text: text)
                .font(Typo.label(16))
                .foregroundColor(palette.text)
                .keyboardType(numeric ? .decimalPad : .default)
                .disableAutocorrection(true)
                .padding(.horizontal, 14)
                .padding(.vertical, 13)
                .background(palette.surface, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
    }

    private func send() {
        let value = Double(amount.replacingOccurrences(of: ",", with: ".")) ?? 0
        guard !recipient.isEmpty, value > 0 else {
            showError = true
            return
        }

        state.send(to: recipient, amount: value)
        sent = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.9) {
            dismiss()
        }
    }
}
