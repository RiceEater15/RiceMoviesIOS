import SwiftUI

@MainActor
final class MovieLibrary: ObservableObject {
    @Published var favorites: [Movie] = [] {
        didSet { save() }
    }
    private let key = "RiceMovies.favorites.v1"

    init() {
        if let data = UserDefaults.standard.data(forKey: key),
           let saved = try? JSONDecoder().decode([Movie].self, from: data) {
            favorites = saved
        }
    }
    func contains(_ movie: Movie) -> Bool { favorites.contains { $0.id == movie.id && $0.kind == movie.kind } }
    func toggle(_ movie: Movie) {
        if contains(movie) { favorites.removeAll { $0.id == movie.id && $0.kind == movie.kind } }
        else { favorites.insert(movie, at: 0) }
    }
    private func save() {
        if let data = try? JSONEncoder().encode(favorites) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }
}
