import os, re

ROOT = r"C:\Users\Shadow\Documents\Default Project\larp-revolut"
V = os.path.join(ROOT, "app", "Sources", "Views")


def edit(name, pairs):
    path = os.path.join(V, name)
    src = open(path, encoding="utf-8").read()
    for old, new in pairs:
        if old not in src:
            print(f"  MISS {name}: {old[:60]!r}")
            continue
        src = src.replace(old, new)
        print(f"  ok   {name}: {old[:50]!r}")
    open(path, "w", encoding="utf-8", newline="\n").write(src)


edit(
    "HomeView.swift",
    [
        (
            'Text("Personal · \\(state.primaryCurrency)")',
            'Text("Prywatne · \\(state.primaryCurrency)")',
        ),
        (
            "Money.format(state.total, currency: state.primaryCurrency)",
            "Money.format(state.primary.balance, currency: state.primaryCurrency)",
        ),
        ('text.lastIndex(of: ".")', 'text.lastIndex(of: ",")'),
        ("Text(state.data.persona.plan)", 'Text("Plan \\(state.data.persona.plan)")'),
    ],
)

edit(
    "ProfileView.swift",
    [
        (
            'Text("\\(state.data.persona.plan) plan")',
            'Text("Plan \\(state.data.persona.plan)")',
        ),
    ],
)

edit(
    "LarpPanel.swift",
    [
        ('Text("Profil")', 'Text("Postać")'),
        ('chip("+1K")', 'chip("+1 tys.")'),
        ('chip("+10K")', 'chip("+10 tys.")'),
        ('amountText = "0.00"', 'amountText = "0,00"'),
        (
            'TextField("0.00", text: $amountText)',
            'TextField("0,00", text: $amountText)',
        ),
        ('TextField("0.00", text: $txnAmount)', 'TextField("0,00", text: $txnAmount)'),
        (
            'amountText = String(format: "%.2f", balance)',
            'amountText = String(format: "%.2f", balance).replacingOccurrences(of: ".", with: ",")',
        ),
        (
            """                Text(Money.symbol(currency))
                    .font(Typo.display(30))
                    .foregroundColor(palette.text)

                TextField("0,00", text: $amountText)
                    .font(Typo.display(30))
                    .keyboardType(.decimalPad)
                    .foregroundColor(palette.text)
                    .focused($amountFocused)
            }""",
            """                if currency != "PLN" {
                    Text(Money.symbol(currency))
                        .font(Typo.display(30))
                        .foregroundColor(palette.text)
                }

                TextField("0,00", text: $amountText)
                    .font(Typo.display(30))
                    .keyboardType(.decimalPad)
                    .foregroundColor(palette.text)
                    .focused($amountFocused)

                if currency == "PLN" {
                    Text("zł")
                        .font(Typo.display(24))
                        .foregroundColor(palette.text2)
                }
            }""",
        ),
    ],
)

edit(
    "Sheets.swift",
    [
        (
            "let formatter = DateFormatter()\n        formatter.dateFormat",
            'let formatter = DateFormatter()\n        formatter.locale = Locale(identifier: "pl_PL")\n        formatter.dateFormat',
        ),
        (
            'Text("Available \\(Money.format(state.primary.balance, currency: state.primaryCurrency))")',
            'Text("Dostępne \\(Money.format(state.primary.balance, currency: state.primaryCurrency))")',
        ),
    ],
)

edit(
    "PaymentsView.swift",
    [
        (".background(palette.surface, in: Capsule())", ".glassPill()"),
        ('"£1,250.00 · 1st"', '"1 250,00 zł · 1."'),
        ('"£86.40 · 4th"', '"86,40 zł · 4."'),
        ('"£10.99 · 12th"', '"10,99 zł · 12."'),
    ],
)

edit(
    "InvestView.swift",
    [
        ('Text("£12,840")', 'Text("12 840")'),
        ('Text(".05")', 'Text(",05 zł")'),
        ('"+2.52% today"', '"+2,52% dziś"'),
        ('"£2,412.90"', '"12 064,50 zł"'),
        ('"£1,880.40"', '"9 402,00 zł"'),
        ('"£2,120.15"', '"10 600,75 zł"'),
        ('"£1,640.00"', '"8 200,00 zł"'),
    ],
)

edit(
    "CryptoView.swift",
    [
        ('Text("£2,940")', 'Text("15 120")'),
        ('Text(".62")', 'Text(",40 zł")'),
        ('"+£61.20 (2.13%) today"', '"+312,60 zł (2,13%) dziś"'),
        ('"£52,410.20"', '"268 450,20 zł"'),
        ('"£2,840.05"', '"14 320,80 zł"'),
        ('"£142.80"', '"740,50 zł"'),
        ('"£0.52"', '"2,68 zł"'),
    ],
)

# glass circles for close buttons in Sheets / Profile / LarpPanel
pattern = re.compile(r"^(\s*)\.background\(palette\.surface, in: Circle\(\)\)$", re.M)
replacement = (
    r"\1.background(.ultraThinMaterial, in: Circle())\n"
    r"\1.overlay(Circle().strokeBorder(palette.isDark ? Color.white.opacity(0.14) : Color.black.opacity(0.06), lineWidth: 0.6))"
)
for name in ["Sheets.swift", "ProfileView.swift", "LarpPanel.swift"]:
    path = os.path.join(V, name)
    src = open(path, encoding="utf-8").read()
    new, count = pattern.subn(replacement, src)
    if count:
        open(path, "w", encoding="utf-8", newline="\n").write(new)
    print(f"glass circles: {name}: {count}")

print("done")
