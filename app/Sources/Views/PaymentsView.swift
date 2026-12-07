import SwiftUI

struct PaymentsView: View {
    @EnvironmentObject private var state: LarpState
    @Environment(\.colorScheme) private var scheme

    @State private var showSend = false
    @State private var showRequestAlert = false

    private var palette: Palette { Palette(scheme: scheme) }

    private let people: [(String, String)] = [
        ("JM", "Jason"), ("SK", "Sara"), ("LT", "Liam"), ("NP", "Nina"), ("RD", "Ravi")
    ]

    private let scheduled: [(String, String, String)] = [
        ("house.fill", "Rent", "£1,250.00 · 1st"),
        ("bolt.fill", "Electricity", "£86.40 · 4th"),
        ("play.rectangle.fill", "Netflix", "£10.99 · 12th")
    ]

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 22) {
                header
                actions
                peopleBlock
                scheduledBlock
                recentBlock
            }
            .padding(.horizontal, 16)
            .padding(.top, 10)
            .padding(.bottom, 28)
        }
        .background(palette.bg)
        .sheet(isPresented: $showSend) {
            SendSheet()
        }
        .alert("Request sent", isPresented: $showRequestAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Demo only — nothing leaves this device.")
        }
    }

    private var header: some View {
        HStack {
            Text("Payments")
                .font(Typo.headline(30))
                .foregroundColor(palette.text)
            DemoChip()
            Spacer()
        }
    }

    private var actions: some View {
        HStack(spacing: 10) {
            Button {
                showSend = true
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "arrow.up.right")
                        .font(.system(size: 13, weight: .bold))
                    Text("Send")
                        .font(Typo.bold(14))
                }
                .foregroundColor(palette.inverse)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 15)
                .background(palette.text, in: Capsule())
            }
            .buttonStyle(PlainButtonStyle())

            Button {
                showRequestAlert = true
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "arrow.down.left")
                        .font(.system(size: 13, weight: .bold))
                    Text("Request")
                        .font(Typo.bold(14))
                }
                .foregroundColor(palette.text)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 15)
                .background(palette.surface, in: Capsule())
            }
            .buttonStyle(PlainButtonStyle())
        }
    }

    private var peopleBlock: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Send again")
                .font(Typo.headline(18))
                .foregroundColor(palette.text)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 18) {
                    ForEach(Array(people.enumerated()), id: \.offset) { item in
                        Button {
                            showSend = true
                        } label: {
                            VStack(spacing: 7) {
                                AvatarView(initials: item.element.0, size: 56)
                                Text(item.element.1)
                                    .font(Typo.label(11))
                                    .foregroundColor(palette.text2)
                            }
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                }
                .padding(.vertical, 2)
            }
        }
    }

    private var scheduledBlock: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Scheduled")
                .font(Typo.headline(18))
                .foregroundColor(palette.text)

            VStack(spacing: 0) {
                ForEach(Array(scheduled.enumerated()), id: \.offset) { item in
                    HStack(spacing: 12) {
                        ZStack {
                            Circle().fill(palette.surface2)
                            Image(systemName: item.element.0)
                                .font(.system(size: 15, weight: .medium))
                                .foregroundColor(palette.text)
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

                        Image(systemName: "chevron.right")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundColor(palette.text3)
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 12)

                    if item.offset < scheduled.count - 1 {
                        DividerLine(palette: palette)
                            .padding(.leading, 64)
                    }
                }
            }
            .background(palette.surface, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        }
    }

    private var recentBlock: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Recent")
                .font(Typo.headline(18))
                .foregroundColor(palette.text)

            VStack(spacing: 0) {
                ForEach(Array(state.data.transactions.prefix(3).enumerated()), id: \.element.id) { item in
                    TransactionRow(
                        txn: item.element,
                        currency: state.primaryCurrency,
                        palette: palette
                    )
                    .padding(.horizontal, 14)

                    if item.offset < 2 {
                        DividerLine(palette: palette)
                            .padding(.leading, 68)
                    }
                }
            }
            .background(palette.surface, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        }
    }
}
