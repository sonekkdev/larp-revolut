import os

os.chdir(r"C:\Users\Shadow\Documents\Default Project\larp-revolut\app\Sources\Views")


def ed(name, pairs):
    s = open(name, encoding="utf-8").read()
    for a, b in pairs:
        if a not in s:
            print("MISS", name, repr(a))
        s = s.replace(a, b)
    open(name, "w", encoding="utf-8", newline="\n").write(s)


ed(
    "LarpPanel.swift",
    [
        (
            '"Money received" : "Card payment"',
            '"Otrzymane pieniądze" : "Płatność kartą"',
        ),
    ],
)

ed(
    "Sheets.swift",
    [
        (r'"Personal · \(currency)"', r'"Prywatne · \(currency)"'),
    ],
)

ed(
    "InvestView.swift",
    [
        ('"12 shares"', '"12 akcji"'),
        ('"8 shares"', '"8 akcji"'),
        ('"24 shares"', '"24 akcje"'),
        ('"4 shares"', '"4 akcje"'),
        ('"1D", "1W", "1M", "1Y", "All"', '"1D", "1T", "1M", "1R", "Wsz"'),
    ],
)

ed(
    "PaymentsView.swift",
    [
        ('("JM", "Jason")', '("JK", "Jakub")'),
        ('("LT", "Liam")', '("MK", "Michał")'),
        ('("RD", "Ravi")', '("RW", "Rafał")'),
    ],
)

print("done")
