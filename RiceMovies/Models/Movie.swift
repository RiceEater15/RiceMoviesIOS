import Foundation

struct Movie: Codable, Identifiable, Hashable {
    let id: Int
    var title: String?
    var name: String?
    var overview: String?
    var poster_path: String?
    var backdrop_path: String?
    var release_date: String?
    var first_air_date: String?
    var vote_average: Double?
    var media_type: String?

    var displayTitle: String { title ?? name ?? "Untitled" }
    var year: String {
        let date = release_date ?? first_air_date ?? ""
        return String(date.prefix(4))
    }
    var kind: String { media_type ?? (name == nil ? "movie" : "tv") }
    var posterURL: URL? {
        guard let poster_path else { return nil }
        return URL(string: "https://image.tmdb.org/t/p/w500\(poster_path)")
    }
    var backdropURL: URL? {
        guard let backdrop_path else { return nil }
        return URL(string: "https://image.tmdb.org/t/p/w1280\(backdrop_path)")
    }
}

struct TMDBList: Decodable {
    let results: [Movie]
}
