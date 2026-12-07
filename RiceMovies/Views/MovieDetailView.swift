import SwiftUI

struct MovieDetailView: View {
    let movie: Movie
    @EnvironmentObject private var library: MovieLibrary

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
                        Text(movie.kind == "tv" ? "TV Series" : "Movie").font(.caption.weight(.bold))
                            .padding(.horizontal, 10).padding(.vertical, 6)
                            .background(Color.riceSurface, in: Capsule())
                        Button {
                            library.toggle(movie)
                        } label: {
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
                    Text("Streaming availability varies by country. Check your licensed streaming services for this title.")
                        .font(.subheadline).foregroundStyle(.secondary)
                    Link(destination: URL(string: "https://www.themoviedb.org/\(movie.kind)/\(movie.id)/watch")!) {
                        Label("View watch options", systemImage: "play.rectangle")
                            .frame(maxWidth: .infinity).padding()
                            .background(Color.riceRed, in: RoundedRectangle(cornerRadius: 14))
                    }.buttonStyle(.plain)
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
    }
}
