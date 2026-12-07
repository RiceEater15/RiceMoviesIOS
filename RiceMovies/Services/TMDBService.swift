import Foundation

enum TMDBError: Error { case invalidURL, badResponse }

final class TMDBService {
    // Replace with a TMDB key managed by your own backend before public distribution.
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
