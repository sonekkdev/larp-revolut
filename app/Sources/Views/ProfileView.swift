import SwiftUI

struct ProfileView: View {
    @EnvironmentObject private var state: LarpState
    @Environment(\.colorScheme) private var scheme

    var onClose: () -> Void
    var onOpenLarp: () -> Void

    @State private var showDemoAlert = false

    private var palette: Palette { Palette(scheme: scheme) }

    var body: some View {
        ZStack {
            palette.bg.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                    topBar
                    identity
                    stats
                    settings
                    larpSection
                    version
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 30)
            }
        }
        .alert("Demo build", isPresented: $showDemoAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("This screen is part of the offline LARP build.")
        }
    }

    private var topBar: some View {
        HStack {
            Button(action: onClose) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(palette.text)
                    .frame(width: 34, height: 34)
                    .background(palette.surface, in: Circle())
            }
            .buttonStyle(PlainButtonStyle())

            Spacer()

            Text("Profile")
                .font(Typo.label(15))
                .foregroundColor(palette.text)

            Spacer()

            Color.clear.frame(width: 34, height: 34)
        }
        .padding(.top, 6)
    }

    private var identity: some View {
        VStack(spacing: 10) {
            AvatarView(initials: state.data.persona.initials, size: 84)

            Text(state.data.persona.fullName)
                .font(Typo.headline(24))
                .foregroundColor(palette.text)

            Text(state.data.persona.handle)
                .font(Typo.body(12))
                .foregroundColor(palette.text2)

            HStack(spacing: 6) {
                Image(systemName: "sparkles")
                    .font(.system(size: 10, weight: .semibold))
                Text("\(state.data.persona.plan) plan")
                    .font(Typo.label(11))
            }
            .foregroundColor(palette.text)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(palette.surface, in: Capsule())
        }
        .padding(.top, 4)
    }

    private var stats: some View {
        HStack(spacing: 0) {
            statColumn(String(state.data.wallets.count), "Accounts")
            DividerLine(palette: palette).frame(height: 34)
            statColumn("1", "Card")
            DividerLine(palette: palette).frame(height: 34)
            statColumn("2021", "Since")
        }
        .padding(.vertical, 16)
        .background(palette.surface, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
    }

    private func statColumn(_ value: String, _ label: String) -> some View {
        VStack(spacing: 3) {
            Text(value)
                .font(Typo.headline(17))
                .foregroundColor(palette.text)
            Text(label)
                .font(Typo.body(10.5))
                .foregroundColor(palette.text2)
        }
        .frame(maxWidth: .infinity)
    }

    private var settings: some View {
        VStack(spacing: 0) {
            settingsRow("person.text.rectangle", "Personal details")
            DividerLine(palette: palette).padding(.leading, 58)
            settingsRow("creditcard", "Plans")
            DividerLine(palette: palette).padding(.leading, 58)
            settingsRow("lock.shield", "Security")
            DividerLine(palette: palette).padding(.leading, 58)
            settingsRow("bell", "Notifications")
            DividerLine(palette: palette).padding(.leading, 58)
            settingsRow("questionmark.circle", "Help")
        }
        .background(palette.surface, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
    }

    private func settingsRow(_ symbol: String, _ title: String) -> some View {
        Button {
            showDemoAlert = true
        } label: {
            HStack(spacing: 12) {
                Image(systemName: symbol)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundColor(palette.text)
                    .frame(width: 22)

                Text(title)
                    .font(Typo.label(14))
                    .foregroundColor(palette.text)

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(palette.text3)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 15)
        }
        .buttonStyle(PlainButtonStyle())
    }

    private var larpSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                Text("LARP")
                    .font(Typo.label(12))
                    .foregroundColor(palette.text2)
                DemoChip()
            }

            VStack(spacing: 0) {
                Button(action: onOpenLarp) {
                    HStack(spacing: 12) {
                        Image(systemName: "slider.horizontal.3")
                            .font(.system(size: 15, weight: .medium))
                            .foregroundColor(palette.text)
                            .frame(width: 22)

                        Text("LARP controls")
                            .font(Typo.label(14))
                            .foregroundColor(palette.text)

                        Spacer()

                        Image(systemName: "chevron.right")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundColor(palette.text3)
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 15)
                }
                .buttonStyle(PlainButtonStyle())

                DividerLine(palette: palette).padding(.leading, 58)

                Button {
                    state.reset()
                    showDemoAlert = true
                } label: {
                    HStack(spacing: 12) {
                        Image(systemName: "arrow.counterclockwise")
                            .font(.system(size: 15, weight: .medium))
                            .foregroundColor(palette.red)
                            .frame(width: 22)

                        Text("Reset demo data")
                            .font(Typo.label(14))
                            .foregroundColor(palette.red)

                        Spacer()
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 15)
                }
                .buttonStyle(PlainButtonStyle())
            }
            .background(palette.surface, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        }
    }

    private var version: some View {
        VStack(spacing: 3) {
            Text("Revolut 10.146 · LARP build")
                .font(Typo.body(10))
                .foregroundColor(palette.text3)
            Text("Offline · no accounts · no network")
                .font(Typo.body(10))
                .foregroundColor(palette.text3)
        }
        .padding(.top, 6)
    }
}
