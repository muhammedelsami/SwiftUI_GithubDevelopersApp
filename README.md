# DevFinder

DevFinder is a SwiftUI app for discovering GitHub developers by city. Search for a location, browse matching profiles, and open a developer's GitHub page or website.

## Features

- Search GitHub users by city or choose a popular city.
- Switch between list and grid layouts.
- Load more results or pull to refresh the list.
- View a developer's bio, location, company, repositories, followers, gists, and profile links.
- See clear loading, empty, and error states.
- Use the app in light or dark appearance.

## Screenshots

| Discover | Explore | Profile |
| --- | --- | --- |
| <img src="Screens/discover-iphone18pro.png" alt="DevFinder home screen with city search and popular cities" width="300"> | <img src="Screens/explore-iphone18pro.png" alt="List of GitHub developers in Istanbul" width="300"> | <img src="Screens/profile-iphone18pro.png" alt="muhammedelsami GitHub profile with statistics and links" width="300"> |

## Requirements

- Xcode with support for iOS 17.5 or later
- An iPhone or iOS Simulator with iOS 17.5 or later
- Internet access for the GitHub API

## Run locally

1. Clone this repository.
2. Open `GithubDevelopers.xcodeproj` in Xcode.
3. Select the `GithubDevelopers` scheme and an iOS run destination.
4. Build and run.

The app uses GitHub's public API without an API key. GitHub may temporarily limit requests; the app shows an error and lets you retry.

## Project structure

| Directory | Purpose |
| --- | --- |
| `Models` | GitHub API response types |
| `Services` | Async network requests and response validation |
| `ViewModels` | Screen state, loading, errors, and pagination |
| `Views` | SwiftUI screens and reusable components |
| `Utilities` | Shared colors |

## License

MIT. See [LICENSE](LICENSE).
