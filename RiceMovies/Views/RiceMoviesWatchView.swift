import SwiftUI
import WebKit

// MARK: - RiceMovies provider configuration
//
// These URL patterns are transcribed from the supplied RiceMovies
// js/watch.js and js/tv-watch.js files. Keep the provider URLs in one place
// so they can be updated without changing the SwiftUI screens.
//
// Only the video iframe is rendered by WKWebView. All navigation, controls,
// source selection, episode selection, metadata, and layout are native SwiftUI.

struct RiceMoviesProvider: Identifiable {
    let id: String
    let name: String
    let movieURL: (Int) -> URL?
    let episodeURL: (Int, Int, Int) -> URL?

    func url(movieID: Int) -> URL? { movieURL(movieID) }
    func url(showID: Int, season: Int, episode: Int) -> URL? {
        episodeURL(showID, season, episode)
    }
}

enum RiceMoviesProviders {
    static let all: [RiceMoviesProvider] = [
        .init(
            id: "primary", name: "Primary",
            movieURL: { URL(string: "https://bingeapi.st/embed/movie/\($0)") },
            episodeURL: { URL(string: "https://bingeapi.st/embed/tv/\($0)/\($1)/\($2)") }
        ),
        .init(
            id: "secondary", name: "Secondary",
            movieURL: { URL(string: "https://www.2embed.cc/embed/\($0)") },
            episodeURL: { URL(string: "https://www.2embed.cc/embedtv/\($0)&s=\($1)&e=\($2)") }
        ),
        .init(
            id: "videasy", name: "Videasy",
            movieURL: { URL(string: "https://player.videasy.net/movie/\($0)") },
            episodeURL: { URL(string: "https://player.videasy.net/tv/\($0)/\($1)/\($2)") }
        ),
        .init(
            id: "embedwave", name: "EmbedWave",
            movieURL: { URL(string: "https://embedwave.cc/embed/movie/\($0)") },
            episodeURL: { URL(string: "https://embedwave.cc/embed/tv/\($0)/\($1)/\($2)") }
        ),
        .init(
            id: "vidrock", name: "VidRock",
            movieURL: { URL(string: "https://vidrock.to/movie/\($0)?download=false") },
            episodeURL: { URL(string: "https://vidrock.to/tv/\($0)/\($1)/\($2)?download=false") }
        ),
        .init(
            id: "tertiary", name: "Tertiary",
            movieURL: { URL(string: "https://111movies.com/movie/\($0)") },
            episodeURL: { URL(string: "https://111movies.com/tv/\($0)/\($1)/\($2)") }
        ),
        .init(
            id: "backup", name: "Backup",
            movieURL: { URL(string: "https://moviesapi.to/movie/\($0)") },
            episodeURL: { URL(string: "https://moviesapi.to/tv/\($0)-\($1)-\($2)") }
        ),
        .init(
            id: "embed-su", name: "Embed.su",
            movieURL: { URL(string: "https://embed.su/embed/movie/\($0)") },
            episodeURL: { URL(string: "https://embed.su/embed/tv/\($0)/\($1)/\($2)") }
        ),
        .init(
            id: "multiembed", name: "MultiEmbed",
            movieURL: { URL(string: "https://multiembed.mov/directstream.php?video_id=\($0)&tmdb=1") },
            episodeURL: { URL(string: "https://multiembed.mov/directstream.php?video_id=\($0)&tmdb=1&s=\($1)&e=\($2)") }
        ),
        .init(
            id: "vidlinks", name: "VidLinks",
            movieURL: { URL(string: "https://vidlink.pro/movie/\($0)") },
            episodeURL: { URL(string: "https://vidlink.pro/tv/\($0)/\($1)/\($2)") }
        ),
        .init(
            id: "123embed", name: "123Embed",
            movieURL: { URL(string: "https://play2.123embed.net/movie/\($0)") },
            episodeURL: { URL(string: "https://play2.123embed.net/tv/\($0)/\($1)/\($2)") }
        )
    ]

    static func movieSources(movieID: Int) -> [RiceMoviesPlayerSource] {
        all.compactMap { provider in
            guard let url = provider.url(movieID: movieID) else { return nil }
            return RiceMoviesPlayerSource(id: provider.id, name: provider.name, embedURL: url)
        }
    }

    static func episodeSources(showID: Int, season: Int, episode: Int) -> [RiceMoviesPlayerSource] {
        all.compactMap { provider in
            guard let url = provider.url(showID: showID, season: season, episode: episode) else { return nil }
            return RiceMoviesPlayerSource(id: provider.id, name: provider.name, embedURL: url)
        }
    }
}

