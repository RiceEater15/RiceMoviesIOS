# RiceMovies — native iOS starter

A SwiftUI conversion of the supplied RiceMovies website, keeping its black/charcoal surfaces, RiceMovies red accent, bold editorial typography, poster rails and trending hero while using native iOS navigation.

## Included
- Native iPhone tab bar: Discover, Favorites, Downloads
- iPad adaptive `NavigationSplitView` sidebar
- iOS 26 Liquid Glass treatment where available, with a compatible fallback on iOS 17–25
- TMDB-powered trending, popular movies, popular TV and top-rated rows
- Search across movies and TV
- Detail pages, ratings, posters, synopsis and watch-options link
- Favorites saved locally with `UserDefaults`

## Open and run
1. Open `RiceMovies.xcodeproj` in Xcode 16 or later.
2. Select the RiceMovies scheme and an iOS 17+ simulator or device.
3. Set your Apple development Team under Signing & Capabilities.
4. Build and run.

## API key
The supplied website contained a TMDB API key in client-side JavaScript. For continuity, the starter carries that same exposed key in `TMDBService.swift`. It should be considered public/compromised: rotate it in TMDB and, before App Store distribution, proxy TMDB requests through a small backend so the replacement key is not embedded in the app.

## Playback and downloads
The original website points its player at a list of third-party embed/download hosts. This native starter intentionally does not reproduce those providers or claim offline-download support. Detail pages link to TMDB's watch-provider page; connect a licensed playback provider or your own authorized video service to add native playback.

## Branding
`Logo.jpeg` is included as a reference asset. The UI currently uses native text branding and SF Symbols so it remains crisp across iPhone and iPad.

## Video player integration

`RiceMovies/Views/RiceMoviesWatchView.swift` contains the SwiftUI player screen and the WKWebView iframe wrapper. The web view is limited to rendering the selected embed iframe; the surrounding player controls are native SwiftUI.

The `Additional-Swift/RiceMoviesPlayer.swift` file is an alternate standalone embed-player implementation/reference. It is kept outside the app's synchronized source folders so it does not introduce duplicate model or view declarations into the app target. Do not move both player implementations into the target at the same time unless you rename/reconcile overlapping types.

To use the included `RiceMoviesWatchView`, pass a `RiceMoviesPlayableContent` value from the movie or TV detail flow. For TV, supply the season and episode metadata from your catalog/API.
