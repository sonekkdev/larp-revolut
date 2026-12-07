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
                Text("Transakcja")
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
                detailRow("Status", "Zakończona", valueColor: palette.green)
                DividerLine(palette: palette)
                detailRow("Kategoria", txn.note, valueColor: palette.text)
                DividerLine(palette: palette)
                detailRow("Konto", "Prywatne · \(currency)", valueColor: palette.text)
                DividerLine(palette: palette)
                detailRow("Numer referencyjny", String(txn.id.uuidString.prefix(8)).uppercased(), valueColor: palette.text)
            }
            .background(palette.surface, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            .padding(.horizontal, 20)
            .padding(.top, 26)

            Text("Dane demo · wersja LARP")
                .font(Typo.body(10))
                .foregroundColor(palette.text3)
                .padding(.top, 16)

            Spacer(minLength: 12)
        }
        .background(palette.bg.ignoresSafeArea())
    }

    private var dateText: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "pl_PL")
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
                .background(.ultraThinMaterial, in: Circle())
                .overlay(Circle().strokeBorder(palette.isDark ? Color.white.opacity(0.14) : Color.black.opacity(0.06), lineWidth: 0.6))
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
                Text("Transakcje")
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
                        .background(.ultraThinMaterial, in: Circle())
                        .overlay(Circle().strokeBorder(palette.isDark ? Color.white.opacity(0.14) : Color.black.opacity(0.06), lineWidth: 0.6))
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
                Text("Karta")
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
                        .background(.ultraThinMaterial, in: Circle())
                        .overlay(Circle().strokeBorder(palette.isDark ? Color.white.opacity(0.14) : Color.black.opacity(0.06), lineWidth: 0.6))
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
                                Text("Zablokuj kartę")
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

                    Text("Karta demo · bez prawdziwych danych")
                        .font(Typo.body(10))
                        .foregroundColor(palette.text3)
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 24)
            }
        }
        .background(palette.bg.ignoresSafeArea())
        .alert("Karta demo", isPresented: $showAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Dane karty nie są dostępne w wersji LARP.")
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
        case "eye": return "Dane karty"
        case "wallet.pass": return "Dodaj do Apple Wallet"
        default: return "Ustawienia karty"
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
                Text("Wyślij pieniądze")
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
                        .background(.ultraThinMaterial, in: Circle())
                        .overlay(Circle().strokeBorder(palette.isDark ? Color.white.opacity(0.14) : Color.black.opacity(0.06), lineWidth: 0.6))
                }
                .buttonStyle(PlainButtonStyle())
            }
            .padding(.horizontal, 20)

            VStack(spacing: 16) {
                field(title: "Odbiorca", placeholder: "Imię lub @nazwa", text: $recipient)
                field(title: "Kwota", placeholder: "0.00", text: $amount, numeric: true)

                Text("Dostępne \(Money.format(state.primary.balance, currency: state.primaryCurrency))")
                    .font(Typo.body(11))
                    .foregroundColor(palette.text2)
                    .frame(maxWidth: .infinity, alignment: .leading)

                Button(action: send) {
                    Text(sent ? "Wysłano" : "Wyślij")
                        .font(Typo.bold(15))
                        .foregroundColor(palette.inverse)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 15)
                        .background(palette.text, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                }
                .buttonStyle(PlainButtonStyle())
                .padding(.top, 4)

                Text("Przelew lokalny · saldo zmienia się tylko na tym urządzeniu")
                    .font(Typo.body(10))
                    .foregroundColor(palette.text3)
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal, 20)
            .padding(.top, 26)

            Spacer(minLength: 20)
        }
        .background(palette.bg.ignoresSafeArea())
        .alert("Podaj kwotę", isPresented: $showError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Podaj odbiorcę i dodatnią kwotę.")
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
