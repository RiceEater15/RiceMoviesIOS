import SwiftUI

struct DiscoverView: View {
    @State private var trending: [Movie] = []
    @State private var popular: [Movie] = []
    @State private var tv: [Movie] = []
    @State private var topRated: [Movie] = []
    @State private var query = ""
    @State private var results: [Movie] = []
    @State private var loading = false
    @State private var error: String?
    private let service = TMDBService()

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                if query.isEmpty {
                    hero
                    MovieRow(title: "Trending This Week", movies: trending)
                    MovieRow(title: "Popular Movies", movies: popular)
                    MovieRow(title: "Popular TV Shows", movies: tv)
                    MovieRow(title: "Top Rated", movies: topRated)
                } else {
                    Text("Search Results").font(.title2.bold()).padding(.horizontal, 20)
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 132), spacing: 16)], spacing: 20) {
                        ForEach(results) { PosterCard(movie: $0) }
                    }.padding(.horizontal, 20)
                    if results.isEmpty && !loading {
                        ContentUnavailableView.search(text: query)
                    }
                }
                if let error { Text(error).font(.footnote).foregroundStyle(.secondary).padding(.horizontal, 20) }
            }.padding(.bottom, 28)
        }
        .background(Color.riceBlack.ignoresSafeArea())
        .navigationTitle("RICE MOVIES")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                HStack(spacing: 8) {
                    Image("Logo").resizable().scaledToFit().frame(width: 30, height: 30)
                        .clipShape(RoundedRectangle(cornerRadius: 7))
                    Text("RICE MOVIES").font(.headline.weight(.black)).tracking(1.2)
                }
            }
        }
        .searchable(text: $query, prompt: "Titles, people, genres")
        .navigationDestination(for: Movie.self) { MovieDetailView(movie: $0) }
        .task { await load() }
        .onChange(of: query) { _, value in
            Task {
                guard !value.trimmingCharacters(in: .whitespaces).isEmpty else { results = []; return }
                try? await Task.sleep(for: .milliseconds(300))
                guard value == query else { return }
                do { results = try await service.search(value) } catch { self.error = "Search is temporarily unavailable." }
            }
        }
    }

    private var hero: some View {
        Group {
            if let featured = trending.first, let url = featured.backdropURL {
                ZStack(alignment: .bottomLeading) {
                    AsyncImage(url: url) { image in image.resizable().scaledToFill() } placeholder: {
                        LinearGradient(colors: [.riceSurface, .black], startPoint: .top, endPoint: .bottom)
                    }
                    .frame(height: 390).clipped()
                    LinearGradient(colors: [.clear, .black.opacity(0.95)], startPoint: .center, endPoint: .bottom)
                    VStack(alignment: .leading, spacing: 10) {
                        Label("TRENDING NOW", systemImage: "flame.fill")
                            .font(.caption.bold()).foregroundStyle(Color.red)
                        Text(featured.displayTitle).font(.system(size: 34, weight: .black, design: .rounded))
                        Text(featured.overview ?? "").font(.subheadline).lineLimit(3).foregroundStyle(.white.opacity(0.85))
                        NavigationLink(value: featured) {
                            Label("More Info", systemImage: "info.circle.fill")
                                .font(.subheadline.bold()).padding(.horizontal, 18).padding(.vertical, 11)
                                .background(.white, in: Capsule()).foregroundStyle(.black)
                                .modifier(GlassAccent())
                        }
                    }.padding(22)
                }.clipShape(RoundedRectangle(cornerRadius: 22)).padding(.horizontal, 16)
            }
        }
    }

    @MainActor private func load() async {
        loading = true
        do {
            async let a = service.list("trending/all/week")
            async let b = service.list("movie/popular")
            async let c = service.list("tv/popular")
            async let d = service.list("movie/top_rated")
            trending = try await a; popular = try await b; tv = try await c; topRated = try await d
        } catch { self.error = "Could not load titles. Check your connection and TMDB API key." }
        loading = false
    }
}
