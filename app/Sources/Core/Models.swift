import Foundation
import Combine

// MARK: - Model

struct Persona: Codable {
    var firstName: String
    var lastName: String
    var handle: String
    var plan: String

    var fullName: String { "\(firstName) \(lastName)" }

    var initials: String {
        let a = firstName.isEmpty ? "" : String(firstName.prefix(1))
        let b = lastName.isEmpty ? "" : String(lastName.prefix(1))
        let value = (a + b).uppercased()
        return value.isEmpty ? "R" : value
    }
}

struct Wallet: Codable, Identifiable {
    var id: UUID = UUID()
    var name: String
    var currency: String
    var balance: Double
}

struct Txn: Codable, Identifiable {
    var id: UUID = UUID()
    var merchant: String
    var note: String
    var amount: Double
    var date: Date
    var symbol: String

    var isIncoming: Bool { amount >= 0 }
}

struct LarpData: Codable {
    var persona: Persona
    var wallets: [Wallet]
    var transactions: [Txn]
    var hideBalance: Bool
}

// MARK: - Money

enum Money {
    static let symbols: [String: String] = ["GBP": "£", "USD": "$", "EUR": "€", "PLN": "zł"]
    static let rates: [String: Double] = ["GBP": 1.0, "USD": 1.27, "EUR": 1.17, "PLN": 5.05]
    static let currencies = ["PLN", "EUR", "USD", "GBP"]

    static func symbol(_ code: String) -> String { symbols[code] ?? code }

    static func number(_ value: Double) -> String {
        let f = NumberFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.numberStyle = .decimal
        f.usesGroupingSeparator = true
        f.groupingSize = 3
        f.groupingSeparator = " "
        f.decimalSeparator = ","
        f.minimumFractionDigits = 2
        f.maximumFractionDigits = 2
        let raw = f.string(from: NSNumber(value: abs(value))) ?? String(format: "%.2f", abs(value))
        return raw
            .replacingOccurrences(of: "\u{00A0}", with: " ")
            .replacingOccurrences(of: "\u{202F}", with: " ")
    }

    static func format(_ value: Double, currency: String) -> String {
        let sign = value < 0 ? "-" : ""
        let body = number(value)
        if currency == "PLN" {
            return "\(sign)\(body) zł"
        }
        return "\(sign)\(body) \(currency)"
    }

    static func formatSigned(_ value: Double, currency: String) -> String {
        let body = format(abs(value), currency: currency)
        return (value >= 0 ? "+" : "−") + body
    }

    static func convert(_ amount: Double, from: String, to: String) -> Double {
        let gbp = amount / (rates[from] ?? 1.0)
        return gbp * (rates[to] ?? 1.0)
    }
}

// MARK: - State

final class LarpState: ObservableObject {
    static let storageKey = "com.larp.revolut.state.v2"

    @Published var data: LarpData {
        didSet { Self.persist(data) }
    }

    init() {
        if let saved = Self.load() {
            data = saved
        } else {
            data = LarpData.demo
        }
    }

    var primary: Wallet {
        data.wallets.first ?? Wallet(name: "Główne", currency: "PLN", balance: 0)
    }

    var primaryCurrency: String { primary.currency }

    var total: Double {
        data.wallets.reduce(0) { partial, wallet in
            partial + Money.convert(wallet.balance, from: wallet.currency, to: primaryCurrency)
        }
    }

    func wallet(_ currency: String) -> Wallet? {
        data.wallets.first { $0.currency == currency }
    }

    func setBalance(_ value: Double, currency: String) {
        if let index = data.wallets.firstIndex(where: { $0.currency == currency }) {
            data.wallets[index].balance = max(0, value)
        } else {
            data.wallets.append(Wallet(name: currency, currency: currency, balance: max(0, value)))
        }
    }

    func addTransaction(merchant: String, note: String, amount: Double, symbol: String, date: Date = Date()) {
        guard !merchant.isEmpty else { return }
        data.transactions.insert(
            Txn(merchant: merchant, note: note, amount: amount, date: date, symbol: symbol),
            at: 0
        )
    }

