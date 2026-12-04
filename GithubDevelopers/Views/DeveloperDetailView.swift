import SwiftUI

struct DeveloperDetailView: View {
    @State private var viewModel: DeveloperDetailViewModel

    init(username: String) {
        _viewModel = State(initialValue: DeveloperDetailViewModel(username: username))
    }

    var body: some View {
        ScrollView {
            if let detail = viewModel.developerDetail {
                VStack(alignment: .leading, spacing: 24) {
                    ProfileHeader(detail: detail)
                    ProfileStatistics(
                        repositories: detail.publicRepos,
                        followers: detail.followers,
                        gists: detail.publicGists
                    )

                    if let bio = detail.bio, !bio.isEmpty {
                        ProfileSection(title: "ABOUT") {
                            Text(bio)
                                .font(.body)
                                .foregroundStyle(.primary)
                        }
                    }

                    ProfileInformation(detail: detail)
                    ProfileLinks(detail: detail)
                }
                .frame(maxWidth: 680)
                .padding(.horizontal, 20)
                .padding(.vertical, 24)
                .frame(maxWidth: .infinity)
            } else if viewModel.isLoading {
                ProgressView("Loading profile…")
                    .frame(maxWidth: .infinity, minHeight: 300)
            } else if let error = viewModel.errorMessage {
                FeedbackView(
                    symbol: "wifi.exclamationmark",
                    title: "Couldn’t load profile",
                    message: error,
                    buttonTitle: "Try again"
                ) {
                    Task { await viewModel.load() }
                }
            }
        }
        .background(Color.appBackground.ignoresSafeArea())
        .navigationTitle(viewModel.username)
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await viewModel.load()
        }
    }
}

private struct ProfileHeader: View {
    let detail: DeveloperDetail

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            DeveloperAvatar(url: detail.avatarUrl, size: 100)

            VStack(alignment: .leading, spacing: 6) {
                Text(detail.name.flatMap { $0.isEmpty ? nil : $0 } ?? detail.login)
                    .font(.system(.largeTitle, design: .rounded, weight: .bold))
                    .fixedSize(horizontal: false, vertical: true)
                Text("@\(detail.login)")
                    .font(.title3)
                    .foregroundStyle(.secondary)
            }

            if let location = detail.location, !location.isEmpty {
                Label(location, systemImage: "mappin.and.ellipse")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

private struct ProfileStatistics: View {
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    let repositories: Int
    let followers: Int
    let gists: Int

    var body: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: dynamicTypeSize.isAccessibilitySize ? 1 : 3), spacing: 10) {
            StatisticCard(value: repositories, label: "Repos")
                .accessibilityLabel("\(repositories) repositories")
            StatisticCard(value: followers, label: "Followers")
            StatisticCard(value: gists, label: "Gists")
        }
    }
}

private struct StatisticCard: View {
    let value: Int
    let label: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(value.formatted())
                .font(.title2.weight(.bold))
                .foregroundStyle(Color.appAccent)
                .minimumScaleFactor(0.8)
            Text(label)
                .font(.caption.weight(.medium))
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(Color.appSurface, in: RoundedRectangle(cornerRadius: 18))
    }
}

private struct ProfileSection<Content: View>: View {
    let title: String
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.caption.weight(.bold))
                .tracking(1.5)
                .foregroundStyle(.secondary)

            content
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(18)
                .background(Color.appSurface, in: RoundedRectangle(cornerRadius: 18))
        }
    }
}

private struct ProfileInformation: View {
    let detail: DeveloperDetail

    var body: some View {
        ProfileSection(title: "DETAILS") {
            VStack(alignment: .leading, spacing: 16) {
                if let company = detail.company, !company.isEmpty {
                    Label(company, systemImage: "building.2")
                }

                Label {
                    Text("Joined ") + Text(detail.createdAt, format: .dateTime.month(.wide).day().year())
                } icon: {
                    Image(systemName: "calendar")
                }

                Label {
                    Text("Updated ") + Text(detail.updatedAt, format: .dateTime.month(.wide).day().year())
                } icon: {
                    Image(systemName: "clock")
                }
            }
            .font(.subheadline)
            .foregroundStyle(.secondary)
        }
    }
}

private struct ProfileLinks: View {
    let detail: DeveloperDetail

    var body: some View {
        VStack(spacing: 12) {
            Link(destination: detail.htmlUrl) {
                linkLabel("View on GitHub", symbol: "arrow.up.right")
                    .foregroundStyle(.white)
                    .background(Color.appAccent, in: RoundedRectangle(cornerRadius: 16))
            }

            if let blog = detail.blog,
               !blog.isEmpty,
               let url = blogURL(blog) {
                Link(destination: url) {
                    linkLabel("Visit website", symbol: "globe")
                        .foregroundStyle(Color.appAccent)
                        .background(Color.appSurface, in: RoundedRectangle(cornerRadius: 16))
                }
            }
        }
    }

    private func linkLabel(_ title: String, symbol: String) -> some View {
        HStack {
            Text(title)
            Spacer()
            Image(systemName: symbol)
        }
        .font(.headline)
        .padding(18)
    }

    private func blogURL(_ value: String) -> URL? {
        let string = value.hasPrefix("http://") || value.hasPrefix("https://")
            ? value
            : "https://\(value)"
        guard let url = URL(string: string),
              let scheme = url.scheme?.lowercased(),
              ["http", "https"].contains(scheme),
              url.host != nil else {
            return nil
        }
        return url
    }
}

#Preview {
    NavigationStack {
        DeveloperDetailView(username: "muhammedelsami")
    }
}
