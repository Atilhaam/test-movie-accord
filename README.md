# Test Movie Accord

A SwiftUI movie discovery app built with VIPER and powered by TMDB. Browse popular movies, search by title, discover movies by genre, and open a movie to watch its trailer and read user reviews.

## Run the app

1. Clone this repository and open `Test Movie Accord.xcodeproj` in Xcode.
2. Select an iPhone simulator running **iOS 26.2 or later** and press **⌘R**.

`LocalSecrets.swift` is ignored by Git. Keep the real token in that local file.

## Test the main flow

- **Popular** — Browse or search for a movie. Scroll down to load more results.
- **Genres** — Select a genre and tap a movie to open its details.
- **Movie Detail** — Play the YouTube trailer when available. Scroll to the user reviews, tap **Read more** to expand a long review, and continue scrolling to load additional review pages when available.
