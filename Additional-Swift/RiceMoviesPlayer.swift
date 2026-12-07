import SwiftUI
import WebKit

// MARK: - Models

/// A provider that you are authorized to embed.
/// Supply the exact embed URL provided by that service; this app does not
/// discover, scrape, or construct third-party streaming URLs.
struct RiceEmbedSource: Identifiable, Hashable {
    let id: String
    let name: String
    let embedURL: URL

    init(id: String = UUID().uuidString, name: String, embedURL: URL) {
        self.id = id
        self.name = name
        self.embedURL = embedURL
    }
}

struct RiceEpisode: Identifiable, Hashable {
    let id: Int
    let number: Int
    let title: String
    /// Exact provider embed URL for this episode, supplied by your licensed source.
    let sources: [RiceEmbedSource]
}

struct RiceSeason: Identifiable, Hashable {
    let id: Int
    let number: Int
    let episodes: [RiceEpisode]

    init(number: Int, episodes: [RiceEpisode]) {
        self.id = number
        self.number = number
        self.episodes = episodes
    }
}

enum RicePlayerContent {
    case movie(sources: [RiceEmbedSource])
    case series(seasons: [RiceSeason])
}

// MARK: - Player

struct RiceMoviesPlayerView: View {
    let content: RicePlayerContent
    let title: String

    @State private var selectedSeasonID: Int?
    @State private var selectedEpisodeID: Int?
    @State private var selectedSourceID: String?
    @State private var showPlayer = true

    private var seasons: [RiceSeason] {
        if case let .series(items) = content { return items }
        return []
    }

    private var selectedSeason: RiceSeason? {
        seasons.first { $0.id == selectedSeasonID } ?? seasons.first
    }

    private var selectedEpisode: RiceEpisode? {
        guard let selectedSeason else { return nil }
        return selectedSeason.episodes.first { $0.id == selectedEpisodeID }
            ?? selectedSeason.episodes.first
    }

    private var availableSources: [RiceEmbedSource] {
        switch content {
        case let .movie(sources):
            return sources
        case .series:
            return selectedEpisode?.sources ?? []
        }
    }