    func deleteTransaction(_ id: UUID) {
        data.transactions.removeAll { $0.id == id }
    }

    func send(to recipient: String, amount: Double) {
        guard amount > 0, !data.wallets.isEmpty, !recipient.isEmpty else { return }
        data.wallets[0].balance = max(0, data.wallets[0].balance - amount)
        addTransaction(
            merchant: recipient,
            note: "Przelew wysłany",
            amount: -amount,
            symbol: "paperplane.fill"
        )
    }

    func updatePersona(firstName: String, lastName: String, plan: String) {
        let first = firstName.trimmingCharacters(in: .whitespacesAndNewlines)
        let last = lastName.trimmingCharacters(in: .whitespacesAndNewlines)
        data.persona.firstName = first.isEmpty ? "Aleksander" : first
        data.persona.lastName = last.isEmpty ? "Nowak" : last
        data.persona.plan = plan

        let handleBase = (data.persona.firstName + data.persona.lastName)
            .replacingOccurrences(of: " ", with: "")
            .folding(options: .diacriticInsensitive, locale: Locale(identifier: "pl_PL"))
            .lowercased()
        data.persona.handle = "@" + handleBase
    }

    func reset() {
        data = .demo
    }

    private static func persist(_ data: LarpData) {
        guard let encoded = try? JSONEncoder().encode(data) else { return }
        UserDefaults.standard.set(encoded, forKey: storageKey)
    }

    private static func load() -> LarpData? {
        guard let raw = UserDefaults.standard.data(forKey: storageKey) else { return nil }
        return try? JSONDecoder().decode(LarpData.self, from: raw)
    }
}

// MARK: - Seed

extension LarpData {
    static var demo: LarpData {
        let now = Date()
        func days(_ value: Double) -> Date { now.addingTimeInterval(-value * 86_400) }
        func hours(_ value: Double) -> Date { now.addingTimeInterval(-value * 3_600) }

        let persona = Persona(
            firstName: "Aleksander",
            lastName: "Nowak",
            handle: "@aleksandern",
            plan: "Metal"
        )

        let wallets = [
            Wallet(name: "Główne", currency: "PLN", balance: 8_420.50),
            Wallet(name: "Euro", currency: "EUR", balance: 640.20),
            Wallet(name: "Dolar", currency: "USD", balance: 1_250.00)
        ]

        let transactions = [
            Txn(merchant: "Biedronka", note: "Zakupy", amount: -24.60, date: hours(2), symbol: "cart.fill"),
            Txn(merchant: "Netflix", note: "Subskrypcja", amount: -10.99, date: hours(6), symbol: "play.rectangle.fill"),
            Txn(merchant: "Wypłata", note: "Wynagrodzenie", amount: 4_250.00, date: days(1), symbol: "building.columns.fill"),
            Txn(merchant: "Uber", note: "Transport", amount: -13.40, date: days(1), symbol: "car.fill"),
            Txn(merchant: "Żabka", note: "Lunch", amount: -8.25, date: days(1), symbol: "cup.and.saucer.fill"),
            Txn(merchant: "Apple", note: "iCloud+", amount: -2.99, date: days(2), symbol: "bag.fill"),
            Txn(merchant: "Pyszne.pl", note: "Kolacja", amount: -21.80, date: days(2), symbol: "fork.knife"),
            Txn(merchant: "Allegro", note: "Zakupy", amount: -32.49, date: days(3), symbol: "shippingbox.fill"),
            Txn(merchant: "Spotify", note: "Subskrypcja", amount: -11.99, date: days(3), symbol: "music.note"),
            Txn(merchant: "PKP Intercity", note: "Podróż", amount: -2.80, date: days(4), symbol: "tram.fill")
        ]

        return LarpData(persona: persona, wallets: wallets, transactions: transactions, hideBalance: false)
    }
}
