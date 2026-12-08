import SwiftUI

enum Tab: String, CaseIterable, Identifiable {
    case home
    case invest
    case payments
    case crypto
    case lifestyle

    var id: String { rawValue }

    var title: String {
        switch self {
        case .home: return "Główna"
        case .invest: return "Inwestycje"
        case .payments: return "Płatności"
        case .crypto: return "Krypto"
        case .lifestyle: return "Lifestyle"
        }
    }

    var symbol: String {
        switch self {
        case .home: return "house"
        case .invest: return "chart.line.uptrend.xyaxis"
        case .payments: return "arrow.left.arrow.right"
        case .crypto: return "bitcoinsign.circle"
        case .lifestyle: return "sparkles"
        }
    }

    var selectedSymbol: String {
        switch self {
        case .home: return "house.fill"
        case .invest: return "chart.line.uptrend.xyaxis"
        case .payments: return "arrow.left.arrow.right"
        case .crypto: return "bitcoinsign.circle.fill"
        case .lifestyle: return "sparkles"
        }
    }
}

struct RootView: View {
    @Environment(\.colorScheme) private var scheme
    @State private var tab: Tab = RootView.launchTab
    @State private var showLarp = ProcessInfo.processInfo.arguments.contains("-LarpShowPanel")
    @State private var showProfile = false

    private static var launchTab: Tab {
        let args = ProcessInfo.processInfo.arguments
        if let index = args.firstIndex(of: "-LarpTab"), index + 1 < args.count,
           let value = Tab(rawValue: args[index + 1]) {
            return value
        }
        return .home
    }

    private var palette: Palette { Palette(scheme: scheme) }

    var body: some View {
        ZStack {
            VStack(spacing: 0) {
                content
                    .frame(maxWidth: .infinity, maxHeight: .infinity)

                tabBar
            }
            .background(palette.bg.ignoresSafeArea())

            if showLarp {
                LarpPanel(isPresented: $showLarp)
                    .ignoresSafeArea()
                    .transition(.opacity)
                    .zIndex(2)
            }

            if showProfile {
                ProfileView(
                    onClose: { withAnimation { showProfile = false } },
                    onOpenLarp: {
                        withAnimation {
                            showProfile = false
                            showLarp = true
                        }
                    }
                )
                .transition(.move(edge: .trailing))
                .zIndex(3)
            }
        }
        .animation(.spring(response: 0.38, dampingFraction: 0.9), value: showLarp)
        .animation(.easeInOut(duration: 0.25), value: showProfile)
        .preferredColorScheme(nil)
    }

    @ViewBuilder
    private var content: some View {
        switch tab {
        case .home:
            HomeView(
                openLarp: { showLarp = true },
                openProfile: { showProfile = true }
            )
        case .invest:
            InvestView()
        case .payments:
            PaymentsView()
        case .crypto:
            CryptoView()
        case .lifestyle:
            LifestyleView()
        }
    }

    private var tabBar: some View {
        HStack(spacing: 0) {
            ForEach(Tab.allCases) { item in
                Button {
                    tab = item
                } label: {
                    VStack(spacing: 4) {
                        Image(systemName: tab == item ? item.selectedSymbol : item.symbol)
                            .font(.system(size: 18, weight: .semibold))
                        Text(item.title)
                            .font(Typo.label(9.5))
                    }
                    .foregroundColor(tab == item ? palette.text : palette.text3)
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
        .padding(.top, 10)
        .padding(.bottom, 2)
        .background(palette.bg)
        .overlay(
            Rectangle()
                .fill(palette.sep)
                .frame(height: 0.5),
            alignment: .top
        )
    }
}