// MARK: - Native player models

struct RiceMoviesPlayerSource: Identifiable, Hashable {
    let id: String
    let name: String
    let embedURL: URL
}

struct RiceMoviesEpisode: Identifiable, Hashable {
    let id: Int
    let number: Int
    let name: String
}

struct RiceMoviesSeason: Identifiable, Hashable {
    let id: Int
    let number: Int
    let episodes: [RiceMoviesEpisode]

    init(number: Int, episodes: [RiceMoviesEpisode]) {
        self.id = number
        self.number = number
        self.episodes = episodes
    }
}

enum RiceMoviesPlayable {
    case movie(id: Int, sources: [RiceMoviesPlayerSource])
    case tv(showID: Int, seasons: [RiceMoviesSeason])
}

// MARK: - Native SwiftUI player screen

struct RiceMoviesWatchView: View {
    let title: String
    let playable: RiceMoviesPlayable

    @State private var selectedSourceID: String?
    @State private var selectedSeasonNumber: Int?
    @State private var selectedEpisodeNumber: Int?

    private var seasons: [RiceMoviesSeason] {
        guard case let .tv(_, seasons) = playable else { return [] }
        return seasons
    }

    private var selectedSeason: RiceMoviesSeason? {
        seasons.first(where: { $0.number == selectedSeasonNumber }) ?? seasons.first
    }

    private var selectedEpisode: RiceMoviesEpisode? {
        selectedSeason?.episodes.first(where: { $0.number == selectedEpisodeNumber })
            ?? selectedSeason?.episodes.first
    }

    private var sources: [RiceMoviesPlayerSource] {
        switch playable {
        case let .movie(_, sources):
            return sources
        case let .tv(showID, _):
            guard let season = selectedSeason, let episode = selectedEpisode else { return [] }
            return RiceMoviesProviders.episodeSources(
                showID: showID,
                season: season.number,
                episode: episode.number
            )
        }
    }

