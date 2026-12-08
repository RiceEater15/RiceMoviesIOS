import SwiftUI

struct MovieDetailView: View {
    let movie: Movie
    @EnvironmentObject private var library: MovieLibrary
    @State private var playerSeasons: [RiceMoviesSeason] = []
    @State private var isLoadingEpisodes = false
    @State private var showPlayer = false
    @State private var playbackError: String?
    private let service = TMDBService()

    private var isTV: Bool { movie.kind == "tv" }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                ZStack(alignment: .bottomLeading) {
                    AsyncImage(url: movie.backdropURL) { image in image.resizable().scaledToFill() } placeholder: {
                        Color.riceSurface
                    }.frame(height: 270).clipped()
                    LinearGradient(colors: [.clear, .black.opacity(0.95)], startPoint: .center, endPoint: .bottom)
                    Text(movie.displayTitle).font(.largeTitle.bold()).padding(20)
                }
                HStack(alignment: .top, spacing: 16) {
                    AsyncImage(url: movie.posterURL) { image in image.resizable().scaledToFill() } placeholder: {
                        RoundedRectangle(cornerRadius: 12).fill(Color.riceSurface)
                    }.frame(width: 116, height: 174).clipShape(RoundedRectangle(cornerRadius: 12))
                    VStack(alignment: .leading, spacing: 9) {
                        Text(movie.year.isEmpty ? movie.kind.uppercased() : movie.year)
                            .font(.subheadline).foregroundStyle(.secondary)
                        Label(String(format: "%.1f / 10", movie.vote_average ?? 0), systemImage: "star.fill")
                            .foregroundStyle(.yellow)
                        Text(isTV ? "TV Series" : "Movie").font(.caption.weight(.bold))
                            .padding(.horizontal, 10).padding(.vertical, 6)
                            .background(Color.riceSurface, in: Capsule())
                        Button { library.toggle(movie) } label: {
                            Label(library.contains(movie) ? "Saved" : "Add to Favorites",
                                  systemImage: library.contains(movie) ? "heart.fill" : "heart")
                                .font(.subheadline.bold())
                        }.buttonStyle(.borderedProminent)
                    }
                }.padding(.horizontal, 20)
                VStack(alignment: .leading, spacing: 8) {
                    Text("Overview").font(.title3.bold())
                    Text((movie.overview?.isEmpty == false) ? movie.overview! : "No overview available.")
                        .foregroundStyle(.white.opacity(0.8)).lineSpacing(4)
                }.padding(.horizontal, 20)
                VStack(alignment: .leading, spacing: 8) {
                    Text("Where to watch").font(.title3.bold())
                    Text(isTV
                         ? "Load season 1 episodes and open the in-app player. Availability depends on the selected provider."
                         : "Choose an available player source for this movie.")
                        .font(.subheadline).foregroundStyle(.secondary)

                    Button(action: openPlayer) {
                        HStack {
                            if isLoadingEpisodes { ProgressView().tint(.white) }
                            Label(isLoadingEpisodes ? "Loading episodes…" : "Watch Now", systemImage: "play.fill")
                        }
                        .font(.headline)
                        .frame(maxWidth: .infinity).padding()
                        .background(Color.riceRed, in: RoundedRectangle(cornerRadius: 14))
                    }
                    .buttonStyle(.plain)
                    .disabled(isLoadingEpisodes)

                    if let playbackError {
                        Text(playbackError).font(.footnote).foregroundStyle(.orange)
                    }
                }.padding(20)
            }.padding(.bottom, 24)
        }
        .background(Color.riceBlack.ignoresSafeArea())
        .ignoresSafeArea(edges: .top)
        .toolbarBackground(.hidden, for: .navigationBar)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button { library.toggle(movie) } label: {
                    Image(systemName: library.contains(movie) ? "heart.fill" : "heart")
                }
            }
        }
        .navigationDestination(isPresented: $showPlayer) {
            if isTV {
                RiceMoviesWatchView(
                    title: movie.displayTitle,
                    playable: .tv(showID: movie.id, seasons: playerSeasons)
                )
            } else {
                RiceMoviesWatchView(
                    title: movie.displayTitle,
                    playable: .movie(
                        id: movie.id,
                        sources: RiceMoviesProviders.movieSources(movieID: movie.id)
                    )
                )
            }
        }
    }

    private func openPlayer() {
        playbackError = nil
        if !isTV {
            showPlayer = true
            return
        }

        isLoadingEpisodes = true
        Task {
            do {
                let episodes = try await service.season(showID: movie.id, seasonNumber: 1)
                guard !episodes.isEmpty else {
                    playbackError = "TMDB did not return any episodes for season 1."
                    isLoadingEpisodes = false
                    return
                }
                playerSeasons = [RiceMoviesSeason(number: 1, episodes: episodes)]
                showPlayer = true
            } catch {
                playbackError = "Could not load episodes. Check your connection and try again."
            }
            isLoadingEpisodes = false
        }
    }
}
