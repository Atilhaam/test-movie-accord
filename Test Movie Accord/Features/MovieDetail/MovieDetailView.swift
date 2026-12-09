//
//  MovieDetailView.swift
//  Test Movie Accord
//
//  Created by Ilham Wibowo on 09/12/26.
//

import Foundation
import SwiftUI

struct MovieDetailView: View {
    @StateObject private var presenter: MovieDetailPresenter

    private let background = Color(red: 0.045, green: 0.055, blue: 0.075)
    private let accent = Color(red: 0.98, green: 0.76, blue: 0.37)

    init(presenter: MovieDetailPresenter) {
        _presenter = StateObject(wrappedValue: presenter)
    }

    var body: some View {
        ZStack {
            background.ignoresSafeArea()
            if let movie = presenter.movie {
                ScrollViewReader { proxy in
                    movieContent(movie, proxy: proxy)
                }
            } else if let error = presenter.errorMessage {
                ContentUnavailableView {
                    Label("Couldn't load this movie", systemImage: "film")
                } description: {
                    Text(error)
                } actions: {
                    Button("Try again") {
                        Task { await presenter.loadMovie() }
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(accent)
                    .foregroundStyle(background)
                }
            } else {
                VStack(spacing: 16) {
                    ProgressView().tint(accent)
                    Text("Setting the scene…")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .foregroundStyle(.white)
        .environment(\.colorScheme, .dark)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .toolbarBackground(.hidden, for: .navigationBar)
        .navigationBarTitleDisplayMode(.inline)
        .task { await presenter.loadMovie() }
    }

    private func movieContent(_ movie: Movie, proxy: ScrollViewProxy) -> some View {
        ScrollView {
            VStack(spacing: 0) {
                hero(movie)
                VStack(alignment: .leading, spacing: 28) {
                    heading(movie)
                    rating(movie)
                    VStack(alignment: .leading, spacing: 12) {
                        Text("The story").font(.title2.bold())
                        Text(movie.overview.flatMap { $0.isEmpty ? nil : $0 } ?? "No synopsis available yet.")
                            .font(.body)
                            .foregroundStyle(.white.opacity(0.72))
                            .lineSpacing(6)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    information(movie)
                    trailerSection
                    Text("User reviews").font(.title2.bold())
                        .accessibilityAddTraits(.isHeader)
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 12)
                .frame(maxWidth: 700, alignment: .leading)
                ForEach(presenter.reviews) { review in
                    reviewCard(review) {
                        proxy.scrollTo(review.id, anchor: .top)
                    }
                    .padding(.horizontal, 24)
                    .padding(.bottom, 12)
                    .frame(maxWidth: 700)
                    .id(review.id)
                }
                reviewFooter
                    .padding(.horizontal, 24)
                    .padding(.bottom, 40)
            }
        }
        .ignoresSafeArea(edges: .top)
    }

    private var trailerSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Trailer").font(.title2.bold()).accessibilityAddTraits(.isHeader)
            switch presenter.trailerState {
            case .idle, .loading:
                ProgressView("Loading trailer…")
            case .failed:
                Button("Retry loading trailer") { Task { await presenter.loadTrailer() } }
            case .loaded(nil):
                Text("No YouTube trailer available.").foregroundStyle(.secondary)
            case .loaded(let trailer?):
                YouTubeTrailerPlayer(trailer: trailer)
                    .aspectRatio(16.0 / 9, contentMode: .fit)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                Link("Watch on YouTube", destination: trailer.watchURL)
            }
        }
        .tint(accent)
        .task { await presenter.loadTrailer() }
    }

    private func reviewCard(_ review: MovieReview, onCollapse: @escaping () -> Void) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(review.author).font(.headline)
            HStack {
                if let date = review.date {
                    Text(date, style: .date)
                }
                if let rating = review.rating {
                    Label("\(rating.formatted()) / 10", systemImage: "star.fill")
                        .foregroundStyle(accent)
                }
            }
            .font(.caption)
            .foregroundStyle(.secondary)
            ExpandableReviewText(content: review.content, author: review.author, onCollapse: onCollapse)
                .tint(accent)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 16))
    }

