# RiceMovies — native iOS starter

A SwiftUI conversion of the supplied RiceMovies website, keeping its black/charcoal surfaces, RiceMovies red accent, bold editorial typography, poster rails and trending hero while using native iOS navigation.

## Included
- Native iPhone tab bar: Discover, Favorites, Downloads
- iPad adaptive `NavigationSplitView` sidebar
- iOS 26 Liquid Glass treatment where available, with a compatible fallback on iOS 17–25
- TMDB-powered trending, popular movies, popular TV and top-rated rows
- Search across movies and TV
- Detail pages, ratings, posters, synopsis and an in-app player entry point
- Favorites saved locally with `UserDefaults`

## Open and run
1. Open `RiceMovies.xcodeproj` in Xcode 16 or later.
2. Select the RiceMovies scheme and an iOS 17+ simulator or device.
3. Set your Apple development Team under Signing & Capabilities.
4. Build and run.

## API key
The supplied website contained a TMDB API key in client-side JavaScript. For continuity, the starter carries that same exposed key in `TMDBService.swift`. It should be considered public/compromised: rotate it in TMDB and, before App Store distribution, proxy TMDB requests through a small backend so the replacement key is not embedded in the app.

## Playback and downloads
Movie detail pages now open the included `RiceMoviesWatchView` player with its configured movie sources. TV detail pages request season 1 episode metadata from TMDB and pass those episodes to the player. Provider sites may restrict embedding or playback in WKWebView, and availability varies by provider and region. Only use sources you are authorized to access and distribute. Downloads remain a placeholder; no offline-download capability is claimed.

## Branding
`Logo.jpeg` is included in the asset catalog as the `Logo` image and as the 1024×1024 AppIcon. The Discover navigation bar displays the bundled logo.

## Video player integration

`RiceMovies/Views/RiceMoviesWatchView.swift` contains the SwiftUI player screen and the WKWebView iframe wrapper. The web view is limited to rendering the selected embed iframe; the surrounding player controls are native SwiftUI.

The `Additional-Swift/RiceMoviesPlayer.swift` file is an alternate standalone player implementation/reference. It remains outside the app target to avoid duplicate model and view declarations. The app target uses `RiceMovies/Views/RiceMoviesWatchView.swift`.

To use the included `RiceMoviesWatchView`, pass a `RiceMoviesPlayableContent` value from the movie or TV detail flow. For TV, supply the season and episode metadata from your catalog/API.