    private var selectedSource: RiceEmbedSource? {
        availableSources.first { $0.id == selectedSourceID }
            ?? availableSources.first
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                playerSurface

                VStack(alignment: .leading, spacing: 12) {
                    Text(title)
                        .font(.title2.bold())
                        .foregroundStyle(.white)

                    if case .series = content {
                        episodePicker
                    }

                    if !availableSources.isEmpty {
                        sourcePicker
                    } else {
                        ContentUnavailableView(
                            "No Authorized Sources",
                            systemImage: "play.slash",
                            description: Text("Add an embed URL from a provider you are authorized to use.")
                        )
                        .frame(minHeight: 150)
                    }
                }
                .padding(.horizontal, 16)
            }
            .padding(.vertical, 16)
        }
        .background(Color.black.ignoresSafeArea())
        .navigationTitle("Now Playing")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear(perform: normalizeSelection)
        .onChange(of: selectedSeasonID) { _, _ in
            selectedEpisodeID = selectedSeason?.episodes.first?.id
            selectedSourceID = selectedEpisode?.sources.first?.id
        }
        .onChange(of: selectedEpisodeID) { _, _ in
            selectedSourceID = selectedEpisode?.sources.first?.id
        }
        .onChange(of: availableSources) { _, sources in
            if !sources.contains(where: { $0.id == selectedSourceID }) {
                selectedSourceID = sources.first?.id
            }
        }
    }

    private var playerSurface: some View {
        ZStack {
            Color.black

            if let source = selectedSource {
                RiceEmbedWebView(embedURL: source.embedURL)
                    .id(source.id)
                    .frame(maxWidth: .infinity)
                    .aspectRatio(16 / 9, contentMode: .fit)
            } else {
                VStack(spacing: 10) {
                    Image(systemName: "play.rectangle")
                        .font(.system(size: 42))
                    Text("Choose an available source")
                        .font(.subheadline)
                }
                .foregroundStyle(.white.opacity(0.7))
                .frame(maxWidth: .infinity)
                .aspectRatio(16 / 9, contentMode: .fit)
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .padding(.horizontal, 12)
    }

    private var sourcePicker: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("STREAMING SOURCE", systemImage: "dot.radiowaves.left.and.right")
                .font(.caption.bold())
                .tracking(1.2)
                .foregroundStyle(.white.opacity(0.65))

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 9) {
                    ForEach(availableSources) { source in
                        Button {
                            selectedSourceID = source.id
                        } label: {
                            Text(source.name)
                                .font(.subheadline.weight(.semibold))
                                .padding(.horizontal, 16)
                                .padding(.vertical, 10)
                                .background(
                                    selectedSource?.id == source.id
                                        ? Color.red
                                        : Color.white.opacity(0.10),
                                    in: Capsule()
                                )
                                .overlay {
                                    Capsule().strokeBorder(
                                        Color.white.opacity(0.12),
                                        lineWidth: 1
                                    )
                                }
                                .foregroundStyle(.white)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    @ViewBuilder
    private var episodePicker: some View {
        if !seasons.isEmpty {
            VStack(alignment: .leading, spacing: 10) {
                Text("SEASON & EPISODE")
                    .font(.caption.bold())
                    .tracking(1.2)
                    .foregroundStyle(.white.opacity(0.65))

                HStack(spacing: 12) {
                    Picker("Season", selection: $selectedSeasonID) {
                        ForEach(seasons) { season in
                            Text("Season \(season.number)")
                                .tag(Optional(season.id))
                        }
                    }
                    .pickerStyle(.menu)
                    .tint(.white)
                    .background(Color.white.opacity(0.10), in: RoundedRectangle(cornerRadius: 10))

                    if let selectedSeason {
                        Picker("Episode", selection: $selectedEpisodeID) {
                            ForEach(selectedSeason.episodes) { episode in
                                Text("E\(episode.number) · \(episode.title)")
                                    .tag(Optional(episode.id))
                            }
                        }
                        .pickerStyle(.menu)
                        .tint(.white)
                        .background(Color.white.opacity(0.10), in: RoundedRectangle(cornerRadius: 10))
                    }
                }
            }
        }
    }

    private func normalizeSelection() {
        if selectedSeasonID == nil {
            selectedSeasonID = seasons.first?.id
        }
        if selectedEpisodeID == nil {
            selectedEpisodeID = selectedSeason?.episodes.first?.id
        }
        if selectedSourceID == nil {
            selectedSourceID = availableSources.first?.id
        }
    }
}

// MARK: - WebKit bridge

/// Displays a provider's official/authorized embed page.
/// WebKit supports inline playback and the provider's own fullscreen controls.
private struct RiceEmbedWebView: UIViewRepresentable {
    let embedURL: URL

    func makeUIView(context: Context) -> WKWebView {
        let configuration = WKWebViewConfiguration()
        configuration.allowsInlineMediaPlayback = true
        configuration.mediaTypesRequiringUserActionForPlayback = []

        let webView = WKWebView(frame: .zero, configuration: configuration)
        webView.isOpaque = false
        webView.backgroundColor = .black
        webView.scrollView.backgroundColor = .black
        webView.scrollView.isScrollEnabled = false
        webView.allowsBackForwardNavigationGestures = false
        webView.load(URLRequest(
            url: embedURL,
            cachePolicy: .reloadIgnoringLocalCacheData,
            timeoutInterval: 30
        ))
        return webView
    }

    func updateUIView(_ webView: WKWebView, context: Context) {
        guard webView.url != embedURL else { return }
        webView.load(URLRequest(
            url: embedURL,
            cachePolicy: .reloadIgnoringLocalCacheData,
            timeoutInterval: 30
        ))
    }
}

/*
 INTEGRATION EXAMPLE

 1. Add this file to your Xcode target.
 2. Build a source list using embed URLs supplied by a provider you are
    licensed or otherwise authorized to embed:

 let movieSources = [
     RiceEmbedSource(
         name: "Official Player",
         embedURL: URL(string: "https://your-authorized-provider.example/embed/movie/123")!
     ),
     RiceEmbedSource(
         name: "Backup Player",
         embedURL: URL(string: "https://another-authorized-provider.example/embed/123")!
     )
 ]

 3. Present the player from a movie detail screen:

 NavigationLink("Watch") {
     RiceMoviesPlayerView(
         content: .movie(sources: movieSources),
         title: movie.displayTitle
     )
 }

 4. For TV, supply each season's episodes and each episode's authorized sources:

 let seasons = [
     RiceSeason(number: 1, episodes: [
         RiceEpisode(
             id: 101,
             number: 1,
             title: "Episode One",
             sources: movieSources
         )
     ])
 ]

 RiceMoviesPlayerView(
     content: .series(seasons: seasons),
     title: "Your Show"
 )

 NOTES
 - The example URLs are placeholders, not working streaming links.
 - A provider may block playback inside WKWebView or require its own SDK.
 - Respect each provider's embedding, licensing, and App Store requirements.
 - This view intentionally does not implement downloading or bypass access controls.
 */
