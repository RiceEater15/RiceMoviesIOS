import SwiftUI

enum AppTab: String, CaseIterable, Identifiable {
    case discover = "Discover", favorites = "Favorites", downloads = "Downloads"
    var id: String { rawValue }
    var symbol: String {
        switch self {
        case .discover: "sparkles.tv"
        case .favorites: "heart"
        case .downloads: "arrow.down.circle"
        }
    }
}

struct RootView: View {
    @EnvironmentObject private var library: MovieLibrary
    @Environment(\.horizontalSizeClass) private var sizeClass
    @State private var selection: AppTab? = .discover
    @State private var searchText = ""

    var body: some View {
        Group {
            if sizeClass == .regular {
                NavigationSplitView {
                    List(AppTab.allCases, selection: $selection) { tab in
                        Label(tab.rawValue, systemImage: tab.symbol).tag(Optional(tab))
                    }
                    .listStyle(.sidebar)
                    .navigationTitle("RICE MOVIES")
                    .safeAreaInset(edge: .bottom) {
                        Text("STREAM EVERYTHING").font(.caption2.weight(.bold))
                            .tracking(2).foregroundStyle(.secondary).padding()
                    }
                } detail: {
                    NavigationStack { page(for: selection ?? .discover) }
                }
            } else {
                TabView(selection: Binding(get: { selection ?? .discover }, set: { selection = $0 })) {
                    NavigationStack { DiscoverView() }
                        .tabItem { Label("Discover", systemImage: "sparkles.tv") }.tag(AppTab.discover)
                    NavigationStack { FavoritesView() }
                        .tabItem { Label("Favorites", systemImage: "heart") }.tag(AppTab.favorites)
                    NavigationStack { DownloadsView() }
                        .tabItem { Label("Downloads", systemImage: "arrow.down.circle") }.tag(AppTab.downloads)
                }
            }
        }
        .tint(.riceRed)
    }

    @ViewBuilder private func page(for tab: AppTab) -> some View {
        switch tab {
        case .discover: DiscoverView()
        case .favorites: FavoritesView()
        case .downloads: DownloadsView()
        }
    }
}
