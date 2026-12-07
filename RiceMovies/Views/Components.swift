import SwiftUI

struct GlassAccent: ViewModifier {
    func body(content: Content) -> some View {
        if #available(iOS 26.0, *) {
            content.glassEffect(.regular.interactive(), in: .capsule)
        } else {
            content
        }
    }
}


struct PosterCard: View {
    let movie: Movie
    var body: some View {
        NavigationLink(value: movie) {
            VStack(alignment: .leading, spacing: 7) {
                AsyncImage(url: movie.posterURL) { phase in
                    switch phase {
                    case .success(let image): image.resizable().scaledToFill()
                    case .failure: posterFallback
                    case .empty: posterFallback.overlay { ProgressView().tint(.white) }
                    @unknown default: posterFallback
                    }
                }
                .frame(width: 132, height: 198).clipped().clipShape(RoundedRectangle(cornerRadius: 12))
                Text(movie.displayTitle).font(.subheadline.weight(.semibold))
                    .foregroundStyle(.white).lineLimit(2).frame(width: 132, alignment: .leading)
                Text(movie.year.isEmpty ? movie.kind.uppercased() : movie.year)
                    .font(.caption).foregroundStyle(.secondary)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
    private var posterFallback: some View {
        RoundedRectangle(cornerRadius: 12).fill(Color.riceSurface)
            .overlay { Image(systemName: "film").font(.largeTitle).foregroundStyle(.secondary) }
    }
}

struct MovieRow: View {
    let title: String
    let movies: [Movie]
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title).font(.title3.bold()).padding(.horizontal, 20)
            ScrollView(.horizontal, showsIndicators: false) {
                LazyHStack(alignment: .top, spacing: 14) {
                    ForEach(movies) { movie in PosterCard(movie: movie) }
                }.padding(.horizontal, 20)
            }
        }
    }
}
