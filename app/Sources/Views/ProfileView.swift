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
        .alert("Wersja demo", isPresented: $showDemoAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Ten ekran jest częścią wersji offline LARP.")
        }
    }

    private var topBar: some View {
        HStack {
            Button(action: onClose) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(palette.text)
                    .frame(width: 34, height: 34)
                    .background(.ultraThinMaterial, in: Circle())
                    .overlay(Circle().strokeBorder(palette.isDark ? Color.white.opacity(0.14) : Color.black.opacity(0.06), lineWidth: 0.6))
            }
            .buttonStyle(PlainButtonStyle())

            Spacer()

            Text("Profil")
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
                Text("Plan \(state.data.persona.plan)")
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
            statColumn(String(state.data.wallets.count), "Konta")
            DividerLine(palette: palette).frame(height: 34)
            statColumn("1", "Karta")
            DividerLine(palette: palette).frame(height: 34)
            statColumn("2021", "Od")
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
            settingsRow("person.text.rectangle", "Dane osobowe")
            DividerLine(palette: palette).padding(.leading, 58)
            settingsRow("creditcard", "Plany")
            DividerLine(palette: palette).padding(.leading, 58)
            settingsRow("lock.shield", "Bezpieczeństwo")
            DividerLine(palette: palette).padding(.leading, 58)
            settingsRow("bell", "Powiadomienia")
            DividerLine(palette: palette).padding(.leading, 58)
            settingsRow("questionmark.circle", "Pomoc")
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

                        Text("Sterowanie LARP")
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

                        Text("Resetuj dane demo")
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
            Text("Revolut 10.146 · wersja LARP")
                .font(Typo.body(10))
                .foregroundColor(palette.text3)
            Text("Offline · bez kont · bez sieci")
                .font(Typo.body(10))
                .foregroundColor(palette.text3)
        }
        .padding(.top, 6)
    }
}
