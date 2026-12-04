import SwiftUI

struct HomeView: View {
    @State private var searchText = ""
    @State private var path: [String] = []

    private let cities = ["Istanbul", "Ankara", "Izmir", "Antalya", "Bursa", "Sivas"]

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: 36) {
                    HomeHeader()
                    HomeHero()

                    VStack(alignment: .leading, spacing: 16) {
                        Text("Find your community")
                            .font(.title3.weight(.semibold))

                        HStack(spacing: 12) {
                            Image(systemName: "magnifyingglass")
                                .foregroundStyle(Color.appAccent)
                            TextField("Enter a city", text: $searchText)
                                .textInputAutocapitalization(.words)
                                .autocorrectionDisabled()
                                .submitLabel(.search)
                                .onSubmit(search)
                                .accessibilityLabel("City name")
                        }
                        .padding(18)
                        .background(Color.appSurface, in: RoundedRectangle(cornerRadius: 18))
                        .overlay {
                            RoundedRectangle(cornerRadius: 18)
                                .strokeBorder(.primary.opacity(0.06))
                        }

                        Button(action: search) {
                            HStack {
                                Text("Explore developers")
                                Spacer()
                                Image(systemName: "arrow.right")
                            }
                            .font(.headline)
                            .padding(18)
                            .foregroundStyle(.white)
                            .background(Color.appAccent, in: RoundedRectangle(cornerRadius: 18))
                        }
                        .disabled(searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                        .opacity(searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? 0.55 : 1)
                    }

                    VStack(alignment: .leading, spacing: 16) {
                        Text("POPULAR CITIES")
                            .font(.caption.weight(.bold))
                            .tracking(1.5)
                            .foregroundStyle(.secondary)

                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 130), spacing: 12)], spacing: 12) {
                            ForEach(cities, id: \.self) { city in
                                Button {
                                    path.append(city)
                                } label: {
                                    HStack {
                                        Text(city)
                                        Spacer(minLength: 4)
                                        Image(systemName: "arrow.up.right")
                                            .font(.caption.weight(.semibold))
                                    }
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(.primary)
                                    .padding(16)
                                    .background(Color.appSurface, in: RoundedRectangle(cornerRadius: 16))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
                .frame(maxWidth: 620)
                .padding(.horizontal, 24)
                .padding(.vertical, 28)
                .frame(maxWidth: .infinity)
            }
            .background(Color.appBackground.ignoresSafeArea())
            .navigationDestination(for: String.self) { city in
                ListingView(city: city)
            }
        }
        .tint(Color.appAccent)
    }

    private func search() {
        let city = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !city.isEmpty else { return }
        path.append(city)
    }
}

private struct HomeHeader: View {
    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "chevron.left.forwardslash.chevron.right")
                .font(.headline.weight(.bold))
                .foregroundStyle(Color.appAccent)
                .frame(width: 38, height: 38)
                .background(Color.appAccentSoft, in: RoundedRectangle(cornerRadius: 12))

            Text("DevFinder")
                .font(.headline.weight(.bold))
            Spacer()
            Text("GITHUB DISCOVERY")
                .font(.caption2.weight(.bold))
                .tracking(1)
                .foregroundStyle(.secondary)
        }
    }
}

private struct HomeHero: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("Discover developers around you.")
                .font(.system(.largeTitle, design: .rounded, weight: .bold))
                .tracking(-1)
                .fixedSize(horizontal: false, vertical: true)

            Text("Explore the people building on GitHub, one city at a time.")
                .font(.body)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)

            HStack(spacing: 8) {
                Image(systemName: "globe.europe.africa")
                Text("Explore by location")
            }
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(Color.appAccent)
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(Color.appAccentSoft, in: Capsule())
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, 22)
    }
}

#Preview {
    HomeView()
}