    private var selectedSource: RiceMoviesPlayerSource? {
        sources.first(where: { $0.id == selectedSourceID }) ?? sources.first
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                playerFrame

                VStack(alignment: .leading, spacing: 18) {
                    Text(title)
                        .font(.largeTitle.bold())
                        .foregroundStyle(.white)

                    if case .tv = playable {
                        episodeControls
                    }

                    sourceControls

                    if let source = selectedSource {
                        HStack(spacing: 7) {
                            Circle().fill(.green).frame(width: 7, height: 7)
                            Text("Selected source: \(source.name)")
                                .font(.caption)
                                .foregroundStyle(.white.opacity(0.65))
                        }
                    }
                }
                .padding(.horizontal, 18)
            }
            .padding(.vertical, 16)
        }
        .background(Color(red: 0.035, green: 0.035, blue: 0.04).ignoresSafeArea())
        .navigationTitle("RICE MOVIES")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .onAppear(perform: initializeSelection)
        .onChange(of: selectedSeasonNumber) { _, _ in
            selectedEpisodeNumber = selectedSeason?.episodes.first?.number
            selectedSourceID = sources.first?.id
        }
        .onChange(of: selectedEpisodeNumber) { _, _ in
            selectedSourceID = sources.first?.id
        }
        .onChange(of: sources) { _, newSources in
            if !newSources.contains(where: { $0.id == selectedSourceID }) {
                selectedSourceID = newSources.first?.id
            }
        }
    }

    private var playerFrame: some View {
        ZStack {
            Color.black
            if let source = selectedSource {
                // WKWebView is used only for this iframe player surface.
                RiceMoviesIframeView(embedURL: source.embedURL)
                    .id(source.id + source.embedURL.absoluteString)
                    .aspectRatio(16 / 9, contentMode: .fit)
            } else {
                ContentUnavailableView(
                    "Player Unavailable",
                    systemImage: "play.slash",
                    description: Text("No source is available for this selection.")
                )
                .foregroundStyle(.white)
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .padding(.horizontal, 12)
    }

    private var sourceControls: some View {
        VStack(alignment: .leading, spacing: 11) {
            Label("SOURCE", systemImage: "dot.radiowaves.left.and.right")
                .font(.caption.bold())
                .tracking(1.3)
                .foregroundStyle(.white.opacity(0.6))

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 9) {
                    ForEach(sources) { source in
                        Button {
                            selectedSourceID = source.id
                        } label: {
                            Text(source.name)
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(.white)
                                .padding(.horizontal, 15)
                                .padding(.vertical, 10)
                                .background(
                                    selectedSourceID == source.id
                                        ? Color(red: 0.90, green: 0.035, blue: 0.08)
                                        : Color.white.opacity(0.10),
                                    in: Capsule()
                                )
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    @ViewBuilder
    private var episodeControls: some View {
        if let season = selectedSeason {
            VStack(alignment: .leading, spacing: 12) {
                Text("EPISODES")
                    .font(.caption.bold())
                    .tracking(1.3)
                    .foregroundStyle(.white.opacity(0.6))

                HStack(spacing: 12) {
                    Menu {
                        ForEach(seasons) { item in
                            Button("Season \(item.number)") {
                                selectedSeasonNumber = item.number
                            }
                        }
                    } label: {
                        Label("Season \(season.number)", systemImage: "chevron.down")
                            .frame(maxWidth: .infinity)
                            .padding(12)
                            .background(Color.white.opacity(0.10), in: RoundedRectangle(cornerRadius: 12))
                    }

                    Menu {
                        ForEach(season.episodes) { episode in
                            Button("E\(episode.number) · \(episode.name)") {
                                selectedEpisodeNumber = episode.number
                            }
                        }
                    } label: {
                        Label(
                            selectedEpisode.map { "E\($0.number) · \($0.name)" } ?? "Episode",
                            systemImage: "chevron.down"
                        )
                        .lineLimit(1)
                        .frame(maxWidth: .infinity)
                        .padding(12)
                        .background(Color.white.opacity(0.10), in: RoundedRectangle(cornerRadius: 12))
                    }
                }
                .font(.subheadline.weight(.medium))
                .foregroundStyle(.white)
            }
        }
    }

    private func initializeSelection() {
        if selectedSeasonNumber == nil {
            selectedSeasonNumber = seasons.first?.number
        }
        if selectedEpisodeNumber == nil {
            selectedEpisodeNumber = selectedSeason?.episodes.first?.number
        }
        if selectedSourceID == nil {
            selectedSourceID = sources.first?.id
        }
    }
}

// MARK: - WKWebView iframe only

private struct RiceMoviesIframeView: UIViewRepresentable {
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
        loadIframe(in: webView)
        return webView
    }

    func updateUIView(_ webView: WKWebView, context: Context) {
        // A new URL is loaded when the selected source/episode changes.
        loadIframe(in: webView)
    }

    private func loadIframe(in webView: WKWebView) {
        let escapedURL = embedURL.absoluteString
            .replacingOccurrences(of: "&", with: "&amp;")
            .replacingOccurrences(of: "\"", with: "&quot;")

        let html = """
        <!doctype html>
        <html>
        <head>
          <meta name="viewport" content="width=device-width, initial-scale=1, maximum-scale=1">
          <meta name="referrer" content="no-referrer">
          <style>
            html, body {
              margin: 0; padding: 0; width: 100%; height: 100%;
              overflow: hidden; background: #000;
            }
            iframe {
              position: absolute; inset: 0; width: 100%; height: 100%;
              border: 0; background: #000;
            }
          </style>
        </head>
        <body>
          <iframe
            src="\(escapedURL)"
            allow="autoplay; encrypted-media; picture-in-picture; fullscreen"
            allowfullscreen
            webkitallowfullscreen
            referrerpolicy="no-referrer">
          </iframe>
        </body>
        </html>
        """
        webView.loadHTMLString(html, baseURL: nil)
    }
}

// MARK: - Example integration

/*
 Movie detail page:

 NavigationLink("Watch Now") {
     RiceMoviesWatchView(
         title: movie.displayTitle,
         playable: .movie(
             id: movie.id,
             sources: RiceMoviesProviders.movieSources(movieID: movie.id)
         )
     )
 }

 TV show:

 let seasons = [
     RiceMoviesSeason(number: 1, episodes: [
         RiceMoviesEpisode(id: 1, number: 1, name: "Pilot"),
         RiceMoviesEpisode(id: 2, number: 2, name: "Episode 2")
     ]),
     RiceMoviesSeason(number: 2, episodes: [
         RiceMoviesEpisode(id: 21, number: 1, name: "Season 2 Premiere")
     ])
 ]

 NavigationLink("Watch Show") {
     RiceMoviesWatchView(
         title: show.displayTitle,
         playable: .tv(showID: show.id, seasons: seasons)
     )
 }

 Notes:
 - Movie and TV embed URL patterns match the supplied website JS.
 - TV season/episode metadata should be loaded from TMDB (or your catalog API)
   and passed into RiceMoviesWatchView.
 - Provider sites may restrict iframe embedding or playback in WKWebView.
 - Download links are not included in this player component.
 */
