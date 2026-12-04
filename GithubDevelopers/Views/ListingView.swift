import SwiftUI

struct ListingView: View {
    @State private var viewModel: ListingViewModel

    init(city: String) {
        _viewModel = State(initialValue: ListingViewModel(city: city))
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                ListingHeader(
                    city: viewModel.city,
                    count: viewModel.totalDevelopers,
                    isGridView: $viewModel.isGridView
                )

                if viewModel.developers.isEmpty {
                    if viewModel.isLoading {
                        ProgressView("Finding developers…")
                            .frame(maxWidth: .infinity, minHeight: 240)
                    } else if let error = viewModel.errorMessage {
                        FeedbackView(
                            symbol: "wifi.exclamationmark",
                            title: "Couldn’t load developers",
                            message: error,
                            buttonTitle: "Try again"
                        ) {
                            Task { await viewModel.loadMore() }
                        }
                    } else {
                        FeedbackView(
                            symbol: "person.crop.circle.badge.questionmark",
                            title: "No developers found",
                            message: "Try another city or a broader location.",
                            buttonTitle: nil,
                            action: nil
                        )
                    }
                } else {
                    if viewModel.isGridView {
                        DeveloperGrid(developers: viewModel.developers)
                    } else {
                        DeveloperList(developers: viewModel.developers)
                    }

                    if let error = viewModel.errorMessage {
                        Text(error)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }

                    if viewModel.canLoadMore || viewModel.isLoading {
                        Button {
                            Task { await viewModel.loadMore() }
                        } label: {
                            HStack {
                                Spacer()
                                if viewModel.isLoading {
                                    ProgressView()
                                } else {
                                    Text("Load more")
                                }
                                Spacer()
                            }
                            .font(.headline)
                            .padding(16)
                            .background(Color.appSurface, in: RoundedRectangle(cornerRadius: 16))
                        }
                        .disabled(viewModel.isLoading)
                    }
                }
            }
            .frame(maxWidth: 720)
            .padding(.horizontal, 20)
            .padding(.vertical, 24)
            .frame(maxWidth: .infinity)
        }
        .background(Color.appBackground.ignoresSafeArea())
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text(viewModel.city)
                    .font(.headline)
            }
        }
        .task {
            await viewModel.loadInitial()
        }
        .refreshable {
            await viewModel.refresh()
        }
    }
}

private struct ListingHeader: View {
    let city: String
    let count: Int
    @Binding var isGridView: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Developers in \(city)")
                .font(.system(.largeTitle, design: .rounded, weight: .bold))
                .fixedSize(horizontal: false, vertical: true)

            HStack {
                Text(count == 0 ? "Explore GitHub profiles" : "\(count.formatted()) profiles found")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                Spacer()

                Button {
                    isGridView.toggle()
                } label: {
                    Label(
                        isGridView ? "Show list" : "Show grid",
                        systemImage: isGridView ? "list.bullet" : "square.grid.2x2"
                    )
                    .labelStyle(.iconOnly)
                    .font(.headline)
                    .frame(width: 42, height: 42)
                    .background(Color.appSurface, in: RoundedRectangle(cornerRadius: 13))
                }
                .accessibilityLabel(isGridView ? "Show list" : "Show grid")
            }
        }
    }
}

private struct DeveloperList: View {
    let developers: [Developer]

    var body: some View {
        LazyVStack(spacing: 12) {
            ForEach(developers) { developer in
                NavigationLink {
                    DeveloperDetailView(username: developer.login)
                } label: {
                    DeveloperRow(developer: developer)
                }
                .buttonStyle(.plain)
            }
        }
    }
}

private struct DeveloperGrid: View {
    let developers: [Developer]

    var body: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 150), spacing: 12)], spacing: 12) {
            ForEach(developers) { developer in
                NavigationLink {
                    DeveloperDetailView(username: developer.login)
                } label: {
                    DeveloperCard(developer: developer)
                }
                .buttonStyle(.plain)
            }
        }
    }
}

private struct DeveloperRow: View {
    let developer: Developer

    var body: some View {
        HStack(spacing: 14) {
            DeveloperAvatar(url: developer.avatarUrl, size: 54)

            VStack(alignment: .leading, spacing: 4) {
                Text(developer.login)
                    .font(.headline)
                    .foregroundStyle(.primary)
                    .lineLimit(1)
                Text("View GitHub profile")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Spacer(minLength: 8)
            Image(systemName: "chevron.right")
                .font(.caption.weight(.bold))
                .foregroundStyle(.tertiary)
        }
        .padding(16)
        .background(Color.appSurface, in: RoundedRectangle(cornerRadius: 18))
        .accessibilityElement(children: .combine)
    }
}

private struct DeveloperCard: View {
    let developer: Developer

    var body: some View {
        VStack(spacing: 12) {
            DeveloperAvatar(url: developer.avatarUrl, size: 76)
            Text(developer.login)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.primary)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 22)
        .padding(.horizontal, 12)
        .background(Color.appSurface, in: RoundedRectangle(cornerRadius: 18))
        .accessibilityElement(children: .combine)
    }
}

struct DeveloperAvatar: View {
    let url: URL
    let size: CGFloat

    var body: some View {
        AsyncImage(url: url) { phase in
            if let image = phase.image {
                image.resizable().scaledToFill()
            } else {
                Image(systemName: "person.crop.circle.fill")
                    .resizable()
                    .scaledToFit()
                    .foregroundStyle(Color.appAccent.opacity(0.35))
                    .padding(10)
                    .background(Color.appAccentSoft)
            }
        }
        .frame(width: size, height: size)
        .clipShape(Circle())
        .accessibilityHidden(true)
    }
}

struct FeedbackView: View {
    let symbol: String
    let title: String
    let message: String
    let buttonTitle: String?
    let action: (() -> Void)?

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: symbol)
                .font(.system(size: 36, weight: .light))
                .foregroundStyle(Color.appAccent)
                .padding(.bottom, 6)
            Text(title)
                .font(.title3.weight(.semibold))
            Text(message)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            if let buttonTitle, let action {
                Button(buttonTitle, action: action)
                    .font(.headline)
                    .padding(.top, 8)
            }
        }
        .frame(maxWidth: .infinity, minHeight: 240)
        .padding(24)
    }
}

#Preview {
    NavigationStack {
        ListingView(city: "Istanbul")
    }
}
