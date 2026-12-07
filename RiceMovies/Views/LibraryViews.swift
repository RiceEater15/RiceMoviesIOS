import SwiftUI

struct FavoritesView: View {
    @EnvironmentObject private var library: MovieLibrary
    private let columns = [GridItem(.adaptive(minimum: 132), spacing: 16)]
    var body: some View {
        ScrollView {
            if library.favorites.isEmpty {
                ContentUnavailableView("No Favorites Yet", systemImage: "heart",
                    description: Text("Save movies and shows to find them here."))
                    .padding(.top, 90)
            } else {
                LazyVGrid(columns: columns, spacing: 20) {
                    ForEach(library.favorites) { PosterCard(movie: $0) }
                }.padding(20)
            }
        }
        .background(Color.riceBlack.ignoresSafeArea())
        .navigationTitle("Favorites")
        .navigationDestination(for: Movie.self) { MovieDetailView(movie: $0) }
    }
}

struct DownloadsView: View {
    var body: some View {
        ContentUnavailableView {
            Label("No Downloads", systemImage: "arrow.down.circle")
        } description: {
            Text("Offline downloads are not available in this version. Playback and downloads depend on licensed providers.")
        }
        .background(Color.riceBlack.ignoresSafeArea())
        .navigationTitle("Downloads")
    }
}
