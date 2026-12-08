import Foundation

enum TMDBError: Error { case invalidURL, badResponse }

struct TMDBSeasonResponse: Decodable {
    let episodes: [TMDBEpisode]
}

struct TMDBEpisode: Decodable {
    let id: Int
    let episode_number: Int
    let name: String
}

final class TMDBService {
    // Existing project key retained for continuity. Treat client-side keys as public.
    private let apiKey = "1070730380f5fee0d87cf0382670b255"
    private let base = "https://api.themoviedb.org/3"

    func list(_ path: String) async throws -> [Movie] {
        try await request(path, as: TMDBList.self).results
    }

    func search(_ query: String) async throws -> [Movie] {
        let encoded = query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? query
        return try await request("search/multi?query=\(encoded)", as: TMDBList.self)
            .results.filter { $0.kind != "person" }
    }

    func season(showID: Int, seasonNumber: Int) async throws -> [RiceMoviesEpisode] {
        let response = try await request(
            "tv/\(showID)/season/\(seasonNumber)",
            as: TMDBSeasonResponse.self
        )
        return response.episodes
            .sorted { $0.episode_number < $1.episode_number }
            .map { RiceMoviesEpisode(id: $0.id, number: $0.episode_number, name: $0.name) }
    }

    private func request<T: Decodable>(_ path: String, as type: T.Type) async throws -> T {
        let separator = path.contains("?") ? "&" : "?"
        guard let url = URL(string: "\(base)/\(path)\(separator)api_key=\(apiKey)&language=en-US") else {
            throw TMDBError.invalidURL
        }
        let (data, response) = try await URLSession.shared.data(from: url)
        guard (response as? HTTPURLResponse)?.statusCode == 200 else { throw TMDBError.badResponse }
        return try JSONDecoder().decode(T.self, from: data)
    }
}