    @ViewBuilder
    private var reviewFooter: some View {
        VStack(spacing: 8) {
            if let last = presenter.lastReviewPage, last.totalPages > 0 {
                Text("Review page \(last.page) of \(last.totalPages) loaded")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            if let page = presenter.nextReviewPage {
                if presenter.loadingReviews {
                    ProgressView("Loading reviews…")
                } else {
                    Button(presenter.reviewLoadFailed ? "Retry loading reviews" : "Load more reviews") {
                        Task { await presenter.loadReviews(page: page) }
                    }
                    .tint(accent)
                    .onScrollVisibilityChange(threshold: 0.1) { visible in
                        if visible && !presenter.reviewLoadFailed {
                            Task { await presenter.loadReviews(page: page) }
                        }
                    }
                    .id(page)
                }
            } else if presenter.reviews.isEmpty {
                Text("No reviews yet.").foregroundStyle(.secondary)
            }
        }
    }

    private func hero(_ movie: Movie) -> some View {
        ZStack(alignment: .bottomLeading) {
            artwork(movie.backdropPath ?? movie.posterPath, size: "w1280")
                .frame(height: 340)
                .clipped()
                .overlay {
                    LinearGradient(colors: [.black.opacity(0.25), background.opacity(0.15), background],
                                   startPoint: .top, endPoint: .bottom)
                }
            HStack(alignment: .bottom, spacing: 18) {
                artwork(movie.posterPath, size: "w500")
                    .frame(width: 110, height: 165)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                    .overlay(RoundedRectangle(cornerRadius: 14).strokeBorder(.white.opacity(0.15)))
                    .shadow(color: .black.opacity(0.5), radius: 20, y: 10)
                VStack(alignment: .leading, spacing: 8) {
                    Text("MOVIE SPOTLIGHT")
                        .font(.caption2.weight(.bold))
                        .tracking(2)
                        .foregroundStyle(accent)
                    if let date = movie.releaseDate, !date.isEmpty {
                        Text(String(date.prefix(4)))
                            .font(.title2.weight(.medium))
                    }
                    Label("Cinema, up close", systemImage: "film")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.6))
                }
                .padding(.bottom, 12)
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 24)
            .frame(maxWidth: 700)
            .frame(maxWidth: .infinity)
        }
        .padding(.bottom, 24)
        .accessibilityElement(children: .combine)
    }

    private func heading(_ movie: Movie) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(movie.title ?? movie.originalTitle ?? "Untitled movie")
                .font(.largeTitle.bold())
                .tracking(-0.8)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            if let original = movie.originalTitle, original != movie.title {
                Text(original).font(.subheadline).foregroundStyle(.secondary)
            }
        }
    }

    private func rating(_ movie: Movie) -> some View {
        HStack(spacing: 14) {
            Image(systemName: "star.fill")
                .font(.title2)
                .foregroundStyle(accent)
            VStack(alignment: .leading, spacing: 4) {
                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    Text((movie.voteCount ?? 0) > 0 ? String(format: "%.1f", movie.voteAverage ?? 0) : "—")
                        .font(.title2.bold())
                    Text("/ 10").font(.subheadline).foregroundStyle(.secondary)
                }
                Text("Audience rating").font(.caption).foregroundStyle(.secondary)
            }
            Spacer()
            if let votes = movie.voteCount, votes > 0 {
                VStack(alignment: .trailing, spacing: 4) {
                    Text(votes.formatted()).font(.subheadline.weight(.semibold))
                    Text("ratings").font(.caption).foregroundStyle(.secondary)
                }
            }
        }
        .padding(20)
        .background(accent.opacity(0.07), in: RoundedRectangle(cornerRadius: 20))
        .overlay(RoundedRectangle(cornerRadius: 20).strokeBorder(accent.opacity(0.16)))
        .accessibilityElement(children: .combine)
    }

    private func information(_ movie: Movie) -> some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("Details").font(.title2.bold())
            detailRow("Release date", value: movie.releaseDate.flatMap { $0.isEmpty ? nil : $0 } ?? "Not available", icon: "calendar")
            Divider().overlay(.white.opacity(0.08))
            detailRow("Original language", value: movie.originalLanguage.flatMap { Locale.current.localizedString(forLanguageCode: $0) } ?? "Not available", icon: "globe")
        }
        .padding(20)
        .background(.white.opacity(0.04), in: RoundedRectangle(cornerRadius: 20))
    }

    private func detailRow(_ title: String, value: String, icon: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: icon).foregroundStyle(accent).frame(width: 20)
            VStack(alignment: .leading, spacing: 5) {
                Text(title).font(.caption).foregroundStyle(.secondary)
                Text(value).font(.subheadline.weight(.medium))
            }
        }
        .accessibilityElement(children: .combine)
    }

    private func artwork(_ path: String?, size: String) -> some View {
        let url = path.flatMap { URL(string: "https://image.tmdb.org/t/p/\(size)\($0)") }
        return GeometryReader { geometry in
            AsyncImage(url: url) { phase in
                if let image = phase.image {
                    image.resizable().scaledToFill()
                } else {
                    ZStack {
                        LinearGradient(colors: [Color(red: 0.18, green: 0.22, blue: 0.28), background],
                                       startPoint: .topLeading, endPoint: .bottomTrailing)
                        Image(systemName: "film")
                            .font(.largeTitle)
                            .foregroundStyle(.white.opacity(0.2))
                    }
                }
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
            .clipped()
        }
        .accessibilityHidden(true)
    }
}

private struct ExpandableReviewText: View {
    let content: String
    let author: String
    let onCollapse: () -> Void

    @State private var isExpanded = false
    @State private var anchorAfterCollapse = false
    @State private var previewHeight: CGFloat = 0
    @State private var overflowHeight: CGFloat = 0

    private let previewLines = 4

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            reviewText(lineLimit: isExpanded ? nil : previewLines)
                .textSelection(.enabled)
                .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { height in
                    guard anchorAfterCollapse, !isExpanded, height <= previewHeight + 1 else { return }
                    anchorAfterCollapse = false
                    onCollapse()
                }
                .background(alignment: .topLeading) {
                    ZStack(alignment: .topLeading) {
                        reviewText(lineLimit: previewLines)
                            .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { previewHeight = $0 }
                        reviewText(lineLimit: previewLines + 1)
                            .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { overflowHeight = $0 }
                    }
                    .hidden()
                    .accessibilityHidden(true)
                }

            if previewHeight > 0 && overflowHeight > previewHeight + 0.5 {
                Button(isExpanded ? "Read less" : "Read more") {
                    anchorAfterCollapse = isExpanded
                    isExpanded.toggle()
                }
                .font(.subheadline.weight(.semibold))
                .frame(minHeight: 44)
                .accessibilityHint("Toggles the full review by \(author).")
            }
        }
    }

    private func reviewText(lineLimit: Int?) -> some View {
        Text(verbatim: content)
            .font(.body)
            .lineLimit(lineLimit)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}
